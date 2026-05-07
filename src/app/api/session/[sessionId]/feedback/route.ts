import { NextResponse } from 'next/server';
import Groq from 'groq-sdk';
import { createClient } from '@/lib/supabase/server';

// Uses Groq to generate a 2-3 sentence hint explaining what's wrong with the user's SQL answer.
export async function POST(
  req: Request,
  { params }: { params: Promise<{ sessionId: string }> }
) {
  const { sessionId } = await params;

  const supabase = await createClient();
  const { data: { user }, error: authError } = await supabase.auth.getUser();
  if (authError || !user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  }

  const { data: session } = await supabase
    .from('sessions')
    .select('id')
    .eq('id', sessionId)
    .eq('user_id', user.id)
    .single();

  if (!session) {
    return NextResponse.json({ error: 'Session not found' }, { status: 404 });
  }

  if (!process.env.GROQ_API_KEY) {
    return NextResponse.json({ error: 'AI feedback is not configured' }, { status: 500 });
  }

  const body = await req.json().catch(() => ({}));
  const raw = body as Record<string, unknown>;

  const str = (v: unknown, max: number) =>
    typeof v === 'string' ? v.slice(0, max) : undefined;

  const questionTitle = str(raw.questionTitle, 300);
  const questionDescription = str(raw.questionDescription, 2000);
  const schemaSql = str(raw.schemaSql, 5000);
  const userSql = str(raw.userSql, 5000);

  if (!questionTitle || !userSql) {
    return NextResponse.json({ error: 'questionTitle and userSql are required' }, { status: 400 });
  }

  const prompt = `You are a SQL tutor reviewing a student's incorrect answer.

Question: "${questionTitle}"
Description: ${questionDescription ?? '(not provided)'}
Schema:
${schemaSql ?? '(not provided)'}

Student's SQL:
${userSql}

The student's query returned wrong results. In exactly 2-3 sentences:
1. Explain what's wrong with their approach
2. Give a hint that guides them toward the correct solution WITHOUT revealing the full answer

Be concise and encouraging. Do not include code in your response.`;

  try {
    const groq = new Groq({ apiKey: process.env.GROQ_API_KEY });
    const completion = await groq.chat.completions.create({
      model: 'llama-3.3-70b-versatile',
      messages: [{ role: 'user', content: prompt }],
      temperature: 0.5,
    });
    const feedback = completion.choices[0]?.message?.content?.trim() ?? 'No feedback available.';
    return NextResponse.json({ feedback });
  } catch (err) {
    console.error('[session/feedback] Groq error:', err);
    return NextResponse.json({ error: 'Failed to generate feedback' }, { status: 502 });
  }
}
