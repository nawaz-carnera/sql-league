'use client';

import { useCallback, useState } from 'react';
import { executeQuery } from '@/lib/sql-engine/executor';
import { validateResult } from '@/lib/sql-engine/validator';
import type { Question, ValidationResult } from '@/types';

// Provides run/reset helpers for executing user SQL in-browser and validating the result.
export function useSqlExecutor() {
  const [running, setRunning] = useState(false);
  const [result, setResult] = useState<ValidationResult | null>(null);
  const [sqlError, setSqlError] = useState<string | null>(null);

  // Executes the given SQL against the question's schema and stores the validation result.
  const run = useCallback(async (sql: string, question: Question) => {
    setRunning(true);
    setSqlError(null);
    setResult(null);

    const { rows, error } = await executeQuery(question.schema_sql, sql);

    if (error) {
      setSqlError(error);
      setRunning(false);
      return null;
    }

    const validation = validateResult(rows, question.expected_output, question.ordered_output);
    setResult(validation);
    setRunning(false);
    return validation;
  }, []);

  // Clears the previous result and any SQL error from state.
  const reset = useCallback(() => {
    setResult(null);
    setSqlError(null);
  }, []);

  return { run, running, result, sqlError, reset };
}
