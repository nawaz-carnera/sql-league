'use client';

import { useEffect, useState, useMemo } from 'react';
import { useRouter } from 'next/navigation';
import { CheckCircle2, ChevronLeft, ChevronRight } from 'lucide-react';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import { cn } from '@/lib/utils';
import { difficultyColor, conceptColor } from '@/lib/utils/formatters';
import type { QuestionWithSolved } from '@/types';

const DIFFICULTIES = ['All', 'Easy', 'Medium', 'Hard'] as const;
const CONCEPTS = ['All', 'Filtering', 'Aggregations', 'JOINs', 'Subqueries', 'Window Functions', 'CTEs', 'Grouping'] as const;
const PAGE_SIZE = 30;

type DifficultyFilter = typeof DIFFICULTIES[number];
type ConceptFilter = typeof CONCEPTS[number];

// Module-level cache — survives client-side navigation without re-fetch
let cachedQuestions: QuestionWithSolved[] | null = null;

export default function QuestionsPage() {
  const router = useRouter();
  const [questions, setQuestions] = useState<QuestionWithSolved[]>(cachedQuestions ?? []);
  const [loading, setLoading] = useState(cachedQuestions === null);
  const [difficulty, setDifficulty] = useState<DifficultyFilter>('All');
  const [concept, setConcept] = useState<ConceptFilter>('All');
  const [page, setPage] = useState(1);

  useEffect(() => {
    fetch('/api/questions')
      .then((r) => r.json())
      .then((data) => {
        const list = Array.isArray(data) ? data : [];
        cachedQuestions = list;
        setQuestions(list);
        setLoading(false);
      })
      .catch(() => {
        if (cachedQuestions === null) setLoading(false);
      });
  }, []);

  const filtered = useMemo(() => {
    return questions.filter((q) => {
      if (difficulty !== 'All' && q.difficulty !== difficulty) return false;
      if (concept !== 'All' && q.concept !== concept) return false;
      return true;
    });
  }, [questions, difficulty, concept]);

  useEffect(() => {
    setPage(1);
  }, [difficulty, concept]);

  const totalPages = Math.max(1, Math.ceil(filtered.length / PAGE_SIZE));
  const paginated = useMemo(
    () => filtered.slice((page - 1) * PAGE_SIZE, page * PAGE_SIZE),
    [filtered, page]
  );

  const solvedCount = questions.filter((q) => q.solved).length;

  return (
    <div className="mx-auto max-w-5xl px-4 sm:px-6 lg:px-8 py-8">
      {/* Header */}
      <div className="mb-6 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
        <div>
          <h1 className="text-2xl font-bold">SQL Questions</h1>
          {!loading && (
            <p className="text-sm text-muted-foreground mt-0.5">
              {questions.length} questions · {solvedCount} solved
            </p>
          )}
        </div>

        {/* Filters */}
        <div className="flex flex-wrap gap-2">
          <div className="flex gap-1 rounded-lg border border-white/10 p-1">
            {DIFFICULTIES.map((d) => (
              <button
                key={d}
                onClick={() => setDifficulty(d)}
                className={cn(
                  'rounded px-3 py-1 text-sm font-medium transition-colors',
                  difficulty === d
                    ? 'bg-white/10 text-foreground'
                    : 'text-muted-foreground hover:text-foreground'
                )}
              >
                {d}
              </button>
            ))}
          </div>
          <select
            value={concept}
            onChange={(e) => setConcept(e.target.value as ConceptFilter)}
            className="rounded-lg border border-white/10 bg-background px-3 py-1.5 text-sm text-muted-foreground focus:outline-none focus:ring-1 focus:ring-white/20"
          >
            {CONCEPTS.map((c) => (
              <option key={c} value={c}>{c}</option>
            ))}
          </select>
        </div>
      </div>

      {/* Table */}
      <div className="rounded-xl border border-white/10 overflow-hidden">
        {/* Table header */}
        <div className="grid grid-cols-[2rem_1fr_auto_auto_auto] gap-4 px-4 py-2.5 text-xs font-medium text-muted-foreground border-b border-white/10 bg-white/[0.02]">
          <span />
          <span>Title</span>
          <span className="hidden sm:block">Concept</span>
          <span>Difficulty</span>
          <span className="hidden sm:block">Status</span>
        </div>

        {loading ? (
          <div className="py-20 text-center text-sm text-muted-foreground">Loading questions…</div>
        ) : filtered.length === 0 ? (
          <div className="py-20 text-center text-sm text-muted-foreground">No questions match the selected filters.</div>
        ) : (
          paginated.map((q, idx) => (
            <button
              key={q.id}
              onClick={() => router.push(`/questions/${q.id}`)}
              className={cn(
                'w-full grid grid-cols-[2rem_1fr_auto_auto_auto] gap-4 px-4 py-3.5 text-left text-sm transition-colors hover:bg-white/[0.04] border-b border-white/5 last:border-0',
                q.solved && 'bg-emerald-500/5'
              )}
            >
              {/* Number + solved icon */}
              <span className="flex items-center justify-center">
                {q.solved ? (
                  <CheckCircle2 className="h-4 w-4 text-emerald-400 shrink-0" />
                ) : (
                  <span className="text-xs text-muted-foreground">{(page - 1) * PAGE_SIZE + idx + 1}</span>
                )}
              </span>

              {/* Title */}
              <span className={cn('font-medium truncate', q.solved && 'text-emerald-300')}>
                {q.title}
              </span>

              {/* Concept */}
              <span className="hidden sm:flex items-center">
                <Badge variant="secondary" className={cn('text-xs', conceptColor(q.concept))}>
                  {q.concept}
                </Badge>
              </span>

              {/* Difficulty */}
              <span className="flex items-center">
                <span className={cn('text-xs font-semibold', difficultyColor(q.difficulty))}>
                  {q.difficulty}
                </span>
              </span>

              {/* Status */}
              <span className="hidden sm:flex items-center">
                {q.solved ? (
                  <span className="text-xs text-emerald-400 font-medium">Solved</span>
                ) : (
                  <span className="text-xs text-muted-foreground">—</span>
                )}
              </span>
            </button>
          ))
        )}
      </div>

      {!loading && filtered.length > 0 && (
        <div className="mt-4 flex items-center justify-between">
          <p className="text-xs text-muted-foreground">
            Showing {(page - 1) * PAGE_SIZE + 1}–{Math.min(page * PAGE_SIZE, filtered.length)} of {filtered.length} questions
          </p>

          <div className="flex items-center gap-1">
            <Button
              variant="ghost"
              size="sm"
              className="h-8 w-8 p-0 border border-white/10"
              onClick={() => setPage((p) => Math.max(1, p - 1))}
              disabled={page === 1}
            >
              <ChevronLeft className="h-4 w-4" />
            </Button>

            {Array.from({ length: totalPages }, (_, i) => i + 1)
              .filter((p) => p === 1 || p === totalPages || Math.abs(p - page) <= 2)
              .reduce<(number | '...')[]>((acc, p, i, arr) => {
                if (i > 0 && p - (arr[i - 1] as number) > 1) acc.push('...');
                acc.push(p);
                return acc;
              }, [])
              .map((item, i) =>
                item === '...' ? (
                  <span key={`ellipsis-${i}`} className="px-1 text-xs text-muted-foreground">…</span>
                ) : (
                  <Button
                    key={item}
                    variant="ghost"
                    size="sm"
                    className={cn(
                      'h-8 w-8 p-0 text-xs border',
                      page === item
                        ? 'border-blue-500/50 bg-blue-500/10 text-blue-400'
                        : 'border-white/10 text-muted-foreground hover:text-foreground'
                    )}
                    onClick={() => setPage(item as number)}
                  >
                    {item}
                  </Button>
                )
              )}

            <Button
              variant="ghost"
              size="sm"
              className="h-8 w-8 p-0 border border-white/10"
              onClick={() => setPage((p) => Math.min(totalPages, p + 1))}
              disabled={page === totalPages}
            >
              <ChevronRight className="h-4 w-4" />
            </Button>
          </div>
        </div>
      )}
    </div>
  );
}
