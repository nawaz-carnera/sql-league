CREATE TABLE public.leaderboard_entries (
  user_id         uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username        text NOT NULL,
  total_points    int NOT NULL DEFAULT 0,
  sessions_played int NOT NULL DEFAULT 0,
  correct_answers int NOT NULL DEFAULT 0,
  updated_at      timestamptz DEFAULT now()
);

ALTER PUBLICATION supabase_realtime ADD TABLE public.leaderboard_entries;
