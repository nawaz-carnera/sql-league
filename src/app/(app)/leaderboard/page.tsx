'use client';

import { useLeaderboard } from '@/hooks/useLeaderboard';
import { useAuth } from '@/hooks/useAuth';
import { AnimatePresence, motion } from 'framer-motion';
import { Trophy, Zap, Loader2, CheckCircle2, BookOpen, Wifi } from 'lucide-react';
import { cn } from '@/lib/utils';

const MEDAL: Record<number, string> = { 1: '🥇', 2: '🥈', 3: '🥉' };

export default function LeaderboardPage() {
  const { entries, loading } = useLeaderboard();
  const { user } = useAuth();

  return (
    <div className="mx-auto max-w-3xl px-4 sm:px-6 py-10 space-y-8">
      {/* Header */}
      <div className="text-center space-y-2">
        <div className="flex items-center justify-center gap-2 mb-3">
          <div className="flex h-12 w-12 items-center justify-center rounded-xl bg-amber-500/10 ring-1 ring-amber-500/30">
            <Trophy className="h-6 w-6 text-amber-400" />
          </div>
        </div>
        <h1 className="text-3xl font-bold">Global Leaderboard</h1>
        <div className="flex items-center justify-center gap-1.5 text-sm text-emerald-400">
          <Wifi className="h-3.5 w-3.5 animate-pulse" />
          Refreshes every 5 seconds
        </div>
      </div>

      {/* Column headers */}
      <div className="grid grid-cols-[3rem_1fr_auto_auto_auto] gap-4 px-4 text-xs text-muted-foreground uppercase tracking-wider">
        <div>Rank</div>
        <div>Player</div>
        <div className="text-right flex items-center gap-1 justify-end">
          <Zap className="h-3 w-3" /> Points
        </div>
        <div className="text-right hidden sm:flex items-center gap-1 justify-end">
          <CheckCircle2 className="h-3 w-3" /> Correct
        </div>
        <div className="text-right hidden sm:flex items-center gap-1 justify-end">
          <BookOpen className="h-3 w-3" /> Sessions
        </div>
      </div>

      {/* Entries */}
      {loading ? (
        <div className="flex items-center justify-center py-20">
          <Loader2 className="h-6 w-6 animate-spin text-blue-400" />
        </div>
      ) : entries.length === 0 ? (
        <div className="text-center py-20 text-muted-foreground">
          <Trophy className="h-12 w-12 mx-auto mb-4 opacity-30" />
          <p>No entries yet. Be the first to compete!</p>
        </div>
      ) : (
        <ul className="space-y-2">
          <AnimatePresence initial={false}>
            {entries.map((entry, i) => {
              const rank = i + 1;
              const isMe = entry.user_id === user?.id;
              return (
                <motion.li
                  key={entry.user_id}
                  layout
                  initial={{ opacity: 0, y: -10 }}
                  animate={{ opacity: 1, y: 0 }}
                  exit={{ opacity: 0 }}
                  transition={{ duration: 0.3 }}
                >
                  <div
                    className={cn(
                      'grid grid-cols-[3rem_1fr_auto_auto_auto] gap-4 items-center rounded-xl border px-4 py-3.5',
                      isMe
                        ? 'border-blue-500/30 bg-blue-500/5 ring-1 ring-blue-500/20'
                        : 'border-white/5 bg-card hover:border-white/10 transition-colors',
                      rank === 1 && 'border-amber-500/20 bg-amber-500/5'
                    )}
                  >
                    {/* Rank */}
                    <div className="text-center">
                      {MEDAL[rank] ? (
                        <span className="text-xl">{MEDAL[rank]}</span>
                      ) : (
                        <span className={cn('font-mono font-bold text-sm', isMe ? 'text-blue-400' : 'text-muted-foreground')}>
                          #{rank}
                        </span>
                      )}
                    </div>

                    {/* Username */}
                    <div className="flex items-center gap-2 min-w-0">
                      <div className={cn(
                        'flex h-8 w-8 flex-shrink-0 items-center justify-center rounded-full text-sm font-bold',
                        isMe ? 'bg-blue-500/20 text-blue-300' : 'bg-white/10 text-foreground'
                      )}>
                        {entry.username.charAt(0).toUpperCase()}
                      </div>
                      <div className="min-w-0">
                        <div className={cn('font-medium truncate', isMe && 'text-blue-300')}>
                          {entry.username}
                          {isMe && <span className="ml-2 text-xs text-blue-400">(you)</span>}
                        </div>
                      </div>
                    </div>

                    {/* Points */}
                    <div className={cn('text-right font-bold tabular-nums', rank === 1 ? 'text-amber-400' : 'text-foreground')}>
                      {entry.total_points.toLocaleString()}
                    </div>

                    {/* Correct */}
                    <div className="text-right text-sm text-emerald-400 hidden sm:block tabular-nums">
                      {entry.correct_answers}
                    </div>

                    {/* Sessions */}
                    <div className="text-right text-sm text-muted-foreground hidden sm:block tabular-nums">
                      {entry.sessions_played}
                    </div>
                  </div>
                </motion.li>
              );
            })}
          </AnimatePresence>
        </ul>
      )}
    </div>
  );
}
