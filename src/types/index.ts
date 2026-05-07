export interface Profile {
  id: string;
  username: string;
  avatar_url: string | null;
  created_at: string;
}

export interface Question {
  id: string;
  title: string;
  description: string;
  difficulty: 'Easy' | 'Medium' | 'Hard';
  concept: 'Filtering' | 'Aggregations' | 'JOINs' | 'Subqueries' | 'Window Functions' | 'CTEs' | 'Grouping';
  schema_sql: string;
  expected_output: Record<string, unknown>[];
  points: number;
  time_limit_sec: number;
  ordered_output: boolean;
  created_at: string;
}

export interface Session {
  id: string;
  user_id: string;
  question_ids: string[];
  current_index: number;
  status: 'active' | 'completed';
  started_at: string;
  completed_at: string | null;
  challenge_date: string | null;
}

export interface DailyChallenge {
  id: string;
  challenge_date: string;
  question_ids: string[];
  generated_at: string;
}

export type ChallengePhase =
  | 'loading'
  | 'generating'
  | 'ready'
  | 'in-progress'
  | 'done'
  | 'error';

export interface ChallengeStatus {
  phase: ChallengePhase;
  questionIds: string[];
  secondsUntilNext: number;
  completedAt: string | null;
  activeSessionId: string | null;
  error: string | null;
}

export interface Submission {
  id: string;
  session_id: string;
  user_id: string;
  question_id: string;
  user_sql: string;
  is_correct: boolean;
  points_earned: number;
  time_taken_sec: number;
  attempt_number: number;
  submitted_at: string;
}

export interface LeaderboardEntry {
  user_id: string;
  username: string;
  total_points: number;
  sessions_played: number;
  correct_answers: number;
  updated_at: string;
}

export interface QuestionWithSolved extends Question {
  solved: boolean;
}

export interface ExecutionResult {
  rows: Record<string, unknown>[];
  error: string | null;
}

export interface ValidationResult {
  isCorrect: boolean;
  userOutput: Record<string, unknown>[];
  expectedOutput: Record<string, unknown>[];
  error: string | null;
}
