'use client';

import { useEffect, useMemo, useRef, useState } from 'react';
import { createClient } from '@/lib/supabase/client';
import type { LeaderboardEntry } from '@/types';

const POLL_INTERVAL_MS = 5000;

// Fetches the top 50 leaderboard entries ordered by total_points descending.
async function fetchLeaderboard(supabase: ReturnType<typeof createClient>) {
  const { data } = await supabase
    .from('leaderboard_entries')
    .select('*')
    .order('total_points', { ascending: false })
    .limit(50);
  return (data as LeaderboardEntry[]) ?? [];
}

// Polls leaderboard_entries every 5 seconds and returns the ranked list.
export function useLeaderboard() {
  const supabase = useMemo(() => createClient(), []);
  const [entries, setEntries] = useState<LeaderboardEntry[]>([]);
  const [loading, setLoading] = useState(true);
  const intervalRef = useRef<ReturnType<typeof setInterval> | null>(null);

  useEffect(() => {
    fetchLeaderboard(supabase).then((data) => {
      setEntries(data);
      setLoading(false);
    });

    intervalRef.current = setInterval(async () => {
      const data = await fetchLeaderboard(supabase);
      setEntries(data);
    }, POLL_INTERVAL_MS);

    return () => {
      if (intervalRef.current) clearInterval(intervalRef.current);
    };
  }, [supabase]);

  return { entries, loading };
}
