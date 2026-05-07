# SQL League — Developer Flow Guide

This document walks a new developer through every layer of the application: how it's structured, how data moves, and how the main user journeys work end-to-end.

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Tech Stack at a Glance](#2-tech-stack-at-a-glance)
3. [Directory Map](#3-directory-map)
4. [Environment Setup](#4-environment-setup)
5. [Database Schema](#5-database-schema)
6. [Authentication Flow](#6-authentication-flow)
7. [Route Structure](#7-route-structure)
8. [API Routes](#8-api-routes)
9. [Daily Challenge Flow](#9-daily-challenge-flow)
10. [Session (Quiz) Flow](#10-session-quiz-flow)
11. [SQL Execution & Validation](#11-sql-execution--validation)
12. [Scoring Logic](#12-scoring-logic)
13. [Practice Mode Flow](#13-practice-mode-flow)
14. [Leaderboard Flow](#14-leaderboard-flow)
15. [Custom Hooks](#15-custom-hooks)
16. [Key Library Utilities](#16-key-library-utilities)
17. [Component Tree](#17-component-tree)
18. [Adding a New Feature](#18-adding-a-new-feature)

---

## 1. Project Overview

SQL League is a competitive SQL learning platform where users:

- Compete in a **daily challenge** — 10 AI-generated SQL questions with a 5-minute timer
- Earn points based on correctness, speed, and attempt number
- Climb a **real-time leaderboard**
- Practice on **100+ questions** at their own pace with AI hints

---

## 2. Tech Stack at a Glance

| Layer | Technology |
|---|---|
| Framework | Next.js 14 (App Router) |
| Language | TypeScript |
| Styling | Tailwind CSS + shadcn/ui (Radix primitives) |
| Database | Supabase (PostgreSQL) |
| Auth | Supabase Auth + Google OAuth |
| SQL Engine | sql.js (SQLite WebAssembly — runs in browser) |
| AI | Groq API (llama-3.3-70b) |
| ORM | Supabase JS client (no ORM) |

---

## 3. Directory Map

```
sql-league/
├── public/
│   └── sql-wasm.wasm              # sql.js WASM binary (served statically)
│
├── src/
│   ├── app/
│   │   ├── layout.tsx             # Root layout — fonts, global styles
│   │   ├── page.tsx               # Landing page (public)
│   │   │
│   │   ├── (auth)/                # Route group — auth pages
│   │   │   ├── layout.tsx         # Centered card wrapper
│   │   │   ├── sign-in/page.tsx   # Google OAuth button
│   │   │   └── sign-up/page.tsx   # Redirects to sign-in
│   │   │
│   │   ├── (app)/                 # Route group — protected pages
│   │   │   ├── layout.tsx         # Navbar wrapper
│   │   │   ├── dashboard/page.tsx
│   │   │   ├── session/[sessionId]/page.tsx
│   │   │   ├── results/[sessionId]/page.tsx
│   │   │   ├── leaderboard/page.tsx
│   │   │   ├── questions/page.tsx
│   │   │   └── questions/[questionId]/page.tsx
│   │   │
│   │   ├── auth/callback/route.ts # Supabase OAuth callback handler
│   │   │
│   │   └── api/
│   │       ├── challenge/
│   │       │   ├── today/route.ts       # GET  — check today's challenge
│   │       │   └── generate/route.ts    # POST — AI-generate questions
│   │       ├── session/
│   │       │   ├── start/route.ts       # POST — begin session
│   │       │   ├── complete/route.ts    # POST — end session
│   │       │   └── [sessionId]/feedback/route.ts  # POST — AI feedback
│   │       ├── questions/
│   │       │   ├── route.ts             # GET  — all questions (no solutions)
│   │       │   ├── [questionId]/route.ts           # GET  — single question
│   │       │   ├── [questionId]/solve/route.ts     # POST — mark practice solved
│   │       │   └── [questionId]/hint/route.ts      # POST — AI hint
│   │       └── submission/
│   │           └── score/route.ts       # POST — score and store a submission
│   │
│   ├── components/
│   │   ├── ui/                    # shadcn primitives (Button, Card, Badge…)
│   │   └── shared/
│   │       ├── Navbar.tsx
│   │       ├── ChallengeRulesModal.tsx
│   │       └── AiHintButton.tsx
│   │
│   ├── hooks/
│   │   ├── useAuth.ts
│   │   ├── useChallenge.ts
│   │   ├── useLeaderboard.ts
│   │   ├── useSqlExecutor.ts
│   │   └── useTimer.ts
│   │
│   ├── lib/
│   │   ├── supabase/
│   │   │   ├── client.ts          # Browser Supabase client
│   │   │   └── server.ts          # Server + service-role clients
│   │   ├── sql-engine/
│   │   │   ├── executor.ts        # Runs SQL in-browser via sql.js
│   │   │   └── validator.ts       # Compares user output to expected
│   │   ├── session/
│   │   │   ├── scorer.ts          # Points calculation
│   │   │   └── randomizer.ts      # (Legacy) random question picker
│   │   ├── utils/
│   │   │   └── formatters.ts      # Time, points, colors, rank suffix
│   │   └── utils.ts               # cn() helper
│   │
│   ├── middleware.ts               # Edge middleware — route protection
│   └── types/
│       └── index.ts               # All TypeScript interfaces
│
└── supabase/
    └── migrations/                # SQL migration files (run in order)
        ├── 001_profiles.sql
        ├── 002_questions.sql
        ├── 003_sessions.sql
        ├── 004_submissions.sql
        ├── 005_leaderboard.sql
        ├── 006_seen_questions.sql
        ├── 007_views.sql
        ├── 008_rls.sql
        ├── 009_seed.sql
        ├── 010_daily_challenges.sql
        ├── 011_practice_mode.sql
        └── 012_seed_100_questions.sql
```

---

## 4. Environment Setup

Create `.env.local` in the project root:

```env
NEXT_PUBLIC_SUPABASE_URL=https://<your-project>.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=<anon-key>
SUPABASE_SERVICE_ROLE_KEY=<service-role-key>
GROQ_API_KEY=<groq-api-key>
```

Then run all Supabase migrations in order via the Supabase dashboard SQL editor or CLI:

```bash
supabase db push   # if using Supabase CLI
```

Start the dev server:

```bash
npm install
npm run dev
```

---

## 5. Database Schema

```
auth.users (Supabase managed)
    │
    ├── profiles           — auto-created by trigger on user signup
    ├── sessions           — one per daily challenge attempt
    │       └── submissions — one per question answered in a session
    ├── leaderboard_entries — one per user, upserted on each submission
    ├── seen_questions      — tracks which questions a user has seen
    ├── practice_solves     — tracks questions solved in practice mode
    └── (daily_challenges)  — one per calendar day (UTC), holds 10 question IDs
            └── questions   — question bank (100+ rows)
```

### Key design decisions

- `questions_public` (view) — identical to `questions` but **omits `solution_sql`**. All client-facing API routes query this view so the answer is never sent to the browser.
- `sessions.challenge_date` — ties a session to a specific UTC date, allowing the one-attempt-per-day guard.
- `leaderboard_entries` — denormalized for fast reads; updated incrementally on every scored submission.
- Row Level Security (RLS) is enabled on every table. Users can only read/write their own rows where applicable.

---

## 6. Authentication Flow

```
User visits any protected route
        │
        ▼
middleware.ts (Edge)
  supabase.auth.getUser()
        │
   ┌────┴─────┐
   │ No session│ ──► redirect to /sign-in
   └────┬─────┘
        │ Has session
        ▼
  Allow request through
```

### Sign-in sequence

```
/sign-in page
  └─ "Continue with Google" button
        │
        ▼
  supabase.auth.signInWithOAuth({ provider: 'google' })
        │
        ▼
  Google OAuth consent screen
        │
        ▼
  /auth/callback?code=...   (server route)
        │
        ▼
  supabase.auth.exchangeCodeForSession(code)
  → stores session in cookies
        │
        ▼
  redirect to /dashboard
        │
        ▼
  PostgreSQL trigger fires on new user
  → inserts row into profiles
```

### Protected vs public routes (middleware.ts)

| Route pattern | Auth required | Behavior if unauthenticated |
|---|---|---|
| `/dashboard`, `/session/*`, `/results/*`, `/questions*` | Yes | Redirect to `/sign-in` |
| `/sign-in`, `/sign-up` | No (auth users redirected away) | If logged in → `/dashboard` |
| `/auth/callback` | No | Pass through |
| `/`, `/leaderboard` | No | Accessible to all |

---

## 7. Route Structure

### Public

| Route | Page | Purpose |
|---|---|---|
| `/` | `app/page.tsx` | Marketing landing page |
| `/leaderboard` | `(app)/leaderboard/page.tsx` | Top 50 players (public) |

### Protected (require auth)

| Route | Page | Purpose |
|---|---|---|
| `/dashboard` | `(app)/dashboard/page.tsx` | Hub — stats, challenge button |
| `/session/[sessionId]` | `(app)/session/[sessionId]/page.tsx` | Live quiz — Monaco editor, timer |
| `/results/[sessionId]` | `(app)/results/[sessionId]/page.tsx` | Post-quiz breakdown |
| `/questions` | `(app)/questions/page.tsx` | Browse all 100 questions |
| `/questions/[questionId]` | `(app)/questions/[questionId]/page.tsx` | Practice editor |

### Auth

| Route | Handler | Purpose |
|---|---|---|
| `/sign-in` | `(auth)/sign-in/page.tsx` | Google OAuth entry |
| `/auth/callback` | `auth/callback/route.ts` | Code → session exchange |

---

## 8. API Routes

All API routes require a valid Supabase session cookie (verified server-side). Service-role key is used only where admin access is needed (inserting questions, checking RLS-restricted data).

### Challenge

```
GET  /api/challenge/today
  → Check if daily_challenges row exists for today (UTC)
  → Check if the current user already has a session for today
  → Return: { exists, questionIds, userParticipated, sessionStatus, activeSessionId }

POST /api/challenge/generate
  → Call Groq (llama-3.3-70b) to generate 10 SQL questions as JSON
  → Validate each question (required fields, valid difficulty/concept)
  → Bulk-insert valid questions into `questions` table
  → Upsert `daily_challenges` row for today
  → Return: { challengeDate, questionIds }
```

### Session

```
POST /api/session/start
  Body: { questionIds, challengeDate }
  → Guard: reject 409 if user already has session for this challengeDate
  → Insert into `sessions` (status: 'active')
  → Return: { sessionId }

POST /api/session/complete
  Body: { sessionId }
  → Set sessions.status = 'completed', completed_at = now()
  → Increment leaderboard_entries.sessions_played

POST /api/session/[sessionId]/feedback
  Body: { questionTitle, concept, userSql, expectedOutput }
  → Groq generates 2-3 sentence educational hint
  → Return: { feedback }
```

### Submission

```
POST /api/submission/score
  Body: { sessionId, questionId, isCorrect, timeTakenSec, attemptNumber, userSql }
  → Fetch question to get basePoints and time_limit_sec
  → calculatePoints() → pointsEarned
  → Insert into `submissions`
  → Upsert `leaderboard_entries` (total_points, correct_answers)
  → Return: { pointsEarned }
```

### Questions (Practice)

```
GET  /api/questions?difficulty=Easy&concept=JOINs
  → Query questions_public view (no solution_sql)
  → Merge solved status from submissions + practice_solves
  → Return: QuestionWithSolved[]

GET  /api/questions/[questionId]
  → Single question + solved flag

POST /api/questions/[questionId]/solve
  → Upsert practice_solves (marks as solved)

POST /api/questions/[questionId]/hint
  Body: { failedSql? }
  → Groq generates educational hint (no solution)
  → Return: { hint }
```

---

## 9. Daily Challenge Flow

This is the main game loop. Follow this when debugging challenge-related issues.

```
Dashboard mounts
    │
    ▼
useChallenge hook → GET /api/challenge/today
    │
    ├── No daily_challenges row for today?
    │       phase = 'ready'
    │       Button: "SQL Challenge" (generates on click)
    │
    ├── daily_challenges exists, user has NO session?
    │       phase = 'ready'
    │       Button: "Join Today's Challenge"
    │
    ├── daily_challenges exists, user has ACTIVE session?
    │       phase = 'in-progress'
    │       Button: "Resume Challenge" → /session/[sessionId]
    │
    └── daily_challenges exists, user has COMPLETED session?
            phase = 'done'
            Shows score + countdown to next UTC midnight

─────────────────────────────────────────────────────────
User clicks "SQL Challenge" (phase = 'ready', no questions yet)
    │
    ▼
prepareChallenge() → POST /api/challenge/generate
    │
    ├── Groq generates 10 questions (4 Easy, 4 Medium, 2 Hard)
    ├── Validates & inserts questions into DB
    └── Upserts daily_challenges for today

    ▼
ChallengeRulesModal opens (shows rules, attempt penalties)
    │
    ▼
User clicks "Start Challenge"
    │
    ▼
startChallenge() → POST /api/session/start
    │
    └── Redirects to /session/[sessionId]
```

**Race condition safety:** `daily_challenges` has a UNIQUE constraint on `challenge_date`. If two users hit generate simultaneously, one upsert wins and both end up with the same questions.

---

## 10. Session (Quiz) Flow

```
/session/[sessionId] mounts
    │
    ├── Fetch session record (question_ids array)
    ├── Fetch all 10 questions (from questions_public)
    ├── Fetch existing submissions (to restore attempt state on refresh)
    └── Start 5-minute countdown (useTimer)

─────────────────────────────────────────────────────
For each question the user sees:

User writes SQL in Monaco editor
    │
    ▼
"Run Query" clicked
    │
    ▼
useSqlExecutor.run(userSql, question)
    │
    ├── executor.ts: sql.js runs schema_sql then userSql in-browser SQLite
    └── validator.ts: compare rows vs question.expected_output
            │
            ├── isCorrect = true  → green result panel, "Submit" available
            └── isCorrect = false → red result panel, diff shown

─────────────────────────────────────────────────────
User clicks "Submit" (or "Next" after correct)
    │
    ▼
POST /api/submission/score
    │
    ├── pointsEarned calculated server-side
    ├── Submission stored in DB
    └── Leaderboard updated

    ▼
Move to next question (current_index + 1)

─────────────────────────────────────────────────────
All 10 questions answered OR timer hits 0:00
    │
    ├── Any unanswered questions auto-submitted as incorrect (0 pts)
    │
    ▼
POST /api/session/complete
    │
    ▼
Redirect to /results/[sessionId]
```

### Attempt penalties

| Attempt | Points multiplier |
|---|---|
| 1st correct | 100% of base + time bonus |
| 2nd correct | 60% of base points |
| 3rd correct | 30% of base points |
| 4th+ or wrong | 0 pts |

---

## 11. SQL Execution & Validation

SQL runs **entirely in the browser** using sql.js (SQLite compiled to WebAssembly). No user SQL ever reaches the server. Only the correctness flag and the user's SQL string are sent to the API.

### Execution (`lib/sql-engine/executor.ts`)

```
executeQuery(schemaSql, userSql)
    │
    ├── Lazy-load sql.js WASM from /sql-wasm.wasm
    ├── initSqlJs({ locateFile: () => '/sql-wasm.wasm' })
    ├── new SQL.Database()           — fresh in-memory SQLite per run
    ├── db.run(schemaSql)            — create tables, insert seed data
    ├── db.exec(userSql)             — run user's query
    └── Return: { rows: Record<string, unknown>[], error }
```

### Validation (`lib/sql-engine/validator.ts`)

```
validateResult(userRows, expectedRows, ordered)
    │
    ├── Normalize both sets: lowercase keys, trim strings, null → null
    │
    ├── ordered = true?
    │       Compare row-by-row in order
    │
    └── ordered = false?
            Sort both arrays by JSON.stringify, then compare
    │
    └── Return: { isCorrect, userOutput, expectedOutput, error }
```

---

## 12. Scoring Logic

Defined in `lib/session/scorer.ts`:

```
calculatePoints(basePoints, timeLimitSec, timeTakenSec, attemptNumber, isCorrect)

  if !isCorrect → return 0

  timeBonus = floor((timeLimitSec - timeTakenSec) / timeLimitSec * basePoints * 0.5)
  totalBase  = basePoints + timeBonus

  attempt 1 → totalBase
  attempt 2 → floor(basePoints * 0.6)
  attempt 3 → floor(basePoints * 0.3)
  attempt 4+ → 0
```

Base points per difficulty:

| Difficulty | Base Points |
|---|---|
| Easy | 10 |
| Medium | 20 |
| Hard | 30 |

---

## 13. Practice Mode Flow

```
/questions mounts
    │
    ▼
GET /api/questions?difficulty=...&concept=...
    │
    ├── Query questions_public (no solution_sql)
    ├── Check submissions (is_correct=true) → solved in contests
    ├── Check practice_solves → solved in practice
    └── Return merged QuestionWithSolved[]
    │
    ▼
Table renders with difficulty/concept filters, pagination (30/page)
Solved questions show a checkmark

─────────────────────────────────────────────────────
User clicks a question → /questions/[questionId]
    │
    ▼
Same Monaco editor as session page — no timer
    │
    ▼
"Run Query" → executor + validator (same as session)
    │
    ├── Correct?
    │       POST /api/questions/[questionId]/solve
    │       Upserts practice_solves → persists solved state
    │
    └── Wrong?
            Show diff, user can try again freely

─────────────────────────────────────────────────────
"Get Hint" button (AiHintButton component)
    │
    ▼
POST /api/questions/[questionId]/hint
    Body: { failedSql? }
    │
    ▼
Groq returns 2-3 sentence educational hint (no solution)
Displayed in collapsible panel
```

---

## 14. Leaderboard Flow

```
/leaderboard mounts
    │
    ▼
useLeaderboard hook
    │
    ├── Initial fetch: supabase
    │     .from('leaderboard_entries')
    │     .select('*')
    │     .order('total_points', { ascending: false })
    │     .limit(50)
    │
    └── setInterval(fetchLeaderboard, 5000) — polls every 5 seconds

─────────────────────────────────────────────────────
leaderboard_entries is updated whenever:
  → POST /api/submission/score   (upsert total_points, correct_answers)
  → POST /api/session/complete   (increment sessions_played)
```

---

## 15. Custom Hooks

Each hook encapsulates a specific domain. They are all browser-side (client components).

### `useAuth`

```typescript
// Returns the current user and a sign-out function
const { user, loading, signOut } = useAuth()
```

- Calls `supabase.auth.getUser()` on mount
- Listens to `onAuthStateChange`
- `signOut()` calls `supabase.auth.signOut()` then redirects to `/`

### `useChallenge`

```typescript
const { status, preparing, starting, prepareChallenge, startChallenge } = useChallenge()
// status.phase: 'loading' | 'ready' | 'in-progress' | 'done' | 'error'
```

- Fetches `GET /api/challenge/today` on mount
- `prepareChallenge()` → POST generate → returns true when ready
- `startChallenge(questionIds, challengeDate)` → POST start → pushes to `/session/[id]`
- Countdown timer until next UTC midnight when phase = 'done'

### `useLeaderboard`

```typescript
const { entries, loading } = useLeaderboard()
// entries: LeaderboardEntry[]
```

- Polls every 5 seconds

### `useSqlExecutor`

```typescript
const { run, running, result, sqlError, reset } = useSqlExecutor()
// result: ValidationResult | null
```

- `run(userSql, question)` → execute → validate → set result
- `reset()` clears result and error

### `useTimer`

```typescript
const { timeLeft, elapsed } = useTimer(300, onExpire)
// timeLeft: seconds remaining
```

- Counts down from `initialSeconds`
- Calls `onExpire` when hitting 0

---

## 16. Key Library Utilities

### `lib/supabase/client.ts`

Browser-only Supabase client (uses `@supabase/ssr` cookie adapter). Use in client components and hooks.

### `lib/supabase/server.ts`

- `createClient()` — server-side client (reads request cookies). Use in API routes and server components.
- `createServiceClient()` — service-role client (bypasses RLS). Use only in trusted API routes (never expose to browser).

### `lib/utils/formatters.ts`

| Function | Returns |
|---|---|
| `formatTime(seconds)` | `"M:SS"` |
| `formatCountdown(seconds)` | `"HH:MM:SS"` |
| `secondsUntilNextUTCMidnight()` | number |
| `formatPoints(points)` | `"+N pts"` |
| `difficultyColor(difficulty)` | Tailwind text color class |
| `conceptColor(concept)` | Tailwind bg + text class pair |
| `getRankSuffix(rank)` | Medal emoji or `"#N"` |

### `lib/utils.ts`

`cn(...inputs)` — combines `clsx` + `tailwind-merge` for safe class merging.

---

## 17. Component Tree

```
RootLayout (layout.tsx)
  └── {children}
        ├── LandingPage (app/page.tsx)
        │
        ├── AuthLayout ((auth)/layout.tsx)
        │     ├── SignInPage
        │     └── SignUpPage
        │
        └── AppLayout ((app)/layout.tsx)
              ├── Navbar
              │     └── AiHintButton (on practice/session pages)
              │
              ├── DashboardPage
              │     └── ChallengeRulesModal
              │
              ├── SessionPage
              │     ├── Monaco Editor
              │     ├── Schema Viewer
              │     ├── Result Panel
              │     └── Timer
              │
              ├── ResultsPage
              │
              ├── LeaderboardPage
              │
              ├── QuestionsPage
              │     └── Filters + Table
              │
              └── QuestionDetailPage
                    ├── Monaco Editor
                    └── AiHintButton
```

---

## 18. Adding a New Feature

### New API route

1. Create `src/app/api/<feature>/route.ts`
2. Get the server Supabase client: `const supabase = await createClient()`
3. Auth check: `const { data: { user } } = await supabase.auth.getUser()` — return 401 if null
4. Use `createServiceClient()` only if you need to bypass RLS
5. Add TypeScript types to `src/types/index.ts` if needed

### New database table

1. Create `supabase/migrations/0XX_<name>.sql`
2. Define table, primary key, foreign keys, indexes
3. Add RLS policies (enable RLS, then define SELECT/INSERT/UPDATE/DELETE policies)
4. Run migration via Supabase dashboard or CLI

### New page (protected)

1. Create `src/app/(app)/<route>/page.tsx`
2. It will automatically inherit Navbar from `(app)/layout.tsx`
3. Middleware already protects the `(app)` group — no extra auth code needed

### New hook

1. Create `src/hooks/use<Name>.ts`
2. Mark with `'use client'` at top
3. Import browser Supabase client from `@/lib/supabase/client`
4. Return stable values — memoize callbacks with `useCallback`

---

*Last updated: May 2026*
