import type { Metadata } from 'next';
import './globals.css';

export const metadata: Metadata = {
  title: { default: 'HottestStudent.live — Your campus. Your moment.', template: '%s | HottestStudent.live' },
  description: 'A consent-first campus recognition platform. Make your moment at IAUE.',
  metadataBase: new URL(process.env.AUTH_URL || 'https://hotteststudent.live'),
  openGraph: { title: 'HottestStudent.live', description: 'Your campus. Your moment.', type: 'website' },
};
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="en"><body>{children}</body></html>;
}
