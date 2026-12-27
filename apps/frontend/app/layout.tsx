import type { Metadata, Viewport } from "next";
import { Inter, Bebas_Neue } from "next/font/google";
import localFont from "next/font/local";
import "./globals.css";
import { BrandColorsProvider } from "@/components/brand-colors-provider";
import { ThemeProvider } from "@/components/theme-provider";
import { getThemeLocalStorageBootstrapScript } from "@/lib/theme-bootstrap-script";

const inter = Inter({ subsets: ["latin"] });
const bebasNeue = Bebas_Neue({
  subsets: ["latin"],
  variable: "--font-bebas",
  weight: "400",
});

const cinzel = localFont({
  src: "../public/fonts/cinzel-latin.woff2",
  variable: "--font-cinzel",
  display: "swap",
  weight: "400 500",
});

const cormorant = localFont({
  src: "../public/fonts/cormorant-latin.woff2",
  variable: "--font-cormorant",
  display: "swap",
  weight: "400 600",
});

const lora = localFont({
  src: [
    {
      path: "../public/fonts/lora-latin.woff2",
      weight: "400",
      style: "normal",
    },
    {
      path: "../public/fonts/lora-latin-italic.woff2",
      weight: "400",
      style: "italic",
    },
  ],
  variable: "--font-lora",
  display: "swap",
});

const jost = localFont({
  src: "../public/fonts/jost-latin.woff2",
  variable: "--font-jost",
  display: "swap",
  weight: "400 500",
});

const naskh = localFont({
  src: "../public/fonts/naskh-arabic.woff2",
  variable: "--font-naskh",
  display: "swap",
  weight: "400 600",
});

export const metadata: Metadata = {
  title: "Menulix",
  description: "QR restaurant menu",
};

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
  maximumScale: 5,
  userScalable: true,
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="en" suppressHydrationWarning>
      <head>
        <script
          dangerouslySetInnerHTML={{ __html: getThemeLocalStorageBootstrapScript() }}
          suppressHydrationWarning
        />
      </head>
      <body
        className={`${inter.className} ${bebasNeue.variable} ${cinzel.variable} ${cormorant.variable} ${lora.variable} ${jost.variable} ${naskh.variable}`}
      >
        <ThemeProvider />
        <BrandColorsProvider />
        {children}
      </body>
    </html>
  );
}
