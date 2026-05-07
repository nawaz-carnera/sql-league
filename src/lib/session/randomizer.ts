import type { SupabaseClient } from '@supabase/supabase-js';

const EASY_COUNT = 4;
const MEDIUM_COUNT = 4;
const HARD_COUNT = 2;

// Returns n randomly sampled elements from arr using Fisher-Yates shuffle.
function sample<T>(arr: T[], n: number): T[] {
  const shuffled = [...arr];
  for (let i = shuffled.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [shuffled[i], shuffled[j]] = [shuffled[j], shuffled[i]];
  }
  return shuffled.slice(0, n);
}

// Picks 4 Easy + 4 Medium + 2 Hard unseen questions for a user, resetting seen pool if exhausted.
export async function buildQuestionSet(
  supabase: SupabaseClient,
  userId: string
): Promise<{ ids: string[]; error?: string }> {
  const { data: allQuestions, error: qError } = await supabase
    .from('questions')
    .select('id, difficulty');

  if (qError) return { ids: [], error: `questions query failed: ${qError.message}` };

  const { data: seen } = await supabase
    .from('seen_questions')
    .select('question_id')
    .eq('user_id', userId);

  const seenIds = new Set((seen ?? []).map((s) => s.question_id));

  const byDifficulty = (diff: string) =>
    (allQuestions ?? [])
      .filter((q) => q.difficulty === diff)
      .map((q) => q.id);

  const easyPool = byDifficulty('Easy');
  const mediumPool = byDifficulty('Medium');
  const hardPool = byDifficulty('Hard');

  const pick = (pool: string[], count: number): string[] => {
    const unseen = pool.filter((id) => !seenIds.has(id));
    if (unseen.length >= count) return sample(unseen, count);
    // Reset seen bucket for this difficulty if exhausted
    return sample(pool, count);
  };

  const selected = [
    ...pick(easyPool, EASY_COUNT),
    ...pick(mediumPool, MEDIUM_COUNT),
    ...pick(hardPool, HARD_COUNT),
  ];

  if (selected.length > 0) {
    await supabase.from('seen_questions').upsert(
      selected.map((question_id) => ({ user_id: userId, question_id }))
    );
  }

  return { ids: selected };
}
