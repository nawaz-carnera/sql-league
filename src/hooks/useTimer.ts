'use client';

import { useEffect, useRef, useState } from 'react';

// Counts down from initialSeconds, calls onExpire when the timer hits zero.
export function useTimer(initialSeconds: number, onExpire: () => void) {
  const [timeLeft, setTimeLeft] = useState(initialSeconds);
  const callbackRef = useRef(onExpire);
  callbackRef.current = onExpire;

  useEffect(() => {
    setTimeLeft(initialSeconds);
  }, [initialSeconds]);

  useEffect(() => {
    if (timeLeft <= 0) {
      callbackRef.current();
      return;
    }
    const id = setTimeout(() => setTimeLeft((t) => t - 1), 1000);
    return () => clearTimeout(id);
  }, [timeLeft]);

  const elapsed = initialSeconds - timeLeft;
  return { timeLeft, elapsed };
}
