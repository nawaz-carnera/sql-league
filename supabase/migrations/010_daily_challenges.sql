-- One shared challenge per calendar day (UTC); all users answer the same questions
CREATE TABLE public.daily_challenges (
  id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  challenge_date date NOT NULL UNIQUE,
  question_ids   uuid[] NOT NULL,
  generated_at   timestamptz DEFAULT now()
);

ALTER TABLE public.daily_challenges ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public read" ON public.daily_challenges FOR SELECT USING (true);
CREATE POLICY "Service insert" ON public.daily_challenges FOR INSERT WITH CHECK (true);

-- Link each session to the daily challenge it belongs to
ALTER TABLE public.sessions ADD COLUMN challenge_date date;

-- Fast per-user per-day participation lookup
CREATE INDEX idx_sessions_user_challenge_date ON public.sessions (user_id, challenge_date);
