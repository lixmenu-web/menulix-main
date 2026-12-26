import { notFound } from "next/navigation";
import { isReservedSlug } from "@menulix/shared";

export default async function RestaurantFeedbackPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  if (isReservedSlug(slug)) notFound();
  return (
    <main style={{ maxWidth: 720, margin: "0 auto", padding: 40 }}>
      <h1>/{slug}/feedback</h1>
      <p>Feedback UI is not included. POST ratings to /api/feedback.</p>
    </main>
  );
}
