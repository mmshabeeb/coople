import type { Metadata } from 'next';
import { AdminProvider } from '@/components/AdminProvider';
import './globals.css';

export const metadata: Metadata = {
  metadataBase: new URL('http://localhost:3002'),
  title: 'Coople Admin Console',
  description: 'Calicut operations, safety queue, KYC verification, venues & rules',
  openGraph: {
    title: 'Coople Admin Console',
    description: 'Calicut operations & safety console',
    images: ['/og-preview.png'],
  },
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body>
        <AdminProvider>{children}</AdminProvider>
      </body>
    </html>
  );
}
