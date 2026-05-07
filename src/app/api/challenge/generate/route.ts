import { NextResponse } from 'next/server';
import Groq from 'groq-sdk';
import { createClient, createServiceClient } from '@/lib/supabase/server';

// Returns today's date as a YYYY-MM-DD string in UTC.
function todayUTC(): string {
  return new Date().toISOString().slice(0, 10);
}

const VALID_DIFFICULTIES = ['Easy', 'Medium', 'Hard'] as const;
const VALID_CONCEPTS = [
  'Filtering', 'Aggregations', 'JOINs', 'Subqueries',
  'Window Functions', 'CTEs', 'Grouping',
] as const;

const GROQ_PROMPT = `You are a SQL quiz question generator for a competitive SQL learning platform.
Generate exactly 10 SQL questions. Distribution: 4 Easy, 4 Medium, 2 Hard.

Return a JSON object with a single key "questions" containing an array of 10 objects.
Each object must have these exact fields:
- title: string
- description: string (problem statement, 2-4 sentences, use **bold** for column names)
- difficulty: "Easy" | "Medium" | "Hard"
- concept: one of "Filtering" | "Aggregations" | "JOINs" | "Subqueries" | "Window Functions" | "CTEs" | "Grouping"
- schema_sql: string (DROP TABLE IF EXISTS + CREATE TABLE + INSERT statements for SQLite)
- solution_sql: string (the correct SQL query)
- expected_output: array of objects (the exact rows returned by solution_sql on schema_sql)
- points: 10 for Easy, 20 for Medium, 30 for Hard
- time_limit_sec: 120
- ordered_output: false unless the solution requires a specific ORDER BY

Rules:
- Use only SQLite-compatible SQL (no FULL OUTER JOIN, use COALESCE for nulls)
- schema_sql must be self-contained with DROP TABLE IF EXISTS before each CREATE TABLE
- expected_output must exactly match what solution_sql returns on schema_sql
- Keep schemas small: 1-3 tables, 5-15 rows each
- Use realistic business domains (orders, employees, products, students, etc.)
- Vary the concepts — do not repeat the same concept more than twice across all 10 questions`;

// Validates that a Groq-generated question object has all required fields with correct types.
function isValidQuestion(q: Record<string, unknown>): boolean {
  return (
    typeof q.title === 'string' && q.title.trim().length > 0 &&
    typeof q.description === 'string' &&
    VALID_DIFFICULTIES.includes(q.difficulty as typeof VALID_DIFFICULTIES[number]) &&
    VALID_CONCEPTS.includes(q.concept as typeof VALID_CONCEPTS[number]) &&
    typeof q.schema_sql === 'string' && q.schema_sql.trim().length > 0 &&
    typeof q.solution_sql === 'string' && q.solution_sql.trim().length > 0 &&
    Array.isArray(q.expected_output) &&
    typeof q.points === 'number' &&
    typeof q.time_limit_sec === 'number' &&
    typeof q.ordered_output === 'boolean'
  );
}

// Uses Groq to AI-generate 10 SQL questions, inserts them, and upserts today's daily_challenges row.
export async function POST() {
  const supabase = await createClient();
  const { data: { user }, error: authError } = await supabase.auth.getUser();

  if (authError || !user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  }

  if (!process.env.GROQ_API_KEY) {
    return NextResponse.json({ error: 'GROQ_API_KEY environment variable is not configured' }, { status: 500 });
  }

  const serviceClient = createServiceClient();
  const today = todayUTC();

  // Return early if today's challenge already exists (race-condition guard)
  const { data: existing } = await serviceClient
    .from('daily_challenges')
    .select('question_ids')
    .eq('challenge_date', today)
    .single();

  if (existing) {
    return NextResponse.json({ challengeDate: today, questionIds: existing.question_ids });
  }

  // Generate questions with Groq (3 attempts with backoff for transient errors)
  const groq = new Groq({ apiKey: process.env.GROQ_API_KEY });

  const MAX_ATTEMPTS = 3;
  let lastError = '';
  let rawQuestions: Record<string, unknown>[] = [];

  for (let attempt = 1; attempt <= MAX_ATTEMPTS; attempt++) {
    try {
      const completion = await groq.chat.completions.create({
        model: 'llama-3.3-70b-versatile',
        messages: [{ role: 'user', content: GROQ_PROMPT }],
        response_format: { type: 'json_object' },
        temperature: 0.7,
      });

      const text = completion.choices[0]?.message?.content ?? '';
      console.log('[challenge/generate] Raw Groq response (first 500 chars):', text.slice(0, 500));

      const parsed = JSON.parse(text);

      // Extract questions array — try common key names the model might use
      let arr: unknown[] | null = null;
      if (Array.isArray(parsed)) {
        arr = parsed;
      } else {
        const arrayKey = Object.keys(parsed).find((k) => Array.isArray(parsed[k]));
        if (arrayKey) arr = parsed[arrayKey] as unknown[];
      }

      if (!arr || arr.length === 0) throw new Error(`No array found in response. Keys: ${Object.keys(parsed).join(', ')}`);
      rawQuestions = arr as Record<string, unknown>[];
      console.log(`[challenge/generate] Extracted ${rawQuestions.length} questions`);
      break; // success
    } catch (err) {
      lastError = err instanceof Error ? err.message : String(err);
      const isRetryable = lastError.includes('503') || lastError.includes('529') || lastError.includes('overloaded');
      console.error(`[challenge/generate] Groq attempt ${attempt} failed:`, lastError);
      if (!isRetryable || attempt === MAX_ATTEMPTS) break;
      await new Promise((r) => setTimeout(r, 2000 * attempt));
    }
  }

  if (rawQuestions.length === 0) {
    return NextResponse.json({ error: `AI generation failed: ${lastError}` }, { status: 502 });
  }

  const validQuestions = rawQuestions.filter(isValidQuestion);
  console.log(`[challenge/generate] ${validQuestions.length}/${rawQuestions.length} questions passed validation`);

  if (rawQuestions.length > 0 && validQuestions.length === 0) {
    // Log a sample question to debug validation failures
    console.error('[challenge/generate] Sample invalid question:', JSON.stringify(rawQuestions[0], null, 2));
  }

  if (validQuestions.length < 5) {
    return NextResponse.json({ error: `Too few valid questions from AI (${validQuestions.length}/${rawQuestions.length} passed validation)` }, { status: 502 });
  }

  const { data: insertedQuestions, error: qError } = await serviceClient
    .from('questions')
    .insert(validQuestions.map((q) => ({
      title: q.title,
      description: q.description,
      difficulty: q.difficulty,
      concept: q.concept,
      schema_sql: q.schema_sql,
      solution_sql: q.solution_sql,
      expected_output: q.expected_output,
      points: q.points,
      time_limit_sec: q.time_limit_sec,
      ordered_output: q.ordered_output,
    })))
    .select('id');

  if (qError || !insertedQuestions) {
    console.error('[challenge/generate] question insert error:', qError);
    return NextResponse.json({ error: 'Failed to save generated questions' }, { status: 500 });
  }

  const questionIds = insertedQuestions.map((r) => r.id);

  // Upsert so repeated calls in test mode overwrite the previous challenge for today
  const { error: challengeError } = await serviceClient
    .from('daily_challenges')
    .upsert({ challenge_date: today, question_ids: questionIds }, { onConflict: 'challenge_date' });

  if (challengeError) {
    console.error('[challenge/generate] challenge upsert error:', challengeError);
    return NextResponse.json({ error: challengeError.message }, { status: 500 });
  }

  return NextResponse.json({ challengeDate: today, questionIds });
}
