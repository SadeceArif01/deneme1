import type { Metadata } from "next";
import "./globals.css";
import Link from "next/link";
import { createClient } from "@/lib/supabase/server";

export const metadata: Metadata = { title: "CPM2 GARAJ | Türkiye'nin CPM2 Topluluğu", description: "Car Parking Multiplayer 2 oyuncuları için araç galerisi ve topluluk." };
export default async function RootLayout({ children }: Readonly<{children: React.ReactNode}>) {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  return <html lang="tr"><body><header className="wrap nav"><Link className="brand" href="/">CPM2 <span>GARAJ</span></Link><nav className="links"><Link href="/">Ana Sayfa</Link><Link href="/ilanlar">Araçlar</Link>{user ? <><Link href="/ilan-ekle">İlan Ekle</Link><Link href="/hesabim">Hesabım</Link><form action="/auth/signout" method="post"><button className="btn secondary" type="submit">Çıkış</button></form></> : <Link className="btn" href="/giris">Giriş / Kayıt</Link>}</nav></header>{children}<footer><div className="wrap">© {new Date().getFullYear()} CPM2 GARAJ · Oyuncu topluluğu tarafından, oyuncular için.</div></footer></body></html>;
}