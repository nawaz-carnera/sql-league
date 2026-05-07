-- Enable RLS on all tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leaderboard_entries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.seen_questions ENABLE ROW LEVEL SECURITY;

-- profiles: users can only read/update their own
CREATE POLICY "profiles_select_own" ON public.profiles FOR SELECT USING (auth.uid() = id);
CREATE POLICY "profiles_update_own" ON public.profiles FOR UPDATE USING (auth.uid() = id);

-- questions: deny direct access (use questions_public view instead)
CREATE POLICY "questions_no_direct_access" ON public.questions FOR SELECT USING (false);

-- sessions: users see only their own
CREATE POLICY "sessions_select_own" ON public.sessions FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "sessions_insert_own" ON public.sessions FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "sessions_update_own" ON public.sessions FOR UPDATE USING (auth.uid() = user_id);

-- submissions: users see only their own
CREATE POLICY "submissions_select_own" ON public.submissions FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "submissions_insert_own" ON public.submissions FOR INSERT WITH CHECK (auth.uid() = user_id);

-- leaderboard: public read, users update own row
CREATE POLICY "leaderboard_select_all" ON public.leaderboard_entries FOR SELECT USING (true);
CREATE POLICY "leaderboard_insert_own" ON public.leaderboard_entries FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "leaderboard_update_own" ON public.leaderboard_entries FOR UPDATE USING (auth.uid() = user_id);

-- seen_questions: users see only their own
CREATE POLICY "seen_select_own" ON public.seen_questions FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "seen_insert_own" ON public.seen_questions FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "seen_delete_own" ON public.seen_questions FOR DELETE USING (auth.uid() = user_id);
