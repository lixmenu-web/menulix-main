import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Menulix API",
  description: "Backend-only multi-tenant QR restaurant menu platform",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
