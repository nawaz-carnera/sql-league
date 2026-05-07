# Technology Stack — SQL League

A complete reference of every technology and tool used in this project, why it was chosen, and what alternatives exist.

---

## Core Framework

### Next.js 14 (App Router)
**Why:** Full-stack React framework with server components, server actions, built-in routing, API routes, and middleware support. The App Router enables fine-grained control over server vs. client rendering, which is critical for protecting routes and keeping Supabase secrets off the client.  
**Alternatives:** Remix, SvelteKit, Nuxt (Vue), plain Express + Vite React SPA

### React 18
**Why:** Declarative UI library; required by Next.js. Concurrent features like `Suspense` and `useTransition` are used for loading states.  
**Alternatives:** Svelte, Vue, SolidJS

### TypeScript 5
**Why:** Static typing catches bugs at compile time, improves IDE autocompletion, and makes the codebase self-documenting. Strict mode is enabled.  
**Alternatives:** Plain JavaScript (no static typing)

---

## Styling & UI

### Tailwind CSS 3
**Why:** Utility-first CSS framework that eliminates the need for separate CSS files. Keeps styles co-located with markup. CSS variables are used for theming.  
**Alternatives:** CSS Modules, Styled Components, Emotion, UnoCSS

### shadcn/ui
**Why:** Copy-paste component library built on Radix UI primitives. Components live in your repo, so you own the code and can customize freely. No version-locked black box.  
**Alternatives:** MUI (Material UI), Mantine, Chakra UI, Ant Design

### Radix UI Primitives
**Why:** Unstyled, accessible headless components (`@radix-ui/react-avatar`, `dialog`, `progress`, `separator`, `toast`). shadcn/ui is built on top of these. Handles keyboard navigation and ARIA attributes automatically.  
**Alternatives:** Headless UI (Tailwind Labs), Ariakit, Ark UI

### @base-ui/react
**Why:** Next-generation headless component library from the Radix team, used for newer primitives not yet in Radix.  
**Alternatives:** Radix UI (for the same primitives once they migrate)

### Lucide React
**Why:** Clean, consistent open-source icon set. Tree-shakeable so only used icons are bundled. Chosen by shadcn/ui as its default icon library.  
**Alternatives:** Heroicons, React Icons, Phosphor Icons, Tabler Icons

### Framer Motion
**Why:** Production-grade animation library for React. Used for page transitions, leaderboard animations, and UI feedback effects.  
**Alternatives:** React Spring, Motion One, CSS transitions, GSAP

### tw-animate-css
**Why:** Brings animate.css keyframes into Tailwind as utilities (e.g. `animate-fade-in`). Lightweight supplement for simple entrance/exit animations.  
**Alternatives:** Writing custom `@keyframes` in globals.css, Tailwind's built-in `animate-*` utilities

### class-variance-authority (CVA)
**Why:** Manages component variant logic (e.g. button `size` and `variant` props) with type-safe API. Pairs with shadcn/ui component patterns.  
**Alternatives:** Manual ternary/clsx logic, Stitches variants

### clsx + tailwind-merge
**Why:** `clsx` conditionally joins class strings; `tailwind-merge` resolves Tailwind class conflicts so later classes properly override earlier ones (e.g. `p-4` vs `p-2`).  
**Alternatives:** `cn()` helper combining both (used in `src/lib/utils.ts`), classnames package

---

## Backend & Database

### Supabase
**Why:** Managed PostgreSQL with a built-in auth system, Row Level Security, real-time subscriptions, and a JavaScript SDK. Eliminates the need to build auth from scratch. Offers a local development CLI with migration support.  
**Alternatives:** Firebase (NoSQL), PlanetScale (MySQL), Neon (serverless Postgres), custom Postgres + NextAuth

### @supabase/supabase-js
**Why:** Official JavaScript client for querying the database and calling Supabase Auth from the browser or Node.js.  
**Alternatives:** Direct REST/SQL calls via `fetch`, `pg` npm package

### @supabase/ssr
**Why:** Provides Supabase client factories tailored for Next.js App Router — one for server components/actions and one for middleware — handling cookie-based session management correctly in a server-rendered context.  
**Alternatives:** Manual cookie handling with `@supabase/supabase-js`, `@supabase/auth-helpers-nextjs` (older pattern)

### PostgreSQL (via Supabase)
**Why:** Relational database powering all data: profiles, questions, sessions, submissions, leaderboard, and daily challenges. SQL-native, which is fitting for an SQL learning app.  
**Alternatives:** MySQL, SQLite, MongoDB, DynamoDB

### Supabase CLI (dev dependency)
**Why:** Manages local Supabase instances, runs migrations, seeds data, and generates types. Keeps database schema version-controlled in `supabase/migrations/`.  
**Alternatives:** Flyway, Liquibase, Drizzle Kit (if using Drizzle ORM)

---

## SQL Engine

### sql.js
**Why:** SQLite compiled to WebAssembly, running entirely in the browser. Lets users execute SQL queries client-side without sending them to a server. This provides instant feedback and keeps the challenge validation sandboxed.  
**Alternatives:** Server-side query execution via API route (higher latency, no offline support), DuckDB WASM (more powerful but heavier)

### @monaco-editor/react
**Why:** Embeds VS Code's Monaco editor into the app. Provides SQL syntax highlighting, IntelliSense-style autocompletion, and a familiar coding experience.  
**Alternatives:** CodeMirror 6, Ace Editor, plain `<textarea>`

---

## AI Integration

### Groq SDK (groq-sdk)
**Why:** Provides access to Groq's inference API, which serves large language models (e.g. Llama) at very high speed. Used for AI-powered hints during SQL challenges.  
**Alternatives:** OpenAI API, Anthropic Claude API, Google Gemini API, local Ollama

---

## Validation

### Zod 4
**Why:** TypeScript-first schema validation library. Used to validate API request bodies, environment variables, and user inputs. Schemas double as TypeScript type definitions.  
**Alternatives:** Yup, Valibot, Joi, ArkType

---

## Middleware & Auth

### Next.js Middleware (`src/middleware.ts`)
**Why:** Runs on the Edge before a request reaches a route. Used to check Supabase session cookies and redirect unauthenticated users away from protected routes (`/dashboard`, `/session`, `/leaderboard`, `/results`).  
**Alternatives:** Route-level auth guards in server components, a third-party auth middleware

---

## Developer Tooling

### ESLint 8 + eslint-config-next
**Why:** Lints for common React/Next.js mistakes, enforces hooks rules, and flags unused variables. `next/core-web-vitals` extends Core Web Vitals-aware rules.  
**Alternatives:** Biome (combines lint + format), oxlint

### PostCSS
**Why:** Required by Tailwind CSS to process and transform CSS at build time.  
**Alternatives:** Not practically replaceable when using Tailwind

### TypeScript strict mode
**Why:** `"strict": true` in `tsconfig.json` enables all strict checks (`noImplicitAny`, `strictNullChecks`, etc.), preventing an entire class of runtime bugs.  
**Alternatives:** Looser TS settings (not recommended for new projects)

---

## Project Structure Summary

| Layer | Technology |
|---|---|
| Framework | Next.js 14 (App Router) |
| Language | TypeScript 5 |
| Styling | Tailwind CSS + shadcn/ui + Radix UI |
| Animations | Framer Motion + tw-animate-css |
| Icons | Lucide React |
| Database | Supabase (PostgreSQL) |
| Auth | Supabase Auth + @supabase/ssr |
| In-browser SQL | sql.js (SQLite WASM) |
| Code Editor | Monaco Editor |
| AI Hints | Groq SDK |
| Validation | Zod |
| Linting | ESLint + eslint-config-next |
| DB Migrations | Supabase CLI |
