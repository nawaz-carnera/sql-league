-- Public view: excludes solution_sql from client access
CREATE VIEW public.questions_public AS
  SELECT
    id, title, description, difficulty, concept,
    schema_sql, expected_output, points, time_limit_sec, ordered_output, created_at
  FROM public.questions;
