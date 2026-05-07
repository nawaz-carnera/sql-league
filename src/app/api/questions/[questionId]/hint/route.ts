import { NextResponse } from 'next/server';
import Groq from 'groq-sdk';
import { createClient } from '@/lib/supabase/server';

// Uses Groq to generate an educational 2-3 sentence hint for a practice question without revealing the answer.
export async function POST(
  req: Request,
  { params }: { params: Promise<{ questionId: string }> }
) {
  const supabase = await createClient();
  const { data: { user }, error: authError } = await supabase.auth.getUser();
  if (authError || !user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  }

  const { questionId } = await params;

  const { data: question } = await supabase
    .from('questions_public')
    .select('title, description, concept, difficulty')
    .eq('id', questionId)
    .single();

  if (!question) {
    return NextResponse.json({ error: 'Question not found' }, { status: 404 });
  }

  if (!process.env.GROQ_API_KEY) {
    return NextResponse.json({ error: 'AI hints are not configured' }, { status: 500 });
  }

  const body = await req.json().catch(() => ({}));
  const rawFailedSql = body?.failedSql;
  const failedSql = typeof rawFailedSql === 'string'
    ? rawFailedSql.slice(0, 2000)
    : undefined;

  const prompt = `You are a SQL tutor giving a hint for a practice problem.

Question: "${question.title}"
Concept: ${question.concept} (${question.difficulty})
Description: ${question.description}
${failedSql ? `Student's current SQL:\n${failedSql}` : ''}

Give a 2-3 sentence hint that:
1. Points to the key SQL concept or clause they need
2. Guides without revealing the full solution
3. Is encouraging

Do not include a complete SQL answer.`;

  try {
    const groq = new Groq({ apiKey: process.env.GROQ_API_KEY });
    const completion = await groq.chat.completions.create({
      model: 'llama-3.3-70b-versatile',
      messages: [{ role: 'user', content: prompt }],
      temperature: 0.5,
    });
    const hint = completion.choices[0]?.message?.content?.trim() ?? 'No hint available.';
    return NextResponse.json({ hint });
  } catch (err) {
    console.error('[questions/hint] Groq error:', err);
    return NextResponse.json({ error: 'Failed to generate hint' }, { status: 502 });
  }
}
