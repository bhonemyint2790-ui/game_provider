import type { Metadata } from 'next';
import './globals.css';

export const metadata: Metadata = {
  title: 'Game Provider Admin',
  description: 'Painel administrativo do Game Provider Engine',
  icons: {
    icon: '/game-provider-simbol.png',
    shortcut: '/game-provider-simbol.png',
    apple: '/game-provider-simbol.png',
  },
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="pt-BR" className="dark">
      <body className="font-sans antialiased">
        {children}
      </body>
    </html>
  );
}
