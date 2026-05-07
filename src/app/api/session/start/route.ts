import { NextResponse } from 'next/server';
import { createClient, createServiceClient } from '@/lib/supabase/server';

// Creates a new session for today's challenge, enforcing the one-attempt-per-day rule.
export async function POST(req: Request) {
  const supabase = await createClient();
  const { data: { user }, error: authError } = await supabase.auth.getUser();

  if (authError || !user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  }

  const body = await req.json().catch(() => ({}));
  const { questionIds, challengeDate } = body as { questionIds?: string[]; challengeDate?: string };

  if (!Array.isArray(questionIds) || questionIds.length === 0 || !challengeDate) {
    return NextResponse.json({ error: 'questionIds and challengeDate are required' }, { status: 400 });
  }

  const serviceClient = createServiceClient();

  // Enforce once-per-day limit
  const { data: existing } = await serviceClient
    .from('sessions')
    .select('id')
    .eq('user_id', user.id)
    .eq('challenge_date', challengeDate)
    .limit(1)
    .maybeSingle();

  if (existing) {
    return NextResponse.json({ error: 'Already participated in today\'s challenge' }, { status: 409 });
  }

  const { data: session, error: sessionError } = await serviceClient
    .from('sessions')
    .insert({ user_id: user.id, question_ids: questionIds, challenge_date: challengeDate })
    .select()
    .single();

  if (sessionError) {
    console.error('[session/start] session insert error:', sessionError);
    return NextResponse.json({ error: sessionError.message }, { status: 500 });
  }

  return NextResponse.json({ sessionId: session.id });
}
