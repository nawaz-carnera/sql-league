'use client';

import { useState, useEffect, useRef, useCallback } from 'react';
import { useRouter } from 'next/navigation';
import { secondsUntilNextUTCMidnight } from '@/lib/utils/formatters';
import type { ChallengePhase, ChallengeStatus } from '@/types';

// Returns today's date as a YYYY-MM-DD string in UTC.
function todayUTC(): string {
  return new Date().toISOString().slice(0, 10);
}

const INITIAL: ChallengeStatus = {
  phase: 'loading',
  questionIds: [],
  secondsUntilNext: 0,
  completedAt: null,
  activeSessionId: null,
  error: null,
};

// Manages the full daily-challenge lifecycle: status fetching, question generation, and session start.
export function useChallenge() {
  const router = useRouter();
  const [status, setStatus] = useState<ChallengeStatus>(INITIAL);
  // separate state for the two async operations so the button label is clear
  const [preparing, setPreparing] = useState(false); // generating questions
  const [starting, setStarting] = useState(false);   // starting session
  const countdownRef = useRef<ReturnType<typeof setInterval> | null>(null);

  // Clears the active countdown interval.
  const stopCountdown = useCallback(() => {
    if (countdownRef.current) {
      clearInterval(countdownRef.current);
      countdownRef.current = null;
    }
  }, []);

  // Starts a 1-second tick that decrements secondsUntilNext and reloads when it hits zero.
  const startCountdown = useCallback(() => {
    stopCountdown();
    countdownRef.current = setInterval(() => {
      setStatus((prev) => {
        const next = prev.secondsUntilNext - 1;
        if (next <= 0) {
          stopCountdown();
          window.location.reload();
          return prev;
        }
        return { ...prev, secondsUntilNext: next };
      });
    }, 1000);
  }, [stopCountdown]);

  // On mount: check status only — do NOT auto-generate
  useEffect(() => {
    (async () => {
      try {
        const res = await fetch('/api/challenge/today');
        if (!res.ok) throw new Error('Failed to fetch challenge');
        const data = await res.json();

        let phase: ChallengePhase = 'ready';
        if (data.exists && data.userParticipated) {
          phase = data.sessionStatus === 'active' ? 'in-progress' : 'done';
        }

        const next: ChallengeStatus = {
          phase,
          questionIds: data.exists && !data.userParticipated ? data.questionIds : [],
          secondsUntilNext: secondsUntilNextUTCMidnight(),
          completedAt: data.completedAt ?? null,
          activeSessionId: data.activeSessionId ?? null,
          error: null,
        };
        setStatus(next);
        if (phase === 'done') startCountdown();
      } catch (err) {
        console.error('[useChallenge] load error:', err);
        setStatus({ ...INITIAL, phase: 'error', error: 'Could not load challenge status' });
      }
    })();
    return stopCountdown;
  }, [startCountdown, stopCountdown]);

  /**
   * Step 1 – called when user clicks "SQL Challenge".
   * Generates questions if today's challenge doesn't exist yet.
   * Returns true when questions are ready (caller should then open the rules modal).
   */
  const prepareChallenge = useCallback(async (): Promise<boolean> => {
    if (status.questionIds.length > 0) return true; // already have questions

    setPreparing(true);
    setStatus((prev) => ({ ...prev, error: null }));
    try {
      const res = await fetch('/api/challenge/generate', { method: 'POST' });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error ?? 'Generation failed');
      setStatus((prev) => ({ ...prev, questionIds: data.questionIds as string[] }));
      return true;
    } catch (err) {
      const msg = err instanceof Error ? err.message : String(err);
      setStatus((prev) => ({ ...prev, error: msg }));
      return false;
    } finally {
      setPreparing(false);
    }
  }, [status.questionIds]);

  /**
   * Step 2 – called when user clicks "Start Challenge" inside the rules modal.
   * Starts the session with already-prepared question IDs.
   */
  const startChallenge = useCallback(async () => {
    if (starting || status.questionIds.length === 0) return;
    setStarting(true);
    try {
      const res = await fetch('/api/session/start', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ questionIds: status.questionIds, challengeDate: todayUTC() }),
      });
      const body = await res.json();
      if (!res.ok || !body.sessionId) throw new Error(body.error ?? 'Failed to start session');
      router.push(`/session/${body.sessionId}`);
    } catch (err) {
      const msg = err instanceof Error ? err.message : String(err);
      setStatus((prev) => ({ ...prev, error: msg }));
      setStarting(false);
    }
  }, [starting, status.questionIds, router]);

  return { status, preparing, starting, prepareChallenge, startChallenge };
}
