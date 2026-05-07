'use client';

import { useEffect, useState, useCallback, useRef, useMemo } from 'react';
import { useParams, useRouter } from 'next/navigation';
import dynamic from 'next/dynamic';
import { createClient } from '@/lib/supabase/client';
import { executeQuery } from '@/lib/sql-engine/executor';
import { validateResult } from '@/lib/sql-engine/validator';
import { useTimer } from '@/hooks/useTimer';
import { Button } from '@/components/ui/button';
import { Badge } from '@/components/ui/badge';
import {
  Play, RotateCcw, Clock, CheckCircle2,
  XCircle, AlertTriangle, Database, Loader2, Table, Flag,
} from 'lucide-react';
import { cn } from '@/lib/utils';
import { difficultyColor, conceptColor, formatTime } from '@/lib/utils/formatters';
import type { Question, ValidationResult } from '@/types';

const MonacoEditor = dynamic(() => import('@monaco-editor/react'), { ssr: false });

const INITIAL_SQL = '-- Write your SQL query here\nSELECT ';
const MAX_ATTEMPTS = 3;
const SESSION_DURATION = 300;

export default function SessionPage() {
  const params = useParams();
  const router = useRouter();
  const sessionId = params.sessionId as string;
  const supabase = useMemo(() => createClient(), []);
  const editorRef = useRef<import('monaco-editor').editor.IStandaloneCodeEditor | null>(null);

  const [questions, setQuestions] = useState<Question[]>([]);
  const [currentIdx, setCurrentIdx] = useState(0);
  const [sessionLoading, setSessionLoading] = useState(true);
  const [running, setRunning] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [finishing, setFinishing] = useState(false);
  const [schemaOpen, setSchemaOpen] = useState(false);

  // Per-question state keyed by question index
  const [sqlMap, setSqlMap] = useState<Record<number, string>>({});
  const [attemptMap, setAttemptMap] = useState<Record<number, number>>({});
  const [resultMap, setResultMap] = useState<Record<number, ValidationResult | null>>({});
  const [sqlErrorMap, setSqlErrorMap] = useState<Record<number, string | null>>({});
  const [pointsMap, setPointsMap] = useState<Record<number, number | null>>({});
  const [statusMap, setStatusMap] = useState<Record<number, 'correct' | 'failed' | null>>({});

  const currentQuestion = questions[currentIdx];
  const sql = sqlMap[currentIdx] ?? INITIAL_SQL;
  const attempt = attemptMap[currentIdx] ?? 1;
  const result = resultMap[currentIdx] ?? null;
  const sqlError = sqlErrorMap[currentIdx] ?? null;
  const pointsEarned = pointsMap[currentIdx] ?? null;
  const questionStatus = statusMap[currentIdx] ?? null;
  const isDone = questionStatus !== null;

  // --- SESSION LOAD ---
  useEffect(() => {
    (async () => {
      const { data: sess } = await supabase
        .from('sessions')
        .select('*')
        .eq('id', sessionId)
        .single();

      if (!sess) { router.push('/dashboard'); return; }
      if (sess.status === 'completed') { router.push(`/results/${sessionId}`); return; }

      const { data: qs } = await supabase
        .from('questions_public')
        .select('*')
        .in('id', sess.question_ids);

      if (qs) {
        const ordered = sess.question_ids.map((id: string) => qs.find((q) => q.id === id)!);
        setQuestions(ordered.filter(Boolean) as Question[]);
      }

      setSessionLoading(false);
    })();
  }, [sessionId, router, supabase]);

  // Block copy/cut
  useEffect(() => {
    const block = (e: Event) => e.preventDefault();
    document.addEventListener('copy', block);
    document.addEventListener('cut', block);
    return () => {
      document.removeEventListener('copy', block);
      document.removeEventListener('cut', block);
    };
  }, []);

  // --- FINISH SESSION ---
  const finishSession = useCallback(async () => {
    if (finishing) return;
    setFinishing(true);

    const pending = questions
      .map((q, idx) => {
        if (statusMap[idx]) return null;
        return fetch('/api/submission/score', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            sessionId,
            questionId: q.id,
            isCorrect: false,
            timeTakenSec: SESSION_DURATION,
            attemptNumber: attemptMap[idx] ?? 1,
            userSql: sqlMap[idx] ?? INITIAL_SQL,
            timeLimitSec: SESSION_DURATION,
          }),
        });
      })
      .filter(Boolean) as Promise<Response>[];

    await Promise.allSettled(pending);

    await fetch('/api/session/complete', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ sessionId }),
    });

    router.push(`/results/${sessionId}`);
  }, [finishing, questions, statusMap, attemptMap, sqlMap, sessionId, router]);

  // --- GLOBAL TIMER ---
  const handleExpire = useCallback(() => {
    finishSession();
  }, [finishSession]);

  const { timeLeft, elapsed } = useTimer(SESSION_DURATION, handleExpire);

  // --- EDITOR ---
  function handleEditorMount(editor: import('monaco-editor').editor.IStandaloneCodeEditor) {
    editorRef.current = editor;
    editor.addCommand(2089, () => {});
    editor.onDidPaste(() => { editor.trigger('keyboard', 'undo', null); });
  }

  // --- RUN QUERY ---
  async function handleRun() {
    if (!currentQuestion || running || submitting || isDone) return;
    const qIdx = currentIdx;
    const qAttempt = attempt;
    const qSql = sql;

    setRunning(true);
    setSqlErrorMap(prev => ({ ...prev, [qIdx]: null }));
    setResultMap(prev => ({ ...prev, [qIdx]: null }));

    const { rows, error } = await executeQuery(currentQuestion.schema_sql, qSql);
    setRunning(false);

    if (error) {
      setSqlErrorMap(prev => ({ ...prev, [qIdx]: error }));
      return;
    }

    const validation = validateResult(rows, currentQuestion.expected_output, currentQuestion.ordered_output);
    setResultMap(prev => ({ ...prev, [qIdx]: validation }));

    if (validation.isCorrect) {
      setSubmitting(true);
      const res = await fetch('/api/submission/score', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          sessionId,
          questionId: currentQuestion.id,
          isCorrect: true,
          timeTakenSec: elapsed,
          attemptNumber: qAttempt,
          userSql: qSql,
          timeLimitSec: SESSION_DURATION,
        }),
      });
      const { pointsEarned: pts } = await res.json();
      setPointsMap(prev => ({ ...prev, [qIdx]: pts }));
      setStatusMap(prev => ({ ...prev, [qIdx]: 'correct' }));
      setSubmitting(false);
    } else if (qAttempt >= MAX_ATTEMPTS) {
      setSubmitting(true);
      await fetch('/api/submission/score', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          sessionId,
          questionId: currentQuestion.id,
          isCorrect: false,
          timeTakenSec: elapsed,
          attemptNumber: qAttempt,
          userSql: qSql,
          timeLimitSec: SESSION_DURATION,
        }),
      });
      setStatusMap(prev => ({ ...prev, [qIdx]: 'failed' }));
      setSubmitting(false);
    }
  }

  function handleRetry() {
    const idx = currentIdx;
    setAttemptMap(prev => ({ ...prev, [idx]: (prev[idx] ?? 1) + 1 }));
    setResultMap(prev => ({ ...prev, [idx]: null }));
    setSqlErrorMap(prev => ({ ...prev, [idx]: null }));
  }

  function handleReset() {
    const idx = currentIdx;
    setSqlMap(prev => ({ ...prev, [idx]: INITIAL_SQL }));
    setResultMap(prev => ({ ...prev, [idx]: null }));
    setSqlErrorMap(prev => ({ ...prev, [idx]: null }));
  }

  if (sessionLoading) {
    return (
      <div className="min-h-[80vh] flex items-center justify-center">
        <div className="text-center space-y-3">
          <Loader2 className="h-8 w-8 animate-spin text-blue-400 mx-auto" />
          <p className="text-muted-foreground">Loading session...</p>
        </div>
      </div>
    );
  }

  if (!currentQuestion) return null;

  const timerPct = (timeLeft / SESSION_DURATION) * 100;
  const timerColor =
    timerPct > 50 ? 'text-foreground' :
    timerPct > 20 ? 'text-amber-400' :
    'text-rose-400 animate-pulse';
  const answeredCount = Object.values(statusMap).filter(Boolean).length;

  return (
    <div className="mx-auto max-w-7xl px-4 sm:px-6 py-4 space-y-4">
      {/* Top bar: question nav + timer + finish */}
      <div className="flex items-center gap-3 flex-wrap">
        {/* Question nav buttons */}
        <div className="flex items-center gap-1.5 flex-1 flex-wrap min-w-0">
          {questions.map((q, i) => {
            const st = statusMap[i] ?? null;
            const isActive = i === currentIdx;
            return (
              <button
                key={i}
                onClick={() => setCurrentIdx(i)}
                title={`Q${i + 1}: ${q.difficulty}`}
                className={cn(
                  'relative h-8 w-8 rounded-lg text-xs font-semibold border transition-all shrink-0',
                  isActive && 'ring-2 ring-blue-500 ring-offset-1 ring-offset-background',
                  st === 'correct'
                    ? 'border-emerald-500/60 bg-emerald-500/10 text-emerald-300'
                    : st === 'failed'
                      ? 'border-rose-500/60 bg-rose-500/10 text-rose-300'
                      : isActive
                        ? 'border-blue-500/60 bg-blue-500/10 text-blue-300'
                        : 'border-white/10 bg-white/5 text-muted-foreground hover:bg-white/10 hover:text-foreground'
                )}
              >
                {i + 1}
                {/* difficulty dot */}
                <span className={cn(
                  'absolute bottom-0.5 right-0.5 h-1 w-1 rounded-full',
                  q.difficulty === 'Easy' ? 'bg-emerald-400' :
                  q.difficulty === 'Medium' ? 'bg-amber-400' : 'bg-rose-400'
                )} />
                {/* status icon */}
                {st === 'correct' && (
                  <CheckCircle2 className="absolute -top-1.5 -right-1.5 h-3.5 w-3.5 text-emerald-400 bg-background rounded-full" />
                )}
                {st === 'failed' && (
                  <XCircle className="absolute -top-1.5 -right-1.5 h-3.5 w-3.5 text-rose-400 bg-background rounded-full" />
                )}
              </button>
            );
          })}
        </div>

        {/* Timer + progress + finish */}
        <div className="flex items-center gap-3 shrink-0">
          <span className="text-xs text-muted-foreground tabular-nums">
            {answeredCount}/{questions.length} done
          </span>
          <div className={cn(
            'flex items-center gap-1.5 font-mono font-semibold tabular-nums px-3 py-1.5 rounded-lg border border-white/10 bg-white/5',
            timerColor
          )}>
            <Clock className="h-3.5 w-3.5 shrink-0" />
            {formatTime(timeLeft)}
          </div>
          <Button
            size="sm"
            variant="outline"
            className="gap-1.5 border-white/10 hover:bg-white/5"
            onClick={finishSession}
            disabled={finishing}
          >
            {finishing
              ? <Loader2 className="h-3.5 w-3.5 animate-spin" />
              : <Flag className="h-3.5 w-3.5" />}
            Finish
          </Button>
        </div>
      </div>

      {/* Main 2-col layout */}
      <div className="grid lg:grid-cols-2 gap-5 min-h-[70vh]">
        {/* Left: Question */}
        <div className="space-y-4">
          <div className="rounded-2xl border border-white/5 bg-card p-6 space-y-4">
            <div className="flex flex-wrap items-center gap-2">
              <Badge className={cn('text-xs font-medium', difficultyColor(currentQuestion.difficulty))}>
                {currentQuestion.difficulty}
              </Badge>
              <span className={cn('text-xs px-2 py-0.5 rounded-full font-medium', conceptColor(currentQuestion.concept))}>
                {currentQuestion.concept}
              </span>
              <span className="ml-auto text-xs text-muted-foreground">{currentQuestion.points} pts base</span>
            </div>

            <h2 className="text-lg font-semibold no-select">{currentQuestion.title}</h2>

            <div className="text-sm text-muted-foreground leading-relaxed no-select prose-sm">
              {currentQuestion.description.split('`').map((part, i) =>
                i % 2 === 1 ? (
                  <code key={i} className="px-1.5 py-0.5 rounded bg-white/10 text-foreground font-mono text-xs">
                    {part}
                  </code>
                ) : (
                  <span key={i}>{part}</span>
                )
              )}
            </div>

            {!isDone && (
              <div className="flex items-center gap-2 pt-1">
                {Array.from({ length: MAX_ATTEMPTS }).map((_, i) => (
                  <div
                    key={i}
                    className={cn(
                      'h-1.5 flex-1 rounded-full',
                      i < attempt - 1 ? 'bg-rose-500' : i === attempt - 1 ? 'bg-blue-500' : 'bg-white/10'
                    )}
                  />
                ))}
                <span className="text-xs text-muted-foreground ml-1">Attempt {attempt}/{MAX_ATTEMPTS}</span>
              </div>
            )}
          </div>

          {/* Schema viewer */}
          <div className="rounded-2xl border border-white/5 bg-card overflow-hidden">
            <button
              className="w-full flex items-center justify-between px-5 py-3 text-sm hover:bg-white/5 transition-colors"
              onClick={() => setSchemaOpen(v => !v)}
            >
              <div className="flex items-center gap-2 text-muted-foreground">
                <Database className="h-4 w-4" />
                View Table Schema
              </div>
              <Table className={cn('h-4 w-4 transition-transform text-muted-foreground', schemaOpen && 'rotate-90')} />
            </button>
            {schemaOpen && (
              <pre className="px-5 pb-4 text-xs text-emerald-300 font-mono overflow-x-auto no-select whitespace-pre-wrap">
                {currentQuestion.schema_sql}
              </pre>
            )}
          </div>

          {/* Result panel */}
          {(result || sqlError || pointsEarned !== null) && (
            <div className={cn(
              'rounded-2xl border p-4 space-y-3',
              result?.isCorrect
                ? 'border-emerald-500/30 bg-emerald-500/5'
                : 'border-rose-500/30 bg-rose-500/5'
            )}>
              {pointsEarned !== null && result?.isCorrect ? (
                <div className="flex items-center gap-2">
                  <CheckCircle2 className="h-5 w-5 text-emerald-400" />
                  <span className="font-semibold text-emerald-400">Correct! +{pointsEarned} points</span>
                </div>
              ) : sqlError ? (
                <div className="space-y-2">
                  <div className="flex items-center gap-2 text-rose-400 font-medium">
                    <XCircle className="h-4 w-4" /> SQL Error
                  </div>
                  <pre className="text-xs text-rose-300 font-mono whitespace-pre-wrap">{sqlError}</pre>
                </div>
              ) : result && !result.isCorrect ? (
                <div className="space-y-3">
                  <div className="flex items-center gap-2 text-rose-400 font-medium">
                    <XCircle className="h-4 w-4" />
                    {attempt > MAX_ATTEMPTS ? 'No more attempts' : 'Incorrect — try again'}
                  </div>
                  <div className="grid grid-cols-2 gap-3 text-xs">
                    <div>
                      <div className="text-muted-foreground mb-1">Your output ({result.userOutput.length} rows)</div>
                      <pre className="font-mono bg-black/20 rounded p-2 overflow-x-auto max-h-24">
                        {JSON.stringify(result.userOutput.slice(0, 5), null, 2)}
                      </pre>
                    </div>
                    <div>
                      <div className="text-muted-foreground mb-1">Expected ({result.expectedOutput.length} rows)</div>
                      <pre className="font-mono bg-black/20 rounded p-2 overflow-x-auto max-h-24">
                        {JSON.stringify(result.expectedOutput.slice(0, 5), null, 2)}
                      </pre>
                    </div>
                  </div>
                </div>
              ) : null}
            </div>
          )}
        </div>

        {/* Right: Editor */}
        <div className="flex flex-col gap-4">
          <div
            className="rounded-2xl border border-white/10 overflow-hidden"
            onPaste={e => e.preventDefault()}
            onContextMenu={e => e.preventDefault()}
          >
            <div className="flex items-center gap-2 px-4 py-2.5 border-b border-white/5 bg-black/20">
              <div className="flex gap-1.5">
                <div className="h-3 w-3 rounded-full bg-rose-500/60" />
                <div className="h-3 w-3 rounded-full bg-amber-500/60" />
                <div className="h-3 w-3 rounded-full bg-emerald-500/60" />
              </div>
              <span className="text-xs text-muted-foreground ml-2 font-mono">query.sql</span>
              <span className="ml-auto text-xs text-muted-foreground flex items-center gap-1">
                <AlertTriangle className="h-3 w-3 text-amber-400" />
                Paste disabled
              </span>
            </div>
            <MonacoEditor
              key={currentIdx}
              height="460px"
              language="sql"
              value={sql}
              onChange={v => setSqlMap(prev => ({ ...prev, [currentIdx]: v ?? '' }))}
              onMount={handleEditorMount}
              theme="vs-dark"
              options={{
                fontSize: 14,
                fontFamily: 'var(--font-mono), "Fira Code", monospace',
                minimap: { enabled: false },
                scrollBeyondLastLine: false,
                lineNumbers: 'on',
                renderLineHighlight: 'all',
                padding: { top: 12, bottom: 12 },
                wordWrap: 'on',
                suggest: { showKeywords: true },
                readOnly: isDone,
              }}
            />
          </div>

          {/* Actions */}
          <div className="flex items-center gap-3">
            <Button
              variant="outline"
              size="sm"
              className="gap-2 border-white/10 hover:bg-white/5"
              onClick={handleReset}
              disabled={isDone}
            >
              <RotateCcw className="h-4 w-4" />
              Reset
            </Button>

            {result && !result.isCorrect && attempt < MAX_ATTEMPTS && !isDone && (
              <Button
                variant="outline"
                size="sm"
                onClick={handleRetry}
                className="gap-2 border-amber-500/30 text-amber-400 hover:bg-amber-500/10"
              >
                Try Again ({MAX_ATTEMPTS - attempt} left)
              </Button>
            )}

            <div className="ml-auto">
              {isDone ? (
                <span className={cn(
                  'text-sm font-medium flex items-center gap-1.5',
                  questionStatus === 'correct' ? 'text-emerald-400' : 'text-rose-400'
                )}>
                  {questionStatus === 'correct'
                    ? <><CheckCircle2 className="h-4 w-4" /> Answered</>
                    : <><XCircle className="h-4 w-4" /> No more attempts</>}
                </span>
              ) : (
                <Button
                  size="sm"
                  className="gap-2 bg-emerald-600 hover:bg-emerald-500"
                  onClick={handleRun}
                  disabled={running || submitting}
                >
                  {running || submitting
                    ? <Loader2 className="h-4 w-4 animate-spin" />
                    : <Play className="h-4 w-4" />}
                  Run Query
                </Button>
              )}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
