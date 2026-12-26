export default function BackendStatusPage() {
  return (
    <main style={{ maxWidth: 720, margin: "0 auto", padding: 40, fontFamily: "sans-serif" }}>
      <h1>Menulix backend</h1>
      <p>This process serves API, public data, and legacy media routes.</p>
      <p>
        Browser traffic should use the frontend origin so session cookies stay same-origin.
      </p>
      <ul>
        <li>
          <code>/api/*</code>
        </li>
        <li>
          <code>/data/*</code>
        </li>
        <li>
          <code>/assets/*</code>
        </li>
      </ul>
    </main>
  );
}
