import { NextResponse } from 'next/server';
import { createClient } from '@/lib/supabase/server';
import type { QuestionWithSolved } from '@/types';

// Returns a single question (without solution_sql) with a solved flag for the current user.
export async function GET(
  _req: Request,
  { params }: { params: Promise<{ questionId: string }> }
) {
  const supabase = await createClient();
  const { data: { user }, error: authError } = await supabase.auth.getUser();

  if (authError || !user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  }

  const { questionId } = await params;

  const { data: question, error: qError } = await supabase
    .from('questions_public')
    .select('*')
    .eq('id', questionId)
    .single();

  if (qError || !question) {
    return NextResponse.json({ error: 'Question not found' }, { status: 404 });
  }

  const [{ data: submissionSolve }, { data: practiceSolve }] = await Promise.all([
    supabase
      .from('submissions')
      .select('question_id')
      .eq('user_id', user.id)
      .eq('question_id', questionId)
      .eq('is_correct', true)
      .limit(1)
      .maybeSingle(),
    supabase
      .from('practice_solves')
      .select('question_id')
      .eq('user_id', user.id)
      .eq('question_id', questionId)
      .maybeSingle(),
  ]);

  const result: QuestionWithSolved = {
    ...question,
    solved: !!(submissionSolve || practiceSolve),
  };

  return NextResponse.json(result);
}
