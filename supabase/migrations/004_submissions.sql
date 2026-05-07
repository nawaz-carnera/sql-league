CREATE TABLE public.submissions (
  id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id     uuid REFERENCES public.sessions(id) ON DELETE CASCADE,
  user_id        uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  question_id    uuid NOT NULL REFERENCES public.questions(id),
  user_sql       text NOT NULL,
  is_correct     boolean NOT NULL,
  points_earned  int NOT NULL DEFAULT 0,
  time_taken_sec int NOT NULL,
  attempt_number int NOT NULL DEFAULT 1,
  submitted_at   timestamptz DEFAULT now()
);
