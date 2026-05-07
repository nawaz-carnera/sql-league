'use client';

import { useEffect, useState, useRef } from 'react';
import { useParams, useRouter } from 'next/navigation';
import dynamic from 'next/dynamic';
import { executeQuery } from '@/lib/sql-engine/executor';
import { validateResult } from '@/lib/sql-engine/validator';
import { Button } from '@/components/ui/button';
import { Badge } from '@/components/ui/badge';
import {
  Play, RotateCcw, CheckCircle2, XCircle, Database,
  Loader2, Table, ArrowLeft, Lightbulb, ChevronDown,
} from 'lucide-react';
import { cn } from '@/lib/utils';
import { difficultyColor, conceptColor } from '@/lib/utils/formatters';
import type { QuestionWithSolved, ValidationResult } from '@/types';

const MonacoEditor = dynamic(() => import('@monaco-editor/react'), { ssr: false });

const INITIAL_SQL = '-- Write your SQL query here\nSELECT ';

export default function QuestionPracticePage() {
  const params = useParams();
  const router = useRouter();
  const questionId = params.questionId as string;
  const editorRef = useRef<import('monaco-editor').editor.IStandaloneCodeEditor | null>(null);

  const [question, setQuestion] = useState<QuestionWithSolved | null>(null);
  const [loading, setLoading] = useState(true);
  const [sql, setSql] = useState(INITIAL_SQL);
  const [running, setRunning] = useState(false);
  const [result, setResult] = useState<ValidationResult | null>(null);
  const [sqlError, setSqlError] = useState<string | null>(null);
  const [solved, setSolved] = useState(false);
  const [schemaOpen, setSchemaOpen] = useState(false);
  const [hintOpen, setHintOpen] = useState(false);
  const [hint, setHint] = useState<string | null>(null);
  const [hintLoading, setHintLoading] = useState(false);

  useEffect(() => {
    fetch(`/api/questions/${questionId}`)
      .then((r) => r.json())
      .then((data) => {
        if (data?.id) {
          setQuestion(data);
          setSolved(data.solved);
        }
        setLoading(false);
      })
      .catch(() => setLoading(false));
  }, [questionId]);

  function handleEditorMount(editor: import('monaco-editor').editor.IStandaloneCodeEditor) {
    editorRef.current = editor;
  }

  async function handleRun() {
    if (!question || running || solved) return;
    setRunning(true);
    setSqlError(null);
    setResult(null);

    const { rows, error } = await executeQuery(question.schema_sql, sql);
    setRunning(false);

    if (error) {
      setSqlError(error);
      return;
    }

    const validation = validateResult(rows, question.expected_output, question.ordered_output);
    setResult(validation);

    if (validation.isCorrect && !solved) {
      setSolved(true);
      // Persist to DB (fire and forget — UI already updated optimistically)
      fetch(`/api/questions/${questionId}/solve`, { method: 'POST' }).catch(() => {});
    }
  }

  function handleReset() {
    setSql(INITIAL_SQL);
    setResult(null);
    setSqlError(null);
  }

  async function handleHint() {
    if (!hintOpen) {
      setHintOpen(true);
      if (!hint) {
        setHintLoading(true);
        const res = await fetch(`/api/questions/${questionId}/hint`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ failedSql: result && !result.isCorrect ? sql : undefined }),
        });
        const data = await res.json();
        setHint(data.hint ?? 'No hint available.');
        setHintLoading(false);
      }
    } else {
      setHintOpen(false);
    }
  }

  if (loading) {
    return (
      <div className="min-h-[80vh] flex items-center justify-center">
        <Loader2 className="h-8 w-8 animate-spin text-blue-400" />
      </div>
    );
  }

  if (!question) {
    return (
      <div className="min-h-[80vh] flex items-center justify-center">
        <p className="text-muted-foreground">Question not found.</p>
      </div>
    );
  }

  return (
    <div className="mx-auto max-w-7xl px-4 sm:px-6 py-6 space-y-4">
      {/* Breadcrumb */}
      <button
        onClick={() => router.push('/questions')}
        className="flex items-center gap-1.5 text-sm text-muted-foreground hover:text-foreground transition-colors"
      >
        <ArrowLeft className="h-4 w-4" />
        Questions
      </button>

      {/* Main 2-col layout */}
      <div className="grid lg:grid-cols-2 gap-5 min-h-[75vh]">
        {/* Left: Question */}
        <div className="space-y-4">
          <div className="rounded-2xl border border-white/5 bg-card p-6 space-y-4">
            {/* Badges */}
            <div className="flex flex-wrap items-center gap-2">
              <Badge className={cn('text-xs font-medium', difficultyColor(question.difficulty))}>
                {question.difficulty}
              </Badge>
              <span className={cn('text-xs px-2 py-0.5 rounded-full font-medium', conceptColor(question.concept))}>
                {question.concept}
              </span>
              <span className="text-xs text-muted-foreground">{question.points} pts</span>
              {solved && (
                <span className="ml-auto flex items-center gap-1 text-xs font-semibold text-emerald-400">
                  <CheckCircle2 className="h-3.5 w-3.5" />
                  Solved
                </span>
              )}
            </div>

            {/* Title */}
            <h1 className="text-lg font-semibold">{question.title}</h1>

            {/* Description */}
            <div className="text-sm text-muted-foreground leading-relaxed">
              {question.description.split('`').map((part, i) =>
                i % 2 === 1 ? (
                  <code key={i} className="px-1.5 py-0.5 rounded bg-white/10 text-foreground font-mono text-xs">
                    {part}
                  </code>
                ) : (
                  <span key={i}>{part}</span>
                )
              )}
            </div>
          </div>

          {/* Schema viewer */}
          <div className="rounded-2xl border border-white/5 bg-card overflow-hidden">
            <button
              className="w-full flex items-center justify-between px-5 py-3 text-sm hover:bg-white/5 transition-colors"
              onClick={() => setSchemaOpen((v) => !v)}
            >
              <div className="flex items-center gap-2 text-muted-foreground">
                <Database className="h-4 w-4" />
                View Table Schema
              </div>
              <Table className={cn('h-4 w-4 transition-transform text-muted-foreground', schemaOpen && 'rotate-90')} />
            </button>
            {schemaOpen && (
              <pre className="px-5 pb-4 text-xs text-emerald-300 font-mono overflow-x-auto whitespace-pre-wrap">
                {question.schema_sql}
              </pre>
            )}
          </div>

          {/* Result panel */}
          {(result || sqlError) && (
            <div className={cn(
              'rounded-2xl border p-4 space-y-3',
              result?.isCorrect
                ? 'border-emerald-500/30 bg-emerald-500/5'
                : 'border-rose-500/30 bg-rose-500/5'
            )}>
              {result?.isCorrect ? (
                <div className="flex items-center gap-2">
                  <CheckCircle2 className="h-5 w-5 text-emerald-400" />
                  <span className="font-semibold text-emerald-400">Correct! Well done.</span>
                </div>
              ) : sqlError ? (
                <div className="space-y-2">
                  <div className="flex items-center gap-2 text-rose-400 font-medium">
                    <XCircle className="h-4 w-4" /> SQL Error
                  </div>
                  <pre className="text-xs text-rose-300 font-mono whitespace-pre-wrap">{sqlError}</pre>
                </div>
              ) : result ? (
                <div className="space-y-3">
                  <div className="flex items-center gap-2 text-rose-400 font-medium">
                    <XCircle className="h-4 w-4" /> Incorrect — check your output
                  </div>
                  <div className="grid grid-cols-2 gap-3 text-xs">
                    <div>
                      <div className="text-muted-foreground mb-1">Your output ({result.userOutput.length} rows)</div>
                      <pre className="font-mono bg-black/20 rounded p-2 overflow-x-auto max-h-28">
                        {JSON.stringify(result.userOutput.slice(0, 5), null, 2)}
                      </pre>
                    </div>
                    <div>
                      <div className="text-muted-foreground mb-1">Expected ({result.expectedOutput.length} rows)</div>
                      <pre className="font-mono bg-black/20 rounded p-2 overflow-x-auto max-h-28">
                        {JSON.stringify(result.expectedOutput.slice(0, 5), null, 2)}
                      </pre>
                    </div>
                  </div>
                </div>
              ) : null}
            </div>
          )}

          {/* Hint panel */}
          <div className="rounded-2xl border border-white/5 bg-card overflow-hidden">
            <button
              className="w-full flex items-center justify-between px-5 py-3 text-sm hover:bg-white/5 transition-colors"
              onClick={handleHint}
            >
              <div className="flex items-center gap-2 text-muted-foreground">
                <Lightbulb className="h-4 w-4 text-amber-400" />
                Get Hint
              </div>
              <ChevronDown className={cn(
                'h-4 w-4 text-muted-foreground transition-transform',
                hintOpen && 'rotate-180'
              )} />
            </button>
            {hintOpen && (
              <div className="px-5 pb-4 text-sm text-amber-200/80 leading-relaxed">
                {hintLoading ? (
                  <div className="flex items-center gap-2 text-muted-foreground py-2">
                    <Loader2 className="h-4 w-4 animate-spin" />
                    Generating hint…
                  </div>
                ) : (
                  hint
                )}
              </div>
            )}
          </div>
        </div>

        {/* Right: Editor */}
        <div className="flex flex-col gap-4">
          <div className="rounded-2xl border border-white/10 overflow-hidden">
            <div className="flex items-center gap-2 px-4 py-2.5 border-b border-white/5 bg-black/20">
              <div className="flex gap-1.5">
                <div className="h-3 w-3 rounded-full bg-rose-500/60" />
                <div className="h-3 w-3 rounded-full bg-amber-500/60" />
                <div className="h-3 w-3 rounded-full bg-emerald-500/60" />
              </div>
              <span className="text-xs text-muted-foreground ml-2 font-mono">query.sql</span>
            </div>
            <MonacoEditor
              height="480px"
              language="sql"
              value={sql}
              onChange={(v) => setSql(v ?? '')}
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
                readOnly: solved,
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
              disabled={solved}
            >
              <RotateCcw className="h-4 w-4" />
              Reset
            </Button>

            <div className="ml-auto">
              {solved ? (
                <span className="flex items-center gap-1.5 text-sm font-semibold text-emerald-400">
                  <CheckCircle2 className="h-4 w-4" />
                  Solved ✓
                </span>
              ) : (
                <Button
                  size="sm"
                  className="gap-2 bg-emerald-600 hover:bg-emerald-500"
                  onClick={handleRun}
                  disabled={running}
                >
                  {running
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
