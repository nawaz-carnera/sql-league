'use client';

import { useState } from 'react';
import { Button } from '@/components/ui/button';
import { Sparkles, Loader2, ChevronDown, ChevronUp } from 'lucide-react';

interface Props {
  sessionId: string;
  questionTitle: string;
  questionDescription: string;
  schemaSql: string;
  userSql: string;
}

// Button that fetches an AI hint for the current question and toggles a collapsible hint panel.
export function AiHintButton({ sessionId, questionTitle, questionDescription, schemaSql, userSql }: Props) {
  const [feedback, setFeedback] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);
  const [expanded, setExpanded] = useState(false);
  const [error, setError] = useState<string | null>(null);

  // Calls the session feedback API to load a hint; toggles visibility if already loaded.
  async function fetchHint() {
    if (feedback) {
      setExpanded((e) => !e);
      return;
    }
    setLoading(true);
    setError(null);
    try {
      const res = await fetch(`/api/session/${sessionId}/feedback`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ questionTitle, questionDescription, schemaSql, userSql }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error ?? 'Failed to get hint');
      setFeedback(data.feedback);
      setExpanded(true);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not load hint');
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="mt-2">
      <Button
        variant="ghost"
        size="sm"
        onClick={fetchHint}
        disabled={loading}
        className="h-7 gap-1.5 text-xs text-violet-400 hover:text-violet-300 hover:bg-violet-500/10 px-2"
      >
        {loading ? (
          <Loader2 className="h-3 w-3 animate-spin" />
        ) : (
          <Sparkles className="h-3 w-3" />
        )}
        AI Hint
        {feedback && (expanded ? <ChevronUp className="h-3 w-3" /> : <ChevronDown className="h-3 w-3" />)}
      </Button>
      {error && <p className="text-xs text-rose-400 mt-1">{error}</p>}
      {feedback && expanded && (
        <div className="mt-2 rounded-lg bg-violet-500/10 border border-violet-500/20 px-3 py-2.5 text-xs text-violet-200 leading-relaxed">
          {feedback}
        </div>
      )}
    </div>
  );
}
