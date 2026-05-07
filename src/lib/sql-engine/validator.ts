import type { ValidationResult } from '@/types';

// Normalizes rows for order-insensitive comparison: lowercase keys, trim values, sort rows.
function normalizeRows(rows: Record<string, unknown>[]): string {
  const normalized = rows.map((row) =>
    Object.fromEntries(
      Object.entries(row).map(([k, v]) => [
        k.toLowerCase(),
        v === null || v === undefined ? '' : String(v).trim(),
      ])
    )
  );
  return JSON.stringify(
    normalized.sort((a, b) => (JSON.stringify(a) > JSON.stringify(b) ? 1 : -1))
  );
}

// Normalizes rows preserving their original order (used when ordered_output = true).
function normalizeOrdered(rows: Record<string, unknown>[]): string {
  return JSON.stringify(
    rows.map((row) =>
      Object.fromEntries(
        Object.entries(row).map(([k, v]) => [
          k.toLowerCase(),
          v === null || v === undefined ? '' : String(v).trim(),
        ])
      )
    )
  );
}

// Compares user query rows against expected rows and returns whether the answer is correct.
export function validateResult(
  userRows: Record<string, unknown>[],
  expectedRows: Record<string, unknown>[],
  ordered: boolean
): ValidationResult {
  const compare = ordered ? normalizeOrdered : normalizeRows;
  const isCorrect = compare(userRows) === compare(expectedRows);
  return {
    isCorrect,
    userOutput: userRows,
    expectedOutput: expectedRows,
    error: null,
  };
}
