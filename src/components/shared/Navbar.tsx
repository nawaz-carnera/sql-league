'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { useAuth } from '@/hooks/useAuth';
import { Button } from '@/components/ui/button';
import { Database, Trophy, LayoutDashboard, LogOut, BookOpen } from 'lucide-react';
import { cn } from '@/lib/utils';

const navLinks = [
  { href: '/dashboard', label: 'Dashboard', icon: LayoutDashboard },
  { href: '/questions', label: 'Questions', icon: BookOpen },
  { href: '/leaderboard', label: 'Leaderboard', icon: Trophy },
];

// Sticky top navigation bar with logo, nav links, username display, and sign-out button.
export function Navbar() {
  const pathname = usePathname();
  const { user, signOut } = useAuth();

  return (
    <nav className="sticky top-0 z-50 border-b border-white/5 bg-background/80 backdrop-blur-xl">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="flex h-16 items-center justify-between">
          <Link href="/dashboard" className="flex items-center gap-2.5 group">
            <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-blue-500/20 ring-1 ring-blue-500/40 group-hover:bg-blue-500/30 transition-colors">
              <Database className="h-4 w-4 text-blue-400" />
            </div>
            <span className="font-bold text-lg tracking-tight">
              SQL<span className="text-blue-400">League</span>
            </span>
          </Link>

          <div className="flex items-center gap-1">
            {navLinks.map(({ href, label, icon: Icon }) => (
              <Link key={href} href={href}>
                <Button
                  variant="ghost"
                  size="sm"
                  className={cn(
                    'gap-2 text-muted-foreground hover:text-foreground',
                    pathname.startsWith(href) && 'bg-white/5 text-foreground'
                  )}
                >
                  <Icon className="h-4 w-4" />
                  {label}
                </Button>
              </Link>
            ))}

            <div className="ml-3 flex items-center gap-3 pl-3 border-l border-white/10">
              <span className="text-sm text-muted-foreground hidden sm:block">
                {user?.email?.split('@')[0]}
              </span>
              <Button
                variant="ghost"
                size="sm"
                onClick={signOut}
                className="gap-2 text-muted-foreground hover:text-rose-400"
              >
                <LogOut className="h-4 w-4" />
                <span className="hidden sm:inline">Sign out</span>
              </Button>
            </div>
          </div>
        </div>
      </div>
    </nav>
  );
}
