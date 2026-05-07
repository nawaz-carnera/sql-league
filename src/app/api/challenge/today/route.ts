import { NextResponse } from 'next/server';
import { createClient, createServiceClient } from '@/lib/supabase/server';

// Returns today's date as a YYYY-MM-DD string in UTC.
function todayUTC(): string {
  return new Date().toISOString().slice(0, 10);
}

// Returns today's challenge status for the current user: whether it exists, their session state, and question IDs.
export async function GET() {
  const supabase = await createClient();
  const { data: { user }, error: authError } = await supabase.auth.getUser();

  if (authError || !user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  }

  const serviceClient = createServiceClient();
  const today = todayUTC();

  const { data: challenge } = await serviceClient
    .from('daily_challenges')
    .select('question_ids')
    .eq('challenge_date', today)
    .single();

  if (!challenge) {
    return NextResponse.json({ exists: false });
  }

  const { data: session } = await serviceClient
    .from('sessions')
    .select('id, status, completed_at')
    .eq('user_id', user.id)
    .eq('challenge_date', today)
    .order('started_at', { ascending: false })
    .limit(1)
    .maybeSingle();

  return NextResponse.json({
    exists: true,
    questionIds: challenge.question_ids,
    userParticipated: !!session,
    sessionStatus: session?.status ?? null,
    activeSessionId: session?.status === 'active' ? session.id : null,
    completedAt: session?.completed_at ?? null,
  });
}
