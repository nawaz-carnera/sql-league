import Link from 'next/link';
import { Button } from '@/components/ui/button';
import { Database, Trophy, Zap, Shield, ChevronRight, Code2 } from 'lucide-react';

const features = [
  {
    icon: Code2,
    title: 'Write Real SQL',
    description: 'Solve challenges by writing actual SQL queries — not multiple choice, not fill-in-the-blank.',
    color: 'text-blue-400',
    bg: 'bg-blue-500/10',
    ring: 'ring-blue-500/20',
  },
  {
    icon: Trophy,
    title: 'Live Leaderboard',
    description: 'Watch your rank change in real time as you and other players submit answers.',
    color: 'text-amber-400',
    bg: 'bg-amber-500/10',
    ring: 'ring-amber-500/20',
  },
  {
    icon: Zap,
    title: 'Speed Bonuses',
    description: 'Answer correctly and fast to earn bonus points. Every second counts.',
    color: 'text-purple-400',
    bg: 'bg-purple-500/10',
    ring: 'ring-purple-500/20',
  },
  {
    icon: Shield,
    title: 'Concept-Based Tracks',
    description: 'Questions grouped by JOINs, Aggregations, Window Functions, CTEs and more.',
    color: 'text-emerald-400',
    bg: 'bg-emerald-500/10',
    ring: 'ring-emerald-500/20',
  },
];

const difficulties = [
  { label: 'Easy', color: 'text-emerald-400', bg: 'bg-emerald-500/10', ring: 'ring-emerald-500/30', pts: '10–15 pts' },
  { label: 'Medium', color: 'text-amber-400', bg: 'bg-amber-500/10', ring: 'ring-amber-500/30', pts: '20–30 pts' },
  { label: 'Hard', color: 'text-rose-400', bg: 'bg-rose-500/10', ring: 'ring-rose-500/30', pts: '30–45 pts' },
];

export default function HomePage() {
  return (
    <div className="min-h-screen">
      <nav className="border-b border-white/5 px-6 py-4">
        <div className="mx-auto max-w-6xl flex items-center justify-between">
          <div className="flex items-center gap-2.5">
            <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-blue-500/20 ring-1 ring-blue-500/40">
              <Database className="h-4 w-4 text-blue-400" />
            </div>
            <span className="font-bold text-lg">SQL<span className="text-blue-400">League</span></span>
          </div>
          <div className="flex items-center gap-3">
            <Link href="/sign-in">
              <Button variant="ghost" size="sm" className="text-muted-foreground hover:text-foreground">
                Sign In
              </Button>
            </Link>
            <Link href="/sign-up">
              <Button size="sm" className="bg-blue-600 hover:bg-blue-500">
                Get Started
              </Button>
            </Link>
          </div>
        </div>
      </nav>

      <section className="px-6 pt-24 pb-20 text-center">
        <div className="mx-auto max-w-4xl space-y-8">
          <div className="inline-flex items-center gap-2 rounded-full border border-blue-500/30 bg-blue-500/10 px-4 py-1.5 text-sm text-blue-400">
            <Zap className="h-3.5 w-3.5" />
            Live leaderboard • Real SQL • Speed bonuses
          </div>

          <h1 className="text-5xl sm:text-6xl lg:text-7xl font-bold tracking-tight leading-tight">
            Master SQL through{' '}
            <span className="bg-gradient-to-r from-blue-400 to-purple-400 bg-clip-text text-transparent">
              competition
            </span>
          </h1>

          <p className="mx-auto max-w-2xl text-lg text-muted-foreground leading-relaxed">
            Write real SQL queries against real datasets. Answer faster, earn more points,
            and watch your rank update live on the global leaderboard.
          </p>

          <div className="flex flex-col sm:flex-row items-center justify-center gap-4">
            <Link href="/sign-up">
              <Button size="lg" className="gap-2 bg-blue-600 hover:bg-blue-500 h-12 px-8 text-base">
                Start Competing
                <ChevronRight className="h-5 w-5" />
              </Button>
            </Link>
            <Link href="/leaderboard">
              <Button size="lg" variant="outline" className="gap-2 h-12 px-8 text-base border-white/10 hover:bg-white/5">
                <Trophy className="h-5 w-5 text-amber-400" />
                View Leaderboard
              </Button>
            </Link>
          </div>
        </div>
      </section>

      <section className="px-6 py-12">
        <div className="mx-auto max-w-6xl">
          <div className="flex flex-wrap justify-center gap-4">
            {difficulties.map(({ label, color, bg, ring, pts }) => (
              <div key={label} className={`flex items-center gap-3 rounded-xl ${bg} ring-1 ${ring} px-5 py-3`}>
                <span className={`font-semibold ${color}`}>{label}</span>
                <span className="text-muted-foreground text-sm">{pts}</span>
              </div>
            ))}
          </div>
        </div>
      </section>

      <section className="px-6 py-20">
        <div className="mx-auto max-w-6xl">
          <div className="text-center mb-16 space-y-3">
            <h2 className="text-3xl font-bold">Everything you need to level up</h2>
            <p className="text-muted-foreground">Built for SQL learners who want to practice with real competition.</p>
          </div>

          <div className="grid sm:grid-cols-2 lg:grid-cols-4 gap-5">
            {features.map(({ icon: Icon, title, description, color, bg, ring }) => (
              <div key={title} className="rounded-2xl border border-white/5 bg-card p-6 space-y-4 hover:border-white/10 transition-colors">
                <div className={`inline-flex h-10 w-10 items-center justify-center rounded-xl ${bg} ring-1 ${ring}`}>
                  <Icon className={`h-5 w-5 ${color}`} />
                </div>
                <h3 className="font-semibold">{title}</h3>
                <p className="text-sm text-muted-foreground leading-relaxed">{description}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      <section className="px-6 py-20">
        <div className="mx-auto max-w-2xl text-center space-y-6">
          <h2 className="text-3xl font-bold">Ready to compete?</h2>
          <p className="text-muted-foreground">
            Each session gives you a fresh set of questions — no memorizing answers.
          </p>
          <Link href="/sign-up">
            <Button size="lg" className="bg-blue-600 hover:bg-blue-500 gap-2 h-12 px-8 text-base">
              Create Free Account
              <ChevronRight className="h-5 w-5" />
            </Button>
          </Link>
        </div>
      </section>

      <footer className="border-t border-white/5 px-6 py-8 text-center text-sm text-muted-foreground">
        <div className="flex items-center justify-center gap-2">
          <Database className="h-4 w-4 text-blue-400" />
          <span>SQL<span className="text-blue-400">League</span> — Master SQL Through Competition</span>
        </div>
      </footer>
    </div>
  );
}
