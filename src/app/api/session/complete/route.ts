import { NextRequest, NextResponse } from 'next/server';
import { createClient, createServiceClient } from '@/lib/supabase/server';

// Marks the session as completed and increments the user's sessions_played on the leaderboard.
export async function POST(request: NextRequest) {
  const supabase = await createClient();
  const { data: { user }, error: authError } = await supabase.auth.getUser();

  if (authError || !user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  }

  const { sessionId } = await request.json();
  const serviceClient = createServiceClient();

  await serviceClient
    .from('sessions')
    .update({ status: 'completed', completed_at: new Date().toISOString() })
    .eq('id', sessionId)
    .eq('user_id', user.id);

  // Increment sessions_played in leaderboard
  const { data: existing } = await serviceClient
    .from('leaderboard_entries')
    .select('sessions_played')
    .eq('user_id', user.id)
    .single();

  if (existing) {
    await serviceClient
      .from('leaderboard_entries')
      .update({ sessions_played: existing.sessions_played + 1, updated_at: new Date().toISOString() })
      .eq('user_id', user.id);
  }

  return NextResponse.json({ ok: true });
}
