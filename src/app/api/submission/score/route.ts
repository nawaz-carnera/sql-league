import { NextRequest, NextResponse } from 'next/server';
import { createClient, createServiceClient } from '@/lib/supabase/server';
import { calculatePoints } from '@/lib/session/scorer';

const SESSION_TIME_LIMIT = 300;
const MAX_ATTEMPTS = 3;

function badRequest(msg: string) {
  return NextResponse.json({ error: msg }, { status: 400 });
}

// Scores a submission, stores it, and updates the user's leaderboard totals.
export async function POST(request: NextRequest) {
  const supabase = await createClient();
  const { data: { user }, error: authError } = await supabase.auth.getUser();

  if (authError || !user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  }

  const body = await request.json().catch(() => null);
  if (!body || typeof body !== 'object') return badRequest('Invalid request body');

  const { sessionId, questionId, isCorrect, timeTakenSec, attemptNumber, userSql } = body;

  // Validate all inputs server-side — never trust client timeLimitSec
  if (!sessionId || typeof sessionId !== 'string') return badRequest('Invalid sessionId');
  if (!questionId || typeof questionId !== 'string') return badRequest('Invalid questionId');
  if (typeof isCorrect !== 'boolean') return badRequest('Invalid isCorrect');
  if (typeof timeTakenSec !== 'number' || timeTakenSec < 0 || timeTakenSec > SESSION_TIME_LIMIT) return badRequest('Invalid timeTakenSec');
  if (!Number.isInteger(attemptNumber) || attemptNumber < 1 || attemptNumber > MAX_ATTEMPTS) return badRequest('Invalid attemptNumber');
  if (typeof userSql !== 'string' || userSql.length > 10_000) return badRequest('Invalid userSql');

  const serviceClient = createServiceClient();

  // Verify session belongs to this user and is still in progress
  const { data: session } = await serviceClient
    .from('sessions')
    .select('id, status, question_ids')
    .eq('id', sessionId)
    .eq('user_id', user.id)
    .single();

  if (!session) {
    return NextResponse.json({ error: 'Session not found' }, { status: 403 });
  }
  if (session.status === 'completed') {
    return NextResponse.json({ error: 'Session already completed' }, { status: 409 });
  }
  if (!Array.isArray(session.question_ids) || !session.question_ids.includes(questionId)) {
    return NextResponse.json({ error: 'Question not part of this session' }, { status: 400 });
  }

  // Prevent double-scoring: if a correct submission already exists, return 0
  if (isCorrect) {
    const { data: prior } = await serviceClient
      .from('submissions')
      .select('id')
      .eq('session_id', sessionId)
      .eq('question_id', questionId)
      .eq('is_correct', true)
      .maybeSingle();

    if (prior) {
      return NextResponse.json({ pointsEarned: 0 });
    }
  }

  const { data: question } = await serviceClient
    .from('questions')
    .select('points')
    .eq('id', questionId)
    .single();

  if (!question) {
    return NextResponse.json({ error: 'Question not found' }, { status: 404 });
  }

  // Always use server-side time limit — never the client-supplied value
  const pointsEarned = calculatePoints(
    question.points,
    SESSION_TIME_LIMIT,
    timeTakenSec,
    attemptNumber,
    isCorrect
  );

  await serviceClient.from('submissions').insert({
    session_id: sessionId,
    user_id: user.id,
    question_id: questionId,
    user_sql: userSql,
    is_correct: isCorrect,
    points_earned: pointsEarned,
    time_taken_sec: timeTakenSec,
    attempt_number: attemptNumber,
  });

  if (pointsEarned > 0) {
    const { data: existing } = await serviceClient
      .from('leaderboard_entries')
      .select('total_points, correct_answers')
      .eq('user_id', user.id)
      .single();

    const { data: profile } = await serviceClient
      .from('profiles')
      .select('username')
      .eq('id', user.id)
      .single();

    if (existing) {
      await serviceClient
        .from('leaderboard_entries')
        .update({
          total_points: existing.total_points + pointsEarned,
          correct_answers: existing.correct_answers + (isCorrect ? 1 : 0),
          updated_at: new Date().toISOString(),
        })
        .eq('user_id', user.id);
    } else {
      await serviceClient.from('leaderboard_entries').insert({
        user_id: user.id,
        username: profile?.username ?? user.email ?? 'User',
        total_points: pointsEarned,
        correct_answers: isCorrect ? 1 : 0,
        sessions_played: 1,
      });
    }
  }

  return NextResponse.json({ pointsEarned });
}
