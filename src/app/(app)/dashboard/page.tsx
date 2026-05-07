'use client';

import { useState, useEffect, useMemo } from 'react';
import { useRouter } from 'next/navigation';
import { createClient } from '@/lib/supabase/client';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import {
  Zap, Trophy, CheckCircle2, Target, Loader2, ChevronRight,
  BookOpen, BarChart3, Clock, AlertCircle,
} from 'lucide-react';
import type { LeaderboardEntry } from '@/types';
import { useChallenge } from '@/hooks/useChallenge';
import { ChallengeRulesModal } from '@/components/shared/ChallengeRulesModal';
import { formatCountdown } from '@/lib/utils/formatters';

const concepts = ['Filtering', 'Aggregations', 'JOINs', 'Subqueries', 'Window Functions', 'CTEs', 'Grouping'];

export default function DashboardPage() {
  const router = useRouter();
  const supabase = useMemo(() => createClient(), []);
  const [stats, setStats] = useState<LeaderboardEntry | null>(null);
  const [rank, setRank] = useState<number | null>(null);
  const [rulesOpen, setRulesOpen] = useState(false);

  const { status, preparing, starting, prepareChallenge, startChallenge } = useChallenge();

  useEffect(() => {
    (async () => {
      const { data: { user } } = await supabase.auth.getUser();
      if (!user) return;

      const { data: entry } = await supabase
        .from('leaderboard_entries')
        .select('*')
        .eq('user_id', user.id)
        .single();

      if (entry) {
        setStats(entry as LeaderboardEntry);
        const { count } = await supabase
          .from('leaderboard_entries')
          .select('*', { count: 'exact', head: true })
          .gt('total_points', entry.total_points);
        setRank((count ?? 0) + 1);
      }
    })();
  }, [supabase]);

  async function handleChallengeClick() {
    const { phase, activeSessionId } = status;
    if (phase === 'in-progress' && activeSessionId) {
      router.push(`/session/${activeSessionId}`);
      return;
    }
    if (phase === 'ready' || phase === 'error') {
      // Generate questions first (no-op if already generated), then show modal
      const ready = await prepareChallenge();
      if (ready) setRulesOpen(true);
    }
  }

  function handleStart() {
    setRulesOpen(false);
    startChallenge();
  }

  function renderButton() {
    const { phase, secondsUntilNext, error } = status;

    if (phase === 'loading') {
      return (
        <Button disabled className="gap-2 h-11 px-6 min-w-[200px]">
          <Loader2 className="h-4 w-4 animate-spin" /> Loading...
        </Button>
      );
    }

    if (preparing) {
      return (
        <Button disabled className="gap-2 h-11 px-6 min-w-[200px]">
          <Loader2 className="h-4 w-4 animate-spin" /> Preparing challenge...
        </Button>
      );
    }

    if (phase === 'done') {
      return (
        <div className="flex flex-col items-end gap-1">
          <Button disabled className="gap-2 h-11 px-6 min-w-[200px] opacity-60 cursor-not-allowed">
            <Clock className="h-4 w-4" />
            Next challenge in {formatCountdown(secondsUntilNext)}
          </Button>
          <span className="text-xs text-muted-foreground">Come back tomorrow!</span>
        </div>
      );
    }

    if (phase === 'in-progress') {
      return (
        <Button
          onClick={handleChallengeClick}
          className="gap-2 bg-amber-600 hover:bg-amber-500 h-11 px-6"
        >
          <Zap className="h-4 w-4" /> Resume Challenge <ChevronRight className="h-4 w-4" />
        </Button>
      );
    }

    if (phase === 'error') {
      return (
        <div className="flex flex-col items-end gap-1">
          <Button
            onClick={handleChallengeClick}
            className="gap-2 bg-blue-600 hover:bg-blue-500 h-11 px-6"
          >
            <Zap className="h-4 w-4" /> SQL Challenge <ChevronRight className="h-4 w-4" />
          </Button>
          {error && (
            <span className="flex items-center gap-1 text-xs text-rose-400">
              <AlertCircle className="h-3 w-3" /> {error}
            </span>
          )}
        </div>
      );
    }

    // phase === 'ready'
    return (
      <Button
        onClick={handleChallengeClick}
        disabled={starting}
        className="gap-2 bg-blue-600 hover:bg-blue-500 h-11 px-6"
      >
        {starting ? (
          <><Loader2 className="h-4 w-4 animate-spin" /> Starting...</>
        ) : (
          <><Zap className="h-4 w-4" /> SQL Challenge <ChevronRight className="h-4 w-4" /></>
        )}
      </Button>
    );
  }

  return (
    <div className="mx-auto max-w-5xl px-4 sm:px-6 py-10 space-y-8">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold">Dashboard</h1>
          <p className="text-muted-foreground text-sm mt-1">
            Ready to push your SQL skills further?
          </p>
        </div>
        {renderButton()}
      </div>

      {/* Stats */}
      <div className="grid grid-cols-2 sm:grid-cols-4 gap-4">
        {[
          {
            label: 'Total Points',
            value: stats?.total_points ?? 0,
            icon: Trophy,
            color: 'text-amber-400',
            bg: 'bg-amber-500/10',
          },
          {
            label: 'Global Rank',
            value: rank ? `#${rank}` : '—',
            icon: BarChart3,
            color: 'text-blue-400',
            bg: 'bg-blue-500/10',
          },
          {
            label: 'Sessions',
            value: stats?.sessions_played ?? 0,
            icon: BookOpen,
            color: 'text-purple-400',
            bg: 'bg-purple-500/10',
          },
          {
            label: 'Correct',
            value: stats?.correct_answers ?? 0,
            icon: CheckCircle2,
            color: 'text-emerald-400',
            bg: 'bg-emerald-500/10',
          },
        ].map(({ label, value, icon: Icon, color, bg }) => (
          <Card key={label} className="border-white/5 bg-card">
            <CardContent className="pt-5 pb-4 px-5">
              <div className={`inline-flex h-9 w-9 items-center justify-center rounded-lg ${bg} mb-3`}>
                <Icon className={`h-4 w-4 ${color}`} />
              </div>
              <div className="text-2xl font-bold">{value}</div>
              <div className="text-xs text-muted-foreground mt-0.5">{label}</div>
            </CardContent>
          </Card>
        ))}
      </div>

      {/* Session info */}
      <Card className="border-white/5 bg-card">
        <CardHeader className="pb-3">
          <CardTitle className="text-base flex items-center gap-2">
            <Target className="h-4 w-4 text-blue-400" />
            What to expect in a session
          </CardTitle>
        </CardHeader>
        <CardContent className="space-y-4">
          <p className="text-sm text-muted-foreground">
            Each daily challenge gives you <strong className="text-foreground">10 AI-generated questions</strong> — 4 Easy, 4 Medium, and 2 Hard — with a <strong className="text-foreground">5-minute</strong> contest timer. All players answer the same questions each day, so rankings are fair. Answer quickly to earn bonus points and use up to 3 attempts per question.
          </p>
          <div className="grid grid-cols-3 gap-3 text-center">
            {[
              { label: 'Easy', pts: '10 pts', bonus: '+ speed bonus', color: 'text-emerald-400', bg: 'bg-emerald-500/10' },
              { label: 'Medium', pts: '20 pts', bonus: '+ speed bonus', color: 'text-amber-400', bg: 'bg-amber-500/10' },
              { label: 'Hard', pts: '30 pts', bonus: '+ speed bonus', color: 'text-rose-400', bg: 'bg-rose-500/10' },
            ].map(({ label, pts, bonus, color, bg }) => (
              <div key={label} className={`rounded-xl ${bg} p-4 space-y-1`}>
                <div className={`font-semibold ${color}`}>{label}</div>
                <div className="text-sm font-medium">{pts}</div>
                <div className="text-xs text-muted-foreground">{bonus}</div>
              </div>
            ))}
          </div>
        </CardContent>
      </Card>

      {/* Concepts */}
      <Card className="border-white/5 bg-card">
        <CardHeader className="pb-3">
          <CardTitle className="text-base">SQL Concepts Covered</CardTitle>
        </CardHeader>
        <CardContent>
          <div className="flex flex-wrap gap-2">
            {concepts.map((c) => (
              <span key={c} className="rounded-full border border-white/10 bg-white/5 px-3 py-1 text-sm text-muted-foreground">
                {c}
              </span>
            ))}
          </div>
        </CardContent>
      </Card>

      <ChallengeRulesModal
        open={rulesOpen}
        onClose={() => setRulesOpen(false)}
        onStart={handleStart}
        starting={starting}
      />
    </div>
  );
}
