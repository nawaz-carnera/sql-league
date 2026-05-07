-- Track which questions a user has solved in practice (non-challenge) mode
CREATE TABLE public.practice_solves (
  user_id     uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  question_id uuid NOT NULL REFERENCES public.questions(id) ON DELETE CASCADE,
  solved_at   timestamptz DEFAULT now(),
  PRIMARY KEY (user_id, question_id)
);

ALTER TABLE public.practice_solves ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users manage own practice solves"
  ON public.practice_solves
  FOR ALL
  USING (auth.uid() = user_id);
