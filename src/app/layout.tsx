import type { Metadata } from 'next';
import { Inter, JetBrains_Mono } from 'next/font/google';
import './globals.css';

const geistSans = Inter({ subsets: ['latin'], variable: '--font-sans' });
const geistMono = JetBrains_Mono({ subsets: ['latin'], variable: '--font-mono' });

export const metadata: Metadata = {
  title: 'SQL League — Master SQL Through Competition',
  description: 'Write SQL queries, solve challenges, and climb the live leaderboard.',
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className={`${geistSans.variable} ${geistMono.variable}`}>
      <body className="antialiased min-h-screen">{children}</body>
    </html>
  );
}
