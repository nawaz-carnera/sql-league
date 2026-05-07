'use client';

import {
  Dialog, DialogContent, DialogHeader, DialogTitle, DialogFooter,
} from '@/components/ui/dialog';
import { Button } from '@/components/ui/button';
import { Badge } from '@/components/ui/badge';
import { Loader2, Zap, Clock, Target, AlertTriangle, ChevronRight } from 'lucide-react';

interface Props {
  open: boolean;
  onClose: () => void;
  onStart: () => void;
  starting: boolean;
}

const POINTS = [
  { label: 'Easy', pts: 10, bonus: '+5 speed bonus', color: 'text-emerald-400', bg: 'bg-emerald-500/10', border: 'border-emerald-500/20' },
  { label: 'Medium', pts: 20, bonus: '+10 speed bonus', color: 'text-amber-400', bg: 'bg-amber-500/10', border: 'border-amber-500/20' },
  { label: 'Hard', pts: 30, bonus: '+15 speed bonus', color: 'text-rose-400', bg: 'bg-rose-500/10', border: 'border-rose-500/20' },
];

const RULES = [
  { icon: Target, text: '10 questions — 4 Easy, 4 Medium, 2 Hard' },
  { icon: Clock, text: '5-minute total timer — it starts when you click "Start"' },
  { icon: Zap, text: 'Answer faster for bonus points (up to 50% of base)' },
  { icon: AlertTriangle, text: 'Max 3 attempts per question — penalties apply after attempt 1' },
];

// Modal that shows challenge rules, attempt penalties, and points distribution before the user starts.
export function ChallengeRulesModal({ open, onClose, onStart, starting }: Props) {
  return (
    <Dialog open={open} onOpenChange={(o) => { if (!o && !starting) onClose(); }}>
      <DialogContent className="max-w-md border-white/10 bg-[#0f1117]">
        <DialogHeader>
          <DialogTitle className="text-xl flex items-center gap-2">
            <Zap className="h-5 w-5 text-blue-400" />
            Today&apos;s SQL Challenge
          </DialogTitle>
        </DialogHeader>

        <div className="space-y-5 py-2">
          {/* Rules */}
          <ul className="space-y-2.5">
            {RULES.map(({ icon: Icon, text }) => (
              <li key={text} className="flex items-start gap-3 text-sm text-muted-foreground">
                <Icon className="h-4 w-4 mt-0.5 shrink-0 text-blue-400/70" />
                <span>{text}</span>
              </li>
            ))}
            <li className="flex items-start gap-3 text-sm text-muted-foreground">
              <AlertTriangle className="h-4 w-4 mt-0.5 shrink-0 text-amber-400/70" />
              <span>You get <strong className="text-foreground">one attempt per day</strong> — once started, it counts</span>
            </li>
          </ul>

          {/* Attempt penalty table */}
          <div className="rounded-xl border border-white/5 bg-white/[0.03] p-4 space-y-2">
            <p className="text-xs font-medium text-muted-foreground uppercase tracking-wide">Attempt Penalties</p>
            <div className="flex gap-2 text-sm">
              <Badge variant="outline" className="border-white/10 text-emerald-400">1st try — 100%</Badge>
              <Badge variant="outline" className="border-white/10 text-amber-400">2nd try — 60%</Badge>
              <Badge variant="outline" className="border-white/10 text-rose-400">3rd try — 30%</Badge>
            </div>
          </div>

          {/* Points distribution */}
          <div>
            <p className="text-xs font-medium text-muted-foreground uppercase tracking-wide mb-3">Points Distribution</p>
            <div className="grid grid-cols-3 gap-2">
              {POINTS.map(({ label, pts, bonus, color, bg, border }) => (
                <div key={label} className={`rounded-xl border ${border} ${bg} p-3 text-center space-y-0.5`}>
                  <div className={`font-semibold text-sm ${color}`}>{label}</div>
                  <div className="text-lg font-bold">{pts} pts</div>
                  <div className="text-xs text-muted-foreground">{bonus}</div>
                </div>
              ))}
            </div>
          </div>
        </div>

        <DialogFooter className="gap-2 sm:gap-0">
          <Button
            variant="ghost"
            onClick={onClose}
            disabled={starting}
            className="text-muted-foreground hover:text-foreground"
          >
            Cancel
          </Button>
          <Button
            onClick={onStart}
            disabled={starting}
            className="gap-2 bg-blue-600 hover:bg-blue-500"
          >
            {starting ? (
              <><Loader2 className="h-4 w-4 animate-spin" /> Starting...</>
            ) : (
              <>Start Challenge <ChevronRight className="h-4 w-4" /></>
            )}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
