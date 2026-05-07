// Formats a total-seconds value as HH:MM:SS for the next-challenge countdown.
export function formatCountdown(totalSeconds: number): string {
  const h = Math.floor(totalSeconds / 3600);
  const m = Math.floor((totalSeconds % 3600) / 60);
  const s = totalSeconds % 60;
  return `${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`;
}

// Returns how many seconds remain until the next UTC midnight (when a new daily challenge unlocks).
export function secondsUntilNextUTCMidnight(): number {
  const now = new Date();
  const midnight = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate() + 1));
  return Math.floor((midnight.getTime() - now.getTime()) / 1000);
}

// Formats seconds as M:SS for the in-session timer display.
export function formatTime(seconds: number): string {
  const m = Math.floor(seconds / 60);
  const s = seconds % 60;
  return `${m}:${s.toString().padStart(2, '0')}`;
}

// Returns a "+N pts" label string for displaying points earned.
export function formatPoints(points: number): string {
  return `+${points} pts`;
}

// Returns a medal emoji for top 3 ranks or "#N" for all others.
export function getRankSuffix(rank: number): string {
  if (rank === 1) return '🥇';
  if (rank === 2) return '🥈';
  if (rank === 3) return '🥉';
  return `#${rank}`;
}

// Maps a difficulty label to its Tailwind text-color class.
export function difficultyColor(difficulty: string): string {
  switch (difficulty) {
    case 'Easy': return 'text-emerald-400';
    case 'Medium': return 'text-amber-400';
    case 'Hard': return 'text-rose-400';
    default: return 'text-slate-400';
  }
}

// Maps a SQL concept label to its Tailwind background + text badge classes.
export function conceptColor(concept: string): string {
  const map: Record<string, string> = {
    'Filtering': 'bg-blue-500/20 text-blue-300',
    'Aggregations': 'bg-purple-500/20 text-purple-300',
    'JOINs': 'bg-orange-500/20 text-orange-300',
    'Subqueries': 'bg-pink-500/20 text-pink-300',
    'Window Functions': 'bg-cyan-500/20 text-cyan-300',
    'CTEs': 'bg-teal-500/20 text-teal-300',
    'Grouping': 'bg-violet-500/20 text-violet-300',
  };
  return map[concept] ?? 'bg-slate-500/20 text-slate-300';
}
