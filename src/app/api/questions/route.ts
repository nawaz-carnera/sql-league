import { NextResponse } from 'next/server';
import { createClient } from '@/lib/supabase/server';
import type { QuestionWithSolved } from '@/types';

// Returns all questions (without solution_sql) with optional difficulty/concept filters and solved status per user.
export async function GET(req: Request) {
  const supabase = await createClient();
  const { data: { user }, error: authError } = await supabase.auth.getUser();

  if (authError || !user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  }

  const url = new URL(req.url);
  const difficulty = url.searchParams.get('difficulty');
  const concept = url.searchParams.get('concept');

  let query = supabase.from('questions_public').select('*').order('created_at', { ascending: true });
  if (difficulty) query = query.eq('difficulty', difficulty);
  if (concept) query = query.eq('concept', concept);

  const { data: questions, error: qError } = await query;
  if (qError) return NextResponse.json({ error: qError.message }, { status: 500 });

  // Collect solved question IDs from both sources
  const [{ data: submissionSolves }, { data: practiceSolves }] = await Promise.all([
    supabase
      .from('submissions')
      .select('question_id')
      .eq('user_id', user.id)
      .eq('is_correct', true),
    supabase
      .from('practice_solves')
      .select('question_id')
      .eq('user_id', user.id),
  ]);

  const solvedIds = new Set([
    ...(submissionSolves ?? []).map((r) => r.question_id),
    ...(practiceSolves ?? []).map((r) => r.question_id),
  ]);

  const result: QuestionWithSolved[] = (questions ?? []).map((q) => ({
    ...q,
    solved: solvedIds.has(q.id),
  }));

  return NextResponse.json(result);
}
