import './globals.css';
import type { Metadata } from 'next';

export const metadata: Metadata = { title: 'LOGISTIC INTIBOGA', description: 'Sistem manajemen logistik PT Intiboga Mandiri' };
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) { return <html lang="id"><head><link rel="manifest" href="/manifest.webmanifest" /></head><body>{children}</body></html>; }
