import { createClient } from '@/lib/supabase/server';
import { NextResponse } from 'next/server';

// Exchanges the OAuth code from Google for a Supabase session, then redirects to the app.
export async function GET(request: Request) {
  const { searchParams, origin } = new URL(request.url);
  const code = searchParams.get('code');
  const nextRaw = searchParams.get('next') ?? '/dashboard';
  // Only allow relative paths — prevent open-redirect to external URLs
  const next = nextRaw.startsWith('/') && !nextRaw.startsWith('//') && !nextRaw.includes(':')
    ? nextRaw
    : '/dashboard';

  if (code) {
    const supabase = await createClient();
    const { error } = await supabase.auth.exchangeCodeForSession(code);
    if (!error) {
      return NextResponse.redirect(`${origin}${next}`);
    }
  }

  return NextResponse.redirect(`${origin}/sign-in`);
}
