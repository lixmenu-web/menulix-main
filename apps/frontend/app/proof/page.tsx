"use client";

import { FormEvent, useState } from "react";

async function call(path: string, init?: RequestInit) {
  const response = await fetch(path, {
    credentials: "include",
    ...init,
    headers: {
      ...(init?.body && !(init.body instanceof FormData) ? { "Content-Type": "application/json" } : {}),
      ...(init?.headers || {}),
    },
  });
  const text = await response.text();
  try {
    return { status: response.status, body: JSON.parse(text) };
  } catch {
    return { status: response.status, body: text };
  }
}

export default function ProofPage() {
  const [output, setOutput] = useState("Ready.");
  const [slug, setSlug] = useState("demo-cafe");
  const [pin, setPin] = useState("1234");
  const [superPin, setSuperPin] = useState("");

  async function run(label: string, path: string, init?: RequestInit) {
    setOutput(`Calling ${label}...`);
    const result = await call(path, init);
    setOutput(JSON.stringify({ label, ...result }, null, 2));
  }

  function onCreateRestaurant(event: FormEvent) {
    event.preventDefault();
    void run("create restaurant", "/api/super-admin/restaurants", {
      method: "POST",
      body: JSON.stringify({ slug, nameEn: "Demo Cafe", nameKu: "دیمۆ", nameAr: "مقهى" }),
    });
  }

  return (
    <main style={{ maxWidth: 920, margin: "0 auto", padding: "40px 20px 80px" }}>
      <h1>API proof page</h1>
      <p>This page only exercises the backend. It is not the product UI.</p>

      <div style={{ display: "grid", gap: 12, marginBottom: 24 }}>
        <label style={{ display: "grid", gap: 6 }}>
          Restaurant slug
          <input value={slug} onChange={(e) => setSlug(e.target.value)} style={{ padding: 8 }} />
        </label>
        <label style={{ display: "grid", gap: 6 }}>
          Restaurant admin PIN
          <input value={pin} onChange={(e) => setPin(e.target.value)} style={{ padding: 8 }} />
        </label>
        <label style={{ display: "grid", gap: 6 }}>
          Super admin PIN
          <input value={superPin} onChange={(e) => setSuperPin(e.target.value)} style={{ padding: 8 }} />
        </label>
      </div>

      <div style={{ display: "flex", flexWrap: "wrap", gap: 8 }}>
        <button onClick={() => run("platform settings", "/api/platform-settings")}>Platform settings</button>
        <button
          onClick={() =>
            run("super admin login", "/api/super-admin/login", {
              method: "POST",
              body: JSON.stringify({ pin: superPin }),
            })
          }
        >
          Super admin login
        </button>
        <button onClick={() => run("list restaurants", "/api/super-admin/restaurants")}>List restaurants</button>
        <button onClick={onCreateRestaurant as unknown as () => void}>Create restaurant</button>
        <button
          onClick={() =>
            run("admin login", "/api/admin/login", {
              method: "POST",
              body: JSON.stringify({ pin, slug }),
            })
          }
        >
          Admin login
        </button>
        <button onClick={() => run("admin session", "/api/admin/check-session")}>Check admin session</button>
        <button onClick={() => run("menu bootstrap", `/api/${slug}/public/menu-bootstrap`)}>Menu bootstrap</button>
        <button onClick={() => run("public restaurant", `/data/restaurant?slug=${slug}`)}>Public restaurant</button>
        <button onClick={() => run("public menu", `/data/menu?slug=${slug}`)}>Public menu</button>
      </div>

      <pre
        style={{
          marginTop: 24,
          background: "#1d1a16",
          color: "#f6f3ee",
          padding: 16,
          borderRadius: 12,
          overflow: "auto",
          minHeight: 240,
          whiteSpace: "pre-wrap",
        }}
      >
        {output}
      </pre>
    </main>
  );
}
