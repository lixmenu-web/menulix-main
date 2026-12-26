import Link from "next/link";

export default function HomePage() {
  return (
    <main style={{ maxWidth: 880, margin: "0 auto", padding: "48px 20px 80px" }}>
      <p style={{ letterSpacing: "0.12em", textTransform: "uppercase", color: "#7a1f2b" }}>
        Backend only
      </p>
      <h1 style={{ fontSize: 42, marginTop: 8 }}>Menulix API</h1>
      <p style={{ fontSize: 18, lineHeight: 1.6, color: "#5f584f" }}>
        This project exposes the multi-tenant restaurant menu APIs. Welcome, menu, feedback,
        restaurant admin, and super admin screens are meant to be built separately against these
        endpoints.
      </p>
      <p>
        <Link href="/proof">Open the API proof page</Link>
        {" · "}
        <a href="/api/platform-settings">GET /api/platform-settings</a>
      </p>
      <section
        style={{
          marginTop: 32,
          background: "#fffdf9",
          border: "1px solid #e4dcd0",
          borderRadius: 16,
          padding: 24,
        }}
      >
        <h2>Public routes your frontend will own</h2>
        <ul>
          <li>
            <code>/{`{slug}`}</code> welcome
          </li>
          <li>
            <code>/{`{slug}`}/menu?lang=ku|en|ar</code>
          </li>
          <li>
            <code>/{`{slug}`}/feedback</code>
          </li>
          <li>
            <code>/{`{slug}`}/admin-portal/...</code>
          </li>
          <li>
            <code>/super-admin</code> and <code>/super-admin/login</code>
          </li>
        </ul>
        <p>
          Full endpoint documentation lives in <code>API.md</code>. Setup commands live in{" "}
          <code>README.md</code>.
        </p>
      </section>
    </main>
  );
}
