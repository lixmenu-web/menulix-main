import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Menulix API",
  description: "Backend for the multi-tenant QR restaurant menu platform",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
