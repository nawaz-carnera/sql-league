import { NextResponse } from 'next/server';
import { createClient } from '@/lib/supabase/server';

// Upserts a practice_solves row to mark this question as solved for the current user.
export async function POST(
  _req: Request,
  { params }: { params: Promise<{ questionId: string }> }
) {
  const supabase = await createClient();
  const { data: { user }, error: authError } = await supabase.auth.getUser();
  if (authError || !user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  }

  const { questionId } = await params;

  const { error } = await supabase.from('practice_solves').upsert(
    { user_id: user.id, question_id: questionId },
    { onConflict: 'user_id,question_id' }
  );

  if (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }

  return NextResponse.json({ success: true });
}
