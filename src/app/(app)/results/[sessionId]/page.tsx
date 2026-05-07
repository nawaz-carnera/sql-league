import { createClient } from '@/lib/supabase/server';
import { redirect } from 'next/navigation';
import Link from 'next/link';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { Trophy, CheckCircle2, XCircle, Zap, RotateCcw, BarChart3, ChevronRight, MinusCircle } from 'lucide-react';
import { AiHintButton } from '@/components/shared/AiHintButton';
import { cn } from '@/lib/utils';
import { difficultyColor, conceptColor } from '@/lib/utils/formatters';

export default async function ResultsPage({ params }: { params: Promise<{ sessionId: string }> }) {
  const { sessionId } = await params;
  const supabase = await createClient();

  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect('/sign-in');

  const { data: session } = await supabase
    .from('sessions')
    .select('*')
    .eq('id', sessionId)
    .eq('user_id', user.id)
    .single();

  if (!session) redirect('/dashboard');

  // Fetch all questions for this session (in session order)
  const { data: questionsRaw } = await supabase
    .from('questions_public')
    .select('id, title, description, difficulty, concept, points, schema_sql')
    .in('id', session.question_ids);

  const questionMap = Object.fromEntries((questionsRaw ?? []).map(q => [q.id, q]));
  const questions = (session.question_ids as string[]).map(id => questionMap[id]).filter(Boolean);

  // Fetch submissions for this session
  const { data: submissions } = await supabase
    .from('submissions')
    .select('*')
    .eq('session_id', sessionId)
    .eq('user_id', user.id);

  // Per question: find best submission (correct if any, else last)
  const questionRows = questions.map(q => {
    const subs = (submissions ?? []).filter(s => s.question_id === q.id);
    const correct = subs.find(s => s.is_correct);
    const best = correct ?? subs[subs.length - 1] ?? null;
    return { question: q, submission: best, attempts: subs.length };
  });

  const totalEarned = questionRows.reduce((sum, { submission }) => sum + (submission?.points_earned ?? 0), 0);
  const correctCount = questionRows.filter(({ submission }) => submission?.is_correct).length;
  const attempted = questionRows.filter(({ submission }) => submission !== null).length;
  const accuracy = attempted > 0 ? Math.round((correctCount / attempted) * 100) : 0;

  return (
    <div className="mx-auto max-w-3xl px-4 sm:px-6 py-10 space-y-8">
      {/* Header */}
      <div className="text-center space-y-4">
        <div className="inline-flex h-16 w-16 items-center justify-center rounded-2xl bg-amber-500/10 ring-1 ring-amber-500/30 mx-auto">
          <Trophy className="h-8 w-8 text-amber-400" />
        </div>
        <h1 className="text-3xl font-bold">Contest Complete!</h1>
        <p className="text-muted-foreground">Here&apos;s how you did.</p>
      </div>

      {/* Summary cards */}
      <div className="grid grid-cols-3 gap-4">
        {[
          { label: 'Points Earned', value: `+${totalEarned}`, icon: Zap, color: 'text-blue-400', bg: 'bg-blue-500/10' },
          { label: 'Correct', value: `${correctCount}/${questions.length}`, icon: CheckCircle2, color: 'text-emerald-400', bg: 'bg-emerald-500/10' },
          { label: 'Accuracy', value: `${accuracy}%`, icon: BarChart3, color: 'text-purple-400', bg: 'bg-purple-500/10' },
        ].map(({ label, value, icon: Icon, color, bg }) => (
          <Card key={label} className="border-white/5 bg-card text-center">
            <CardContent className="pt-5 pb-4 space-y-2">
              <div className={`inline-flex h-9 w-9 items-center justify-center rounded-lg ${bg} mx-auto`}>
                <Icon className={`h-4 w-4 ${color}`} />
              </div>
              <div className="text-2xl font-bold">{value}</div>
              <div className="text-xs text-muted-foreground">{label}</div>
            </CardContent>
          </Card>
        ))}
      </div>

      {/* Per-question breakdown */}
      <div className="space-y-3">
        <h2 className="font-semibold text-sm text-muted-foreground uppercase tracking-wider px-1">
          Question Breakdown
        </h2>
        {questionRows.map(({ question, submission, attempts }, i) => {
          const status = submission?.is_correct ? 'correct' : submission ? 'failed' : 'skipped';
          return (
            <Card key={question.id} className="border-white/5 bg-card">
              <CardContent className="py-4 px-5 flex items-center gap-4">
                <div className="flex-shrink-0 flex items-center justify-center h-7 w-7 rounded-md bg-white/5 text-xs font-semibold text-muted-foreground">
                  {i + 1}
                </div>
                <div className={cn('flex-shrink-0', status === 'correct' ? 'text-emerald-400' : status === 'failed' ? 'text-rose-400' : 'text-slate-500')}>
                  {status === 'correct'
                    ? <CheckCircle2 className="h-5 w-5" />
                    : status === 'failed'
                      ? <XCircle className="h-5 w-5" />
                      : <MinusCircle className="h-5 w-5" />}
                </div>
                <div className="flex-1 min-w-0">
                  <div className="font-medium text-sm truncate">{question.title ?? 'Unknown'}</div>
                  <div className="flex items-center gap-2 mt-1">
                    <Badge className={cn('text-xs', difficultyColor(question.difficulty ?? 'Easy'))}>
                      {question.difficulty}
                    </Badge>
                    <span className={cn('text-xs px-1.5 py-0.5 rounded-full', conceptColor(question.concept ?? 'Filtering'))}>
                      {question.concept}
                    </span>
                    {attempts > 0 && (
                      <span className="text-xs text-muted-foreground">{attempts} attempt{attempts !== 1 ? 's' : ''}</span>
                    )}
                    {status === 'skipped' && (
                      <span className="text-xs text-slate-500">Skipped</span>
                    )}
                  </div>
                  {status === 'failed' && submission?.user_sql && (
                    <AiHintButton
                      sessionId={sessionId}
                      questionTitle={question.title ?? ''}
                      questionDescription={(question as { description?: string }).description ?? ''}
                      schemaSql={(question as { schema_sql?: string }).schema_sql ?? ''}
                      userSql={submission.user_sql}
                    />
                  )}
                </div>
                <div className="text-right flex-shrink-0">
                  <div className={cn('font-semibold', submission?.points_earned ? 'text-emerald-400' : 'text-muted-foreground')}>
                    +{submission?.points_earned ?? 0}
                  </div>
                  <div className="text-xs text-muted-foreground">pts</div>
                </div>
              </CardContent>
            </Card>
          );
        })}
      </div>

      {/* Actions */}
      <div className="flex flex-col sm:flex-row gap-3 justify-center">
        <Link href="/dashboard">
          <Button variant="outline" className="gap-2 border-white/10 hover:bg-white/5 w-full sm:w-auto">
            <RotateCcw className="h-4 w-4" />
            Back to Dashboard
          </Button>
        </Link>
        <Link href="/leaderboard">
          <Button className="gap-2 bg-blue-600 hover:bg-blue-500 w-full sm:w-auto">
            <Trophy className="h-4 w-4" />
            View Leaderboard
            <ChevronRight className="h-4 w-4" />
          </Button>
        </Link>
      </div>
    </div>
  );
}
