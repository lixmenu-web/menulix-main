import { notFound } from "next/navigation";
import { isReservedSlug, normalizeMenuLang } from "@menulix/shared";

export default async function RestaurantMenuPage({
  params,
  searchParams,
}: {
  params: Promise<{ slug: string }>;
  searchParams: Promise<{ lang?: string }>;
}) {
  const { slug } = await params;
  const query = await searchParams;
  if (isReservedSlug(slug)) notFound();
  const lang = normalizeMenuLang(query.lang);
  return (
    <main style={{ maxWidth: 720, margin: "0 auto", padding: 40 }}>
      <h1>/{slug}/menu</h1>
      <p>Menu UI is not included. Language resolved to {lang}.</p>
    </main>
  );
}
