import { notFound } from "next/navigation";
import { isReservedSlug } from "@menulix/shared";

export default async function RestaurantSlugPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  if (isReservedSlug(slug)) notFound();
  return (
    <main style={{ maxWidth: 720, margin: "0 auto", padding: 40 }}>
      <h1>/{slug}</h1>
      <p>Welcome page UI is not included. Use the public restaurant APIs for this tenant.</p>
      <p>
        Try <code>/api/{slug}/public/menu-bootstrap</code> or <code>/data/restaurant?slug={slug}</code>.
      </p>
    </main>
  );
}
