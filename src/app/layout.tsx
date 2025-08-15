import type { Metadata } from 'next';
import { Inter } from 'next/font/google';
import './globals.css';
import Header from '@/components/layout/Header';
import Footer from '@/components/layout/Footer';

import { AuthProvider } from '@/hooks/useAuth';

const inter = Inter({ subsets: ['latin'] });

export const metadata: Metadata = {
  title: 'ModernWeb - Build Modern Web Apps That Scale',
  description:
    'Create stunning, performant web applications with the latest technologies. Built for developers who demand excellence.',
  keywords: [
    'Next.js',
    'React',
    'TypeScript',
    'Tailwind CSS',
    'Web Development',
    'Modern Web Apps',
  ],
  authors: [{ name: 'ModernWeb Team' }],
  creator: 'ModernWeb',
  publisher: 'ModernWeb',
  robots: 'index, follow',
  metadataBase: new URL('https://modernweb.app'),
  openGraph: {
    type: 'website',
    locale: 'en_US',
    url: 'https://modernweb.app',
    title: 'ModernWeb - Build Modern Web Apps That Scale',
    description:
      'Create stunning, performant web applications with the latest technologies.',
    siteName: 'ModernWeb',
    images: [
      {
        url: '/og-image.jpg',
        width: 1200,
        height: 630,
        alt: 'ModernWeb - Modern Web Development',
      },
    ],
  },
  twitter: {
    card: 'summary_large_image',
    title: 'ModernWeb - Build Modern Web Apps That Scale',
    description:
      'Create stunning, performant web applications with the latest technologies.',
    images: ['/og-image.jpg'],
  },
};

export const viewport = {
  width: 'device-width',
  initialScale: 1,
  themeColor: '#3b82f6',
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en" className="scroll-smooth">
      <body className={`${inter.className} antialiased bg-white text-gray-900`}>
        <AuthProvider>
          <div className="min-h-screen flex flex-col">
            <Header />
            <main className="flex-grow">{children}</main>
            <Footer />
          </div>
        </AuthProvider>
      </body>
    </html>
  );
}
