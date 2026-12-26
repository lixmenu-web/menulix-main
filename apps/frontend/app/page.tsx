export default function HomePage() {
  return (
    <main
      style={{
        maxWidth: 720,
        margin: "0 auto",
        padding: "64px 20px",
        color: "#f6f3ee",
        fontFamily: "Georgia, 'Times New Roman', serif",
      }}
    >
      <p style={{ letterSpacing: "0.12em", textTransform: "uppercase", color: "#d6c7b2" }}>Menulix</p>
      <h1 style={{ fontSize: 42, marginTop: 8 }}>Restaurant menus</h1>
      <p style={{ fontSize: 18, lineHeight: 1.6, color: "#d8d0c6" }}>
        Open a restaurant welcome page at <code>/{`{slug}`}</code>, then continue to{" "}
        <code>/{`{slug}`}/menu</code>.
      </p>
      <p style={{ marginTop: 24 }}>
        Templates: <strong>Original</strong> and <strong>Luxury Editorial</strong>.
      </p>
    </main>
  );
}
