import { notFound } from "next/navigation";
import { isReservedSlug } from "@menulix/shared";
import { MenuLogoTransitionProvider } from "@/components/menu-logo-transition";
import { getCachedThemeForSlug } from "@/lib/theme-server";

export default async function SlugLayout({
  children,
  params,
}: {
  children: React.ReactNode;
  params: Promise<{ slug: string }>;
}) {
  const { slug } = await params;
  if (isReservedSlug(slug)) notFound();

  const themePayload = await getCachedThemeForSlug(slug);
  if (!themePayload) notFound();

  const themeScript = `window.__INITIAL_THEME__=${JSON.stringify(themePayload)};`;

  return (
    <>
      <script dangerouslySetInnerHTML={{ __html: themeScript }} suppressHydrationWarning />
      <MenuLogoTransitionProvider>{children}</MenuLogoTransitionProvider>
    </>
  );
}
