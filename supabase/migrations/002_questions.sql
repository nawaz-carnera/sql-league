CREATE TABLE public.questions (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title           text NOT NULL,
  description     text NOT NULL,
  difficulty      text NOT NULL CHECK (difficulty IN ('Easy', 'Medium', 'Hard')),
  concept         text NOT NULL CHECK (concept IN ('Filtering', 'Aggregations', 'JOINs', 'Subqueries', 'Window Functions', 'CTEs', 'Grouping')),
  schema_sql      text NOT NULL,
  expected_output jsonb NOT NULL,
  solution_sql    text NOT NULL,
  points          int NOT NULL DEFAULT 10,
  time_limit_sec  int NOT NULL DEFAULT 120,
  ordered_output  boolean NOT NULL DEFAULT false,
  created_at      timestamptz DEFAULT now()
);
