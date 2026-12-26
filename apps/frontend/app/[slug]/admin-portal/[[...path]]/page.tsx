import { notFound } from "next/navigation";
import { isReservedSlug } from "@menulix/shared";

export default async function AdminPortalPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  if (isReservedSlug(slug)) notFound();
  return (
    <main style={{ maxWidth: 720, margin: "0 auto", padding: 40 }}>
      <h1>/{slug}/admin-portal</h1>
      <p>Restaurant admin UI is not included. Authenticate with POST /api/admin/login.</p>
    </main>
  );
}
