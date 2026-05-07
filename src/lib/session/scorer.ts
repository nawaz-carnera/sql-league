// Returns points earned for a submission: 0 if wrong, base + time bonus reduced by attempt penalties.
export function calculatePoints(
  basePoints: number,
  timeLimitSec: number,
  timeTakenSec: number,
  attemptNumber: number,
  isCorrect: boolean
): number {
  if (!isCorrect) return 0;
  const timeBonus = Math.floor(
    ((timeLimitSec - timeTakenSec) / timeLimitSec) * basePoints * 0.5
  );
  const base = basePoints + timeBonus;
  if (attemptNumber === 1) return base;
  if (attemptNumber === 2) return Math.floor(basePoints * 0.6);
  return Math.floor(basePoints * 0.3);
}
