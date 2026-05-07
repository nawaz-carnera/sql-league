# SQL League — Phase 2 Plan: Daily Challenge + Gemini AI

## Context
Phase 1 built the core quiz engine (10 random questions, 5-min timer, live leaderboard). Phase 2 converts unlimited "New Session" into a structured **daily challenge**: one shared question set per calendar day (UTC), one attempt per user, AI-generated questions via Gemini, a rules gate before starting, and a 24-hr countdown after completion.

---

## Feature Summary

| Feature | Description |
|---|---|
| Daily challenge | All users answer the same 10 questions each UTC calendar day |
| One attempt per day | After completing, button is disabled with countdown to next UTC midnight |
| "SQL Challenge" rename | "New Session" → "SQL Challenge" |
| Rules modal | Clicking "SQL Challenge" shows rules + points info first, then "Start Challenge" |
| Gemini question generation | First user of the day triggers Gemini to generate today's questions |
| AI feedback (optional) | Gemini explains wrong answers on the results page |

---

## Step-by-Step Implementation

### Step 1 — Database Migration (`supabase/migrations/010_daily_challenges.sql`)

```sql
-- One record per calendar day, shared question set for all users
CREATE TABLE public.daily_challenges (
  id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  challenge_date date NOT NULL UNIQUE,
  question_ids   uuid[] NOT NULL,
  generated_at   timestamptz DEFAULT now()
);
ALTER TABLE public.daily_challenges ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public read" ON public.daily_challenges FOR SELECT USING (true);
CREATE POLICY "Service insert" ON public.daily_challenges FOR INSERT WITH CHECK (true);

-- Link each session to a daily challenge date
ALTER TABLE public.sessions ADD COLUMN challenge_date date;

-- Fast per-user per-day lookup
CREATE INDEX idx_sessions_user_challenge_date ON public.sessions (user_id, challenge_date);
```

Apply via Supabase SQL editor.

---

### Step 2 — Types (`src/types/index.ts`)

Add:
```ts
export interface DailyChallenge {
  id: string;
  challenge_date: string;     // 'YYYY-MM-DD'
  question_ids: string[];
  generated_at: string;
}

export type ChallengePhase =
  | 'loading'
  | 'generating'   // Gemini call in progress
  | 'ready'        // challenge exists, user hasn't played
  | 'in-progress'  // user has an active session today
  | 'done'         // user completed today's challenge
  | 'error';

export interface ChallengeStatus {
  phase: ChallengePhase;
  questionIds: string[];
  secondsUntilNext: number;   // seconds until next UTC midnight
  completedAt: string | null;
  error: string | null;
}
```

Extend `Session` with `challenge_date?: string | null`.

---

### Step 3 — `GET /api/challenge/today` (new file)

`src/app/api/challenge/today/route.ts`

- Requires auth (return 401 if unauthenticated)
- Get today's UTC date as `YYYY-MM-DD`
- Query `daily_challenges` for that date
- If found: check user's sessions for `challenge_date = today`
- Return:
```json
{
  "exists": true,
  "questionIds": [...],
  "userParticipated": false,
  "sessionStatus": "completed" | "active" | null,
  "completedAt": "<iso>" | null
}
```
- If no challenge yet: `{ "exists": false }`

---

### Step 4 — `POST /api/challenge/generate` (new file)

`src/app/api/challenge/generate/route.ts`

**Install first:** `npm install @google/generative-ai`

**Flow:**
1. Check if `daily_challenges` already exists for today (race-condition guard) — if yes, return it
2. Call Gemini with `responseMimeType: 'application/json'` for 10 questions (4 Easy + 4 Medium + 2 Hard)
3. Parse + validate all required fields; skip malformed questions
4. Bulk-insert valid questions into `questions` table
5. Insert `daily_challenges` record for today
6. On unique-constraint violation (concurrent requests), fetch and return existing record

**Gemini prompt:**
```
You are a SQL quiz question generator for a competitive SQL learning platform.
Generate exactly 10 SQL questions as a JSON array.
Distribution: 4 Easy, 4 Medium, 2 Hard.

Each object must have:
- title: string
- description: string (problem statement, 2-4 sentences)
- difficulty: "Easy" | "Medium" | "Hard"
- concept: "Filtering" | "Aggregations" | "JOINs" | "Subqueries" | "Window Functions" | "CTEs" | "Grouping"
- schema_sql: string (DROP IF EXISTS + CREATE TABLE + INSERT statements for SQLite)
- solution_sql: string (the correct SQL query)
- expected_output: array of row objects (exact result of solution_sql on schema_sql)
- points: 10 for Easy, 20 for Medium, 30 for Hard
- time_limit_sec: 120
- ordered_output: false (unless ORDER BY is required)

Rules:
- SQLite-compatible syntax only (no FULL OUTER JOIN, use COALESCE)
- schema_sql must be fully self-contained
- expected_output must exactly match solution_sql result
- Keep schemas small: 1-3 tables, 5-15 rows
- Vary domains and concepts across questions
```

---

### Step 5 — Modify `POST /api/session/start`

`src/app/api/session/start/route.ts`

- Accept request body: `{ questionIds: string[], challengeDate: string }`
- **Guard:** reject with 409 if user already has a session for `challengeDate`
- Insert session with `challenge_date` set; remove `buildQuestionSet()` call and `seen_questions` upsert
- Return `{ sessionId }`

---

### Step 6 — `formatCountdown` helper (`src/lib/utils/formatters.ts`)

```ts
export function formatCountdown(totalSeconds: number): string {
  const h = Math.floor(totalSeconds / 3600);
  const m = Math.floor((totalSeconds % 3600) / 60);
  const s = totalSeconds % 60;
  return `${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`;
}

export function secondsUntilNextUTCMidnight(): number {
  const now = new Date();
  const midnight = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate() + 1));
  return Math.floor((midnight.getTime() - now.getTime()) / 1000);
}
```

---

### Step 7 — `useChallenge` hook (`src/hooks/useChallenge.ts`)

- On mount: calls `GET /api/challenge/today`
- If `exists: false`: calls `POST /api/challenge/generate` (phase = `'generating'` during this)
- Derives `ChallengePhase` from API response
- If phase is `'done'`: runs a 1-second interval decrementing `secondsUntilNext`
- Exposes `startChallenge()`: calls `POST /api/session/start` → `router.push(/session/${id})`

---

### Step 8 — `ChallengeRulesModal` (`src/components/shared/ChallengeRulesModal.tsx`)

Uses existing shadcn `Dialog`. Opens when user clicks "SQL Challenge" and phase is `'ready'`.

**Content:**
- Title: "Today's SQL Challenge"
- Rules:
  - 10 questions · 5-minute total timer
  - 4 Easy · 4 Medium · 2 Hard
  - Max 3 attempts per question (penalties: 2nd = 60% pts, 3rd = 30% pts)
  - Speed bonus: answer faster = more points
  - Cannot pause — timer runs until finished or 5 min expire
  - One attempt per calendar day
- Points table (Easy 10 pts, Medium 20 pts, Hard 30 pts + speed bonus)
- Footer: "Cancel" button + "Start Challenge →" button (calls `startChallenge()`)

---

### Step 9 — Modify Dashboard (`src/app/(app)/dashboard/page.tsx`)

Replace `startSession()` and `starting` state with `useChallenge()` hook.

Button behavior by phase:

| Phase | Button label | State |
|---|---|---|
| `loading` | "Loading..." | disabled |
| `generating` | "Preparing today's challenge..." | disabled + spinner |
| `ready` | "SQL Challenge →" | enabled → opens rules modal |
| `in-progress` | "Resume Challenge →" | enabled → router.push to active session |
| `done` | "Next challenge in HH:MM:SS" | disabled, live countdown |
| `error` | "SQL Challenge →" | enabled, shows error toast |

---

### Step 10 — AI Feedback (Optional, additive)

`src/app/api/session/[sessionId]/feedback/route.ts`

- `POST` with `{ questionId, userSql, expectedOutput }`
- Gemini prompt: explain in 2-3 sentences what's wrong with the user's SQL + give a hint (no full solution)
- Returns `{ feedback: string }`

Surface on `src/app/(app)/results/[sessionId]/page.tsx` as a "Get AI hint" button per wrong-answer question.

---

## Environment Variables

Add to `.env.local`:
```
GEMINI_API_KEY=your_key_here
```

---

## Files Changed

| File | Action |
|---|---|
| `supabase/migrations/010_daily_challenges.sql` | CREATE |
| `src/types/index.ts` | MODIFY — add DailyChallenge, ChallengeStatus, ChallengePhase |
| `src/app/api/challenge/today/route.ts` | CREATE |
| `src/app/api/challenge/generate/route.ts` | CREATE |
| `src/app/api/session/start/route.ts` | MODIFY |
| `src/lib/utils/formatters.ts` | MODIFY — add formatCountdown, secondsUntilNextUTCMidnight |
| `src/hooks/useChallenge.ts` | CREATE |
| `src/components/shared/ChallengeRulesModal.tsx` | CREATE |
| `src/app/(app)/dashboard/page.tsx` | MODIFY |
| `src/app/api/session/[sessionId]/feedback/route.ts` | CREATE (optional) |

---

## Verification Checklist

1. Apply migration 010 via Supabase SQL editor
2. Add `GEMINI_API_KEY` to `.env.local`
3. Run `npm install @google/generative-ai`
4. `npm run dev`
5. Open `/dashboard` — button shows "SQL Challenge →"
6. Click → loading state → rules modal appears
7. Click "Start Challenge" → session page with today's Gemini-generated questions
8. Complete session → dashboard shows disabled button with live countdown
9. Open second browser (different account) → same questions appear
10. Direct `POST /api/session/start` for same user same day → 409 response

---

# SQL League — Phase 3 Plan: Questions Practice Mode (LeetCode-style)

## Context
Phase 2 delivered a daily challenge (one shared 10-question set per UTC day, one attempt per user). Phase 3 adds a permanent question bank of 100 SQL problems that users can browse and solve at any time — like LeetCode. The list shows difficulty and solved status per question. Each question opens a full practice editor with hints.

---

## Feature Summary

| Feature | Description |
|---|---|
| Questions list page | `/questions` — 100 SQL problems with difficulty + solved labels |
| Question practice page | `/questions/[questionId]` — LeetCode-style editor + hints |
| Solved tracking | New `practice_solves` table; persists across sessions |
| AI hints | Gemini-powered hint per question (no full solution given) |
| Navbar link | "Questions" added between Dashboard and Leaderboard |
| 84 new questions | Seed migration to reach 100 total (16 exist) |

---

## Step-by-Step Implementation

### Step 1 — Database Migration (`supabase/migrations/011_practice_mode.sql`)

```sql
CREATE TABLE public.practice_solves (
  user_id     uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  question_id uuid NOT NULL REFERENCES public.questions(id) ON DELETE CASCADE,
  solved_at   timestamptz DEFAULT now(),
  PRIMARY KEY (user_id, question_id)
);
ALTER TABLE public.practice_solves ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users manage own solves" ON public.practice_solves
  FOR ALL USING (auth.uid() = user_id);
```

---

### Step 2 — Seed Migration (`supabase/migrations/012_seed_100_questions.sql`)

Add 84 new questions (30 Easy, 40 Medium, 30 Hard total). Covers all 7 concepts: Filtering, Aggregations, JOINs, Subqueries, Window Functions, CTEs, Grouping (~14 each).

---

### Step 3 — Types (`src/types/index.ts`)

```ts
export interface QuestionWithSolved extends Question {
  solved: boolean;
}
```

---

### Step 4 — API Routes

| Route | Method | Purpose |
|---|---|---|
| `src/app/api/questions/route.ts` | GET | All questions + solved status |
| `src/app/api/questions/[questionId]/route.ts` | GET | Single question + solved status |
| `src/app/api/questions/[questionId]/hint/route.ts` | POST | Gemini AI hint |
| `src/app/api/questions/[questionId]/solve/route.ts` | POST | Upsert practice_solves |

---

### Step 5 — Questions List Page (`src/app/(app)/questions/page.tsx`)

Client component. Table layout with: #, Title, Concept badge, Difficulty badge, Solved checkmark. Client-side filters for difficulty + concept. Shows "100 questions · X solved".

---

### Step 6 — Question Practice Page (`src/app/(app)/questions/[questionId]/page.tsx`)

2-column layout mirroring session page:
- Left: breadcrumb, title, badges, description, schema viewer, result panel
- Right: Monaco SQL editor + Reset / Get Hint / Run Query buttons
- Hint panel: lazy-loaded Gemini hint, collapsible
- On correct: green banner + calls solve API + optimistic solved badge

---

### Step 7 — Navbar (`src/components/shared/Navbar.tsx`)

Add `{ href: '/questions', label: 'Questions', icon: BookOpen }` between Dashboard and Leaderboard.

---

## Files Changed

| File | Action |
|---|---|
| `supabase/migrations/011_practice_mode.sql` | CREATE |
| `supabase/migrations/012_seed_100_questions.sql` | CREATE |
| `src/types/index.ts` | MODIFY |
| `src/app/api/questions/route.ts` | CREATE |
| `src/app/api/questions/[questionId]/route.ts` | CREATE |
| `src/app/api/questions/[questionId]/hint/route.ts` | CREATE |
| `src/app/api/questions/[questionId]/solve/route.ts` | CREATE |
| `src/app/(app)/questions/page.tsx` | CREATE |
| `src/app/(app)/questions/[questionId]/page.tsx` | CREATE |
| `src/components/shared/Navbar.tsx` | MODIFY |

---

## Verification Checklist

1. Apply migrations 011 + 012 via Supabase SQL editor
2. `npm run dev`
3. Navbar shows "Questions" link
4. `/questions` loads all 100 questions with difficulty + concept badges
5. Solved questions show green ✓ badge; filters by difficulty/concept work
6. Click question → 2-column practice editor loads
7. Write correct SQL → Run Query → green success + "Solved ✓" appears
8. Navigate back → solved status persists in list
9. "Get Hint" → Gemini hint text appears (no full solution)
10. Refresh → solved status persists (DB-backed)
