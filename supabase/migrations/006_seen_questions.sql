CREATE TABLE public.seen_questions (
  user_id     uuid REFERENCES auth.users(id) ON DELETE CASCADE,
  question_id uuid REFERENCES public.questions(id) ON DELETE CASCADE,
  seen_at     timestamptz DEFAULT now(),
  PRIMARY KEY (user_id, question_id)
);
