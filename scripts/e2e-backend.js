const crypto = require("crypto");
const fs = require("fs");
const { PrismaClient } = require("@prisma/client");
const {
  DeleteObjectCommand,
  HeadObjectCommand,
  ListObjectsV2Command,
  S3Client,
} = require("@aws-sdk/client-s3");
const sharp = require("sharp");

const BASE = process.env.E2E_BASE_URL || "http://localhost:3001";
const results = [];

function loadEnv() {
  const env = {};
  const envPath = fs.existsSync("apps/backend/.env") ? "apps/backend/.env" : ".env";
  for (const line of fs.readFileSync(envPath, "utf8").split(/\r?\n/)) {
    if (!line || line.trim().startsWith("#") || !line.includes("=")) continue;
    const i = line.indexOf("=");
    const key = line.slice(0, i).trim();
    const value = line.slice(i + 1).trim().replace(/^['"]|['"]$/g, "");
    env[key] = value;
    if (!process.env[key]) process.env[key] = value;
  }
  return env;
}

loadEnv();
const prisma = new PrismaClient();

function record(phase, id, name, status, detail) {
  results.push({ phase, id, name, status, detail: detail || "" });
  console.log(`${status.toUpperCase()} ${id} ${name}${detail ? ` :: ${detail}` : ""}`);
}

function cookieHeader(response) {
  const raw = response.headers.getSetCookie?.() || [];
  return raw.map((item) => item.split(";")[0]).join("; ");
}

async function request(path, options = {}) {
  const response = await fetch(`${BASE}${path}`, options);
  const buffer = Buffer.from(await response.arrayBuffer());
  const text = buffer.toString("utf8");
  let json = null;
  try {
    json = JSON.parse(text);
  } catch {
    json = null;
  }
  return { status: response.status, json, text, buffer, response, headers: response.headers };
}

function jsonReq(path, method, body, cookie) {
  return request(path, {
    method,
    headers: {
      "Content-Type": "application/json",
      ...(cookie ? { cookie } : {}),
    },
    body: body == null ? undefined : JSON.stringify(body),
  });
}

async function check(phase, id, name, fn) {
  try {
    const detail = await fn();
    record(phase, id, name, "passed", typeof detail === "string" ? detail : "");
  } catch (error) {
    record(phase, id, name, "failed", error instanceof Error ? error.message : "unknown");
  }
}

function assert(condition, message) {
  if (!condition) throw new Error(message);
}

function encodeSigned(value, secret) {
  const encoded = Buffer.from(value, "utf8").toString("base64url");
  const signature = crypto.createHmac("sha256", secret).update(value).digest("base64url");
  return `${encoded}.${signature}`;
}

async function jpeg(width, height, color) {
  return sharp({
    create: { width, height, channels: 3, background: color },
  })
    .jpeg({ quality: 90 })
    .toBuffer();
}

function mp4() {
  return Buffer.concat([
    Buffer.from([0x00, 0x00, 0x00, 0x18]),
    Buffer.from("ftyp"),
    Buffer.from("isom"),
    Buffer.from([0x00, 0x00, 0x00, 0x00]),
    Buffer.from("isom"),
    Buffer.from("mp41"),
  ]);
}

function r2Client(env) {
  const endpoint =
    env.R2_ENDPOINT ||
    (env.R2_ACCOUNT_ID ? `https://${env.R2_ACCOUNT_ID}.r2.cloudflarestorage.com` : "");
  return new S3Client({
    region: "auto",
    endpoint,
    credentials: {
      accessKeyId: env.R2_ACCESS_KEY_ID,
      secretAccessKey: env.R2_SECRET_ACCESS_KEY,
    },
  });
}

async function objectExists(client, bucket, key) {
  try {
    await client.send(new HeadObjectCommand({ Bucket: bucket, Key: key }));
    return true;
  } catch {
    return false;
  }
}

async function countR2(client, bucket) {
  let count = 0;
  let token;
  do {
    const listed = await client.send(
      new ListObjectsV2Command({ Bucket: bucket, ContinuationToken: token }),
    );
    count += listed.KeyCount || (listed.Contents || []).length;
    token = listed.IsTruncated ? listed.NextContinuationToken : undefined;
  } while (token);
  return count;
}

async function uploadFile(cookie, scope, buffer, fileName, mime, extra = {}) {
  const form = new FormData();
  form.set("scope", scope);
  form.set("file", new Blob([buffer], { type: mime }), fileName);
  if (extra.restaurantId) form.set("restaurantId", extra.restaurantId);
  if (extra.itemId) form.set("itemId", extra.itemId);
  return request("/api/r2/upload", {
    method: "POST",
    headers: cookie ? { cookie } : {},
    body: form,
  });
}

async function main() {
  const env = loadEnv();
  const stamp = Date.now();
  const slugA = `e2e-a-${stamp}`;
  const slugB = `e2e-b-${stamp}`;
  const client = r2Client(env);
  const state = {
    superCookie: "",
    cookieA: "",
    cookieB: "",
    restaurantA: null,
    restaurantB: null,
    originalPlatform: null,
    section1: null,
    section2: null,
    category1: null,
    category2: null,
    item1: null,
    item2: null,
    mediaKeys: [],
  };

  const health = await request("/api/platform-settings");
  if (health.status !== 200) {
    throw new Error(`dev server unavailable: ${health.status}`);
  }

  await check(2, "P2.01", "Super admin rejects wrong password", async () => {
    const res = await jsonReq("/api/super-admin/login", "POST", { pin: "wrong-password-value" });
    assert(res.status === 401, `status ${res.status}`);
  });

  await check(2, "P2.02", "Super admin login succeeds", async () => {
    const res = await jsonReq("/api/super-admin/login", "POST", { pin: env.SUPER_ADMIN_PASSWORD });
    assert(res.status === 200 && res.json?.ok === true, `status ${res.status}`);
    state.superCookie = cookieHeader(res.response);
    assert(state.superCookie.includes("super_admin_session="), "missing cookie");
  });

  await check(2, "P2.03", "Super admin session check succeeds", async () => {
    const res = await request("/api/super-admin/check-session", {
      headers: { cookie: state.superCookie },
    });
    assert(res.status === 200 && res.json?.authenticated === true, `status ${res.status}`);
  });

  await check(2, "P2.04", "Unauthorized super admin restaurants list is rejected", async () => {
    const res = await request("/api/super-admin/restaurants");
    assert(res.status === 401, `status ${res.status}`);
  });

  await check(2, "P2.05", "Reserved slug is rejected", async () => {
    const res = await jsonReq(
      "/api/super-admin/restaurants",
      "POST",
      { slug: "admin", nameEn: "Nope" },
      state.superCookie,
    );
    assert(res.status === 400, `status ${res.status}`);
  });

  await check(2, "P2.06", "Invalid slug is rejected", async () => {
    const res = await jsonReq(
      "/api/super-admin/restaurants",
      "POST",
      { slug: "Bad_Slug", nameEn: "Nope" },
      state.superCookie,
    );
    assert(res.status === 400, `status ${res.status}`);
  });

  await check(2, "P2.07", "Create isolated test restaurant A", async () => {
    const res = await jsonReq(
      "/api/super-admin/restaurants",
      "POST",
      { slug: slugA, nameEn: "E2E Cafe A", nameKu: "E2E A", nameAr: "E2E A" },
      state.superCookie,
    );
    assert(res.status === 201 && res.json?.restaurant?.slug === slugA, `status ${res.status}`);
    state.restaurantA = res.json.restaurant;
  });

  await check(2, "P2.08", "Create isolated test restaurant B", async () => {
    const res = await jsonReq(
      "/api/super-admin/restaurants",
      "POST",
      { slug: slugB, nameEn: "E2E Cafe B", nameKu: "E2E B", nameAr: "E2E B" },
      state.superCookie,
    );
    assert(res.status === 201 && res.json?.restaurant?.id, `status ${res.status}`);
    state.restaurantB = res.json.restaurant;
  });

  await check(2, "P2.09", "Retrieve restaurants as super admin", async () => {
    const res = await request("/api/super-admin/restaurants", {
      headers: { cookie: state.superCookie },
    });
    const slugs = (res.json?.restaurants || []).map((item) => item.slug);
    assert(res.status === 200 && slugs.includes(slugA) && slugs.includes(slugB), `status ${res.status}`);
  });

  await check(2, "P2.10", "Create restaurant admin for A", async () => {
    const res = await jsonReq(
      "/api/super-admin/admins",
      "POST",
      { restaurantId: state.restaurantA.id, pin: "1234", displayName: "E2E Admin A" },
      state.superCookie,
    );
    assert(res.status === 201 && res.json?.admin?.id, `status ${res.status}`);
    assert(!("pinHash" in (res.json.admin || {})), "pin hash leaked");
  });

  await check(2, "P2.11", "Create restaurant admin for B", async () => {
    const res = await jsonReq(
      "/api/super-admin/admins",
      "POST",
      { restaurantId: state.restaurantB.id, pin: "5678", displayName: "E2E Admin B" },
      state.superCookie,
    );
    assert(res.status === 201 && res.json?.admin?.id, `status ${res.status}`);
  });

  await check(2, "P2.12", "List admins without PIN hashes", async () => {
    const res = await request(`/api/super-admin/admins?restaurantId=${state.restaurantA.id}`, {
      headers: { cookie: state.superCookie },
    });
    assert(res.status === 200 && Array.isArray(res.json?.admins) && res.json.admins.length === 1, `status ${res.status}`);
    assert(!("pinHash" in res.json.admins[0]), "pin hash leaked");
  });

  await check(2, "P2.13", "Read platform settings as super admin", async () => {
    const res = await request("/api/super-admin/platform-settings", {
      headers: { cookie: state.superCookie },
    });
    assert(res.status === 200, `status ${res.status}`);
    state.originalPlatform = {
      footerLogoR2Key: res.json.footerLogoR2Key ?? null,
      footerLogoR2Url: res.json.footerLogoR2Url ?? null,
    };
  });

  await check(2, "P2.14", "Unauthorized platform settings write is rejected", async () => {
    const res = await jsonReq("/api/super-admin/platform-settings", "PUT", {
      footerLogoR2Key: null,
      footerLogoR2Url: null,
    });
    assert(res.status === 401, `status ${res.status}`);
  });

  await check(3, "P3.01", "Restaurant admin login succeeds", async () => {
    const res = await jsonReq("/api/admin/login", "POST", { pin: "1234", slug: slugA });
    assert(res.status === 200 && res.json?.restaurantSlug === slugA, `status ${res.status}`);
    state.cookieA = cookieHeader(res.response);
  });

  await check(3, "P3.02", "Restaurant B admin login succeeds", async () => {
    const res = await jsonReq("/api/admin/login", "POST", { pin: "5678", slug: slugB });
    assert(res.status === 200, `status ${res.status}`);
    state.cookieB = cookieHeader(res.response);
  });

  await check(3, "P3.03", "Admin session check succeeds", async () => {
    const res = await request("/api/admin/check-session", { headers: { cookie: state.cookieA } });
    assert(res.status === 200 && res.json?.restaurantId === state.restaurantA.id, `status ${res.status}`);
  });

  await check(3, "P3.04", "Admin bootstrap succeeds", async () => {
    const res = await request(`/api/${slugA}/admin/bootstrap`, { headers: { cookie: state.cookieA } });
    assert(res.status === 200 && res.json?.restaurant?.slug === slugA, `status ${res.status}`);
    assert(res.json.theme && res.json.uiSettings && Array.isArray(res.json.menuStructure), "missing bootstrap fields");
  });

  await check(3, "P3.05", "Update restaurant names and settings", async () => {
    const res = await jsonReq(
      "/api/admin/settings",
      "PUT",
      {
        nameEn: "E2E Cafe A Updated",
        nameKu: "E2E A Updated",
        nameAr: "E2E A Updated",
        welcomeTextEn: "Welcome to E2E",
        phoneNumber: "07500000000",
        serviceChargePercent: 5,
      },
      state.cookieA,
    );
    assert(res.status === 200 && res.json?.settings?.nameEn === "E2E Cafe A Updated", `status ${res.status}`);
    const row = await prisma.restaurant.findUnique({ where: { id: state.restaurantA.id } });
    assert(row?.nameEn === "E2E Cafe A Updated" && row.serviceChargePercent === 5, "db settings mismatch");
  });

  await check(3, "P3.06", "Create menu sections", async () => {
    const first = await jsonReq(
      "/api/admin/sections",
      "POST",
      { nameKu: "سەرەکی", nameEn: "Mains", nameAr: "رئيسية" },
      state.cookieA,
    );
    const second = await jsonReq(
      "/api/admin/sections",
      "POST",
      { nameKu: "شیرینی", nameEn: "Desserts", nameAr: "حلويات" },
      state.cookieA,
    );
    assert(first.status === 201 && second.status === 201, `status ${first.status}/${second.status}`);
    state.section1 = first.json.section;
    state.section2 = second.json.section;
  });

  await check(3, "P3.07", "Create categories", async () => {
    const first = await jsonReq(
      "/api/admin/categories",
      "POST",
      { sectionId: state.section1.id, nameKu: "برگر", nameEn: "Burgers", nameAr: "برغر" },
      state.cookieA,
    );
    const second = await jsonReq(
      "/api/admin/categories",
      "POST",
      { sectionId: state.section2.id, nameKu: "کێک", nameEn: "Cakes", nameAr: "كيك" },
      state.cookieA,
    );
    assert(first.status === 201 && second.status === 201, `status ${first.status}/${second.status}`);
    state.category1 = first.json.category;
    state.category2 = second.json.category;
  });

  await check(3, "P3.08", "Create menu items", async () => {
    const first = await jsonReq(
      "/api/admin/items",
      "POST",
      {
        categoryId: state.category1.id,
        nameKu: "کلاسیک",
        nameEn: "Classic Burger",
        nameAr: "برغر كلاسيك",
        descriptionEn: "Beef burger",
        price: 7500,
      },
      state.cookieA,
    );
    const second = await jsonReq(
      "/api/admin/items",
      "POST",
      {
        categoryId: state.category1.id,
        nameKu: "چیکن",
        nameEn: "Chicken Burger",
        price: 6500,
      },
      state.cookieA,
    );
    assert(first.status === 201 && second.status === 201, `status ${first.status}/${second.status}`);
    state.item1 = first.json.item;
    state.item2 = second.json.item;
  });

  await check(3, "P3.09", "Update item names, descriptions and prices", async () => {
    const res = await jsonReq(
      `/api/admin/items/${state.item1.id}`,
      "PATCH",
      {
        nameEn: "Classic Burger XL",
        descriptionEn: "Updated beef burger",
        descriptionKu: "نوێ",
        price: 8000,
      },
      state.cookieA,
    );
    assert(res.status === 200 && res.json?.item?.price === 8000, `status ${res.status}`);
    const row = await prisma.item.findUnique({ where: { id: state.item1.id } });
    assert(row?.nameEn === "Classic Burger XL" && row.price === 8000, "db item mismatch");
  });

  await check(3, "P3.10", "Hide item and category from public menu", async () => {
    const hideItem = await jsonReq(
      `/api/admin/items/${state.item2.id}`,
      "PATCH",
      { isActive: false },
      state.cookieA,
    );
    const hideCategory = await jsonReq(
      `/api/admin/categories/${state.category2.id}`,
      "PATCH",
      { isActive: false },
      state.cookieA,
    );
    assert(hideItem.status === 200 && hideCategory.status === 200, "hide failed");
    const publicItems = await request(`/api/${slugA}/public/menu-items?categoryId=${state.category1.id}`);
    const ids = (publicItems.json?.items || []).map((item) => item.id);
    assert(publicItems.status === 200 && ids.includes(state.item1.id) && !ids.includes(state.item2.id), "inactive item leaked");
    const bootstrap = await request(`/api/${slugA}/public/menu-bootstrap`);
    const categoryIds = (bootstrap.json?.sections || []).flatMap((section) =>
      (section.categories || []).map((category) => category.id),
    );
    assert(!categoryIds.includes(state.category2.id), "inactive category leaked");
  });

  await check(3, "P3.11", "Reorder sections and items", async () => {
    const sections = await jsonReq(
      "/api/admin/sections/reorder",
      "POST",
      {
        items: [
          { id: state.section2.id, sortOrder: 0 },
          { id: state.section1.id, sortOrder: 1 },
        ],
      },
      state.cookieA,
    );
    const items = await jsonReq(
      "/api/admin/items/reorder",
      "POST",
      {
        items: [
          { id: state.item2.id, sortOrder: 0 },
          { id: state.item1.id, sortOrder: 1 },
        ],
      },
      state.cookieA,
    );
    assert(sections.status === 200 && items.status === 200, "reorder failed");
    const menu = await request("/api/admin/menu", { headers: { cookie: state.cookieA } });
    assert(menu.json.sections[0].id === state.section2.id, "section order mismatch");
  });

  await check(3, "P3.12", "Update branding, theme, UI settings and template", async () => {
    const branding = await jsonReq(
      "/api/admin/branding",
      "PUT",
      { brandColors: { primary: "#112233" } },
      state.cookieA,
    );
    const theme = await jsonReq(
      "/api/admin/theme",
      "PUT",
      { appBg: "#101010", itemNameTextColor: "#ffffff" },
      state.cookieA,
    );
    const ui = await jsonReq(
      "/api/admin/ui-settings",
      "PUT",
      { currency: "USD", itemNameSize: 18 },
      state.cookieA,
    );
    const template = await jsonReq(
      "/api/admin/template",
      "PUT",
      { menuTemplateId: "luxury-editorial" },
      state.cookieA,
    );
    assert(branding.status === 200 && theme.status === 200 && ui.status === 200 && template.status === 200, "look update failed");
    const row = await prisma.restaurant.findUnique({ where: { id: state.restaurantA.id } });
    assert(row?.menuTemplateId === "luxury-editorial", "template not saved");
  });

  await check(3, "P3.13", "Restaurant A cannot read restaurant B bootstrap", async () => {
    const res = await request(`/api/${slugB}/admin/bootstrap`, { headers: { cookie: state.cookieA } });
    assert(res.status === 403, `status ${res.status}`);
  });

  await check(3, "P3.14", "Restaurant A cannot patch restaurant B section", async () => {
    const created = await jsonReq(
      "/api/admin/sections",
      "POST",
      { nameKu: "B", nameEn: "B Section", nameAr: "B" },
      state.cookieB,
    );
    const res = await jsonReq(
      `/api/admin/sections/${created.json.section.id}`,
      "PATCH",
      { nameEn: "Hacked" },
      state.cookieA,
    );
    assert(created.status === 201 && res.status === 404, `status ${res.status}`);
  });

  const logo1 = await jpeg(64, 64, { r: 200, g: 10, b: 10 });
  const logo2 = await jpeg(80, 80, { r: 10, g: 200, b: 10 });
  const footer1 = await jpeg(48, 48, { r: 10, g: 10, b: 200 });
  const footer2 = await jpeg(52, 52, { r: 20, g: 20, b: 180 });
  const welcomeImg = await jpeg(120, 80, { r: 80, g: 80, b: 20 });
  const welcomeImg2 = await jpeg(130, 90, { r: 90, g: 70, b: 20 });
  const menuBg1 = await jpeg(100, 60, { r: 30, g: 30, b: 30 });
  const menuBg2 = await jpeg(110, 70, { r: 40, g: 40, b: 40 });
  const cat1 = await jpeg(70, 70, { r: 120, g: 40, b: 40 });
  const cat2 = await jpeg(72, 72, { r: 140, g: 40, b: 40 });
  const itemImg1 = await jpeg(90, 90, { r: 40, g: 120, b: 40 });
  const itemImg2 = await jpeg(96, 96, { r: 40, g: 140, b: 40 });
  const platform1 = await jpeg(40, 40, { r: 200, g: 200, b: 20 });
  const platform2 = await jpeg(44, 44, { r: 180, g: 180, b: 20 });
  const wide = await jpeg(2400, 200, { r: 12, g: 34, b: 56 });

  async function saveAndVerifyScope(config) {
    const uploaded = await uploadFile(config.cookie, config.scope, config.file, config.fileName, config.mime, {
      itemId: config.itemId,
    });
    assert(uploaded.status === 200, `upload status ${uploaded.status} ${uploaded.json?.error || ""}`);
    assert(uploaded.json?.key && uploaded.json?.publicUrl, "missing key/url");
    if (config.scope === "platformFooterLogo") {
      assert(uploaded.json.key.startsWith("platform/footer-logo/"), "platform key prefix");
    } else {
      assert(uploaded.json.key.startsWith(`restaurants/${state.restaurantA.id}/${config.scope}/`), "tenant key prefix");
    }
    assert(await objectExists(client, env.R2_BUCKET_NAME, uploaded.json.key), "object missing in R2");
    const publicRes = await fetch(uploaded.json.publicUrl);
    assert(publicRes.status === 200, `public url status ${publicRes.status}`);
    const publicBytes = Buffer.from(await publicRes.arrayBuffer());
    assert(publicBytes.length > 0, "empty public object");
    const saved = await config.save(uploaded.json);
    assert(saved.status === 200, `save status ${saved.status} ${saved.json?.error || ""}`);
    await config.verifyDb(uploaded.json);
    await config.verifyPublic(uploaded.json);
    state.mediaKeys.push(uploaded.json.key);
    return uploaded.json;
  }

  await check(4, "P4.01", "Restaurant logo upload, save, public URL and DB", async () => {
    await saveAndVerifyScope({
      cookie: state.cookieA,
      scope: "logo",
      file: logo1,
      fileName: "e2e-logo.jpg",
      mime: "image/jpeg",
      save: (stored) =>
        jsonReq("/api/admin/settings", "PUT", { logoR2Key: stored.key, logoR2Url: stored.publicUrl }, state.cookieA),
      verifyDb: async (stored) => {
        const row = await prisma.restaurant.findUnique({ where: { id: state.restaurantA.id } });
        assert(row?.logoR2Key === stored.key && row.logoR2Url === stored.publicUrl, "logo db mismatch");
      },
      verifyPublic: async (stored) => {
        const res = await request(`/api/restaurant/${slugA}`);
        assert(res.json?.logoR2Url === stored.publicUrl, "public restaurant logo mismatch");
      },
    });
  });

  await check(4, "P4.02", "Restaurant logo replacement deletes previous object", async () => {
    const previous = (await prisma.restaurant.findUnique({ where: { id: state.restaurantA.id } })).logoR2Key;
    const uploaded = await uploadFile(state.cookieA, "logo", logo2, "e2e-logo-2.jpg", "image/jpeg");
    assert(uploaded.status === 200, `upload ${uploaded.status}`);
    const saved = await jsonReq(
      "/api/admin/settings",
      "PUT",
      { logoR2Key: uploaded.json.key, logoR2Url: uploaded.json.publicUrl },
      state.cookieA,
    );
    assert(saved.status === 200, `save ${saved.status}`);
    assert(!(await objectExists(client, env.R2_BUCKET_NAME, previous)), "old logo still in R2");
    assert(await objectExists(client, env.R2_BUCKET_NAME, uploaded.json.key), "new logo missing");
  });

  await check(4, "P4.03", "Restaurant logo deletion clears DB and R2", async () => {
    const current = (await prisma.restaurant.findUnique({ where: { id: state.restaurantA.id } })).logoR2Key;
    const saved = await jsonReq("/api/admin/settings", "PUT", { logoR2Key: null, logoR2Url: null }, state.cookieA);
    assert(saved.status === 200, `save ${saved.status}`);
    const row = await prisma.restaurant.findUnique({ where: { id: state.restaurantA.id } });
    assert(row.logoR2Key == null && row.logoR2Url == null, "logo not cleared");
    assert(!(await objectExists(client, env.R2_BUCKET_NAME, current)), "deleted logo still in R2");
    const restored = await uploadFile(state.cookieA, "logo", logo1, "e2e-logo-final.jpg", "image/jpeg");
    await jsonReq(
      "/api/admin/settings",
      "PUT",
      { logoR2Key: restored.json.key, logoR2Url: restored.json.publicUrl },
      state.cookieA,
    );
  });

  await check(4, "P4.04", "Restaurant footer logo upload and save", async () => {
    await saveAndVerifyScope({
      cookie: state.cookieA,
      scope: "footerLogo",
      file: footer1,
      fileName: "e2e-footer.jpg",
      mime: "image/jpeg",
      save: (stored) =>
        jsonReq(
          "/api/admin/settings",
          "PUT",
          { footerLogoR2Key: stored.key, footerLogoR2Url: stored.publicUrl },
          state.cookieA,
        ),
      verifyDb: async (stored) => {
        const row = await prisma.restaurant.findUnique({ where: { id: state.restaurantA.id } });
        assert(row?.footerLogoR2Key === stored.key, "footer db mismatch");
      },
      verifyPublic: async (stored) => {
        const res = await request(`/data/restaurant?slug=${slugA}`);
        assert(res.json?.footerLogoR2Url === stored.publicUrl, "public footer mismatch");
      },
    });
  });

  await check(4, "P4.05", "Restaurant footer logo replacement", async () => {
    const previous = (await prisma.restaurant.findUnique({ where: { id: state.restaurantA.id } })).footerLogoR2Key;
    const uploaded = await uploadFile(state.cookieA, "footerLogo", footer2, "e2e-footer-2.jpg", "image/jpeg");
    const saved = await jsonReq(
      "/api/admin/settings",
      "PUT",
      { footerLogoR2Key: uploaded.json.key, footerLogoR2Url: uploaded.json.publicUrl },
      state.cookieA,
    );
    assert(uploaded.status === 200 && saved.status === 200, "footer replace failed");
    assert(!(await objectExists(client, env.R2_BUCKET_NAME, previous)), "old footer still in R2");
  });

  await check(4, "P4.06", "Platform footer logo upload, save and public API", async () => {
    await saveAndVerifyScope({
      cookie: state.superCookie,
      scope: "platformFooterLogo",
      file: platform1,
      fileName: "e2e-platform.jpg",
      mime: "image/jpeg",
      save: (stored) =>
        jsonReq(
          "/api/super-admin/platform-settings",
          "PUT",
          { footerLogoR2Key: stored.key, footerLogoR2Url: stored.publicUrl },
          state.superCookie,
        ),
      verifyDb: async (stored) => {
        const row = await prisma.platformSettings.findUnique({ where: { id: "platform-1" } });
        assert(row?.footerLogoR2Key === stored.key, "platform db mismatch");
      },
      verifyPublic: async (stored) => {
        const res = await request("/api/platform-settings");
        assert(res.json?.footerLogoR2Url === stored.publicUrl, "public platform mismatch");
      },
    });
  });

  await check(4, "P4.07", "Platform footer logo replacement", async () => {
    const previous = (await prisma.platformSettings.findUnique({ where: { id: "platform-1" } })).footerLogoR2Key;
    const uploaded = await uploadFile(state.superCookie, "platformFooterLogo", platform2, "e2e-platform-2.jpg", "image/jpeg");
    const saved = await jsonReq(
      "/api/super-admin/platform-settings",
      "PUT",
      { footerLogoR2Key: uploaded.json.key, footerLogoR2Url: uploaded.json.publicUrl },
      state.superCookie,
    );
    assert(uploaded.status === 200 && saved.status === 200, "platform replace failed");
    if (previous && previous !== state.originalPlatform?.footerLogoR2Key) {
      assert(!(await objectExists(client, env.R2_BUCKET_NAME, previous)), "old platform logo still in R2");
    }
  });

  await check(4, "P4.08", "Category image upload and save", async () => {
    await saveAndVerifyScope({
      cookie: state.cookieA,
      scope: "categoryImage",
      file: cat1,
      fileName: "e2e-cat.jpg",
      mime: "image/jpeg",
      save: (stored) =>
        jsonReq(
          `/api/admin/categories/${state.category1.id}`,
          "PATCH",
          { imageR2Key: stored.key, imageR2Url: stored.publicUrl },
          state.cookieA,
        ),
      verifyDb: async (stored) => {
        const row = await prisma.category.findUnique({ where: { id: state.category1.id } });
        assert(row?.imageR2Key === stored.key, "category db mismatch");
      },
      verifyPublic: async (stored) => {
        const res = await request(`/data/menu?slug=${slugA}`);
        const category = (res.json?.sections || [])
          .flatMap((section) => section.categories || [])
          .find((item) => item.id === state.category1.id);
        assert(category?.imageR2Url === stored.publicUrl, "public category image mismatch");
      },
    });
  });

  await check(4, "P4.09", "Category image replacement and deletion", async () => {
    const previous = (await prisma.category.findUnique({ where: { id: state.category1.id } })).imageR2Key;
    const uploaded = await uploadFile(state.cookieA, "categoryImage", cat2, "e2e-cat-2.jpg", "image/jpeg");
    const saved = await jsonReq(
      `/api/admin/categories/${state.category1.id}`,
      "PATCH",
      { imageR2Key: uploaded.json.key, imageR2Url: uploaded.json.publicUrl },
      state.cookieA,
    );
    assert(uploaded.status === 200 && saved.status === 200, "category replace failed");
    assert(!(await objectExists(client, env.R2_BUCKET_NAME, previous)), "old category image still in R2");
    const cleared = await jsonReq(
      `/api/admin/categories/${state.category1.id}`,
      "PATCH",
      { imageR2Key: null, imageR2Url: null },
      state.cookieA,
    );
    assert(cleared.status === 200, `clear ${cleared.status}`);
    assert(!(await objectExists(client, env.R2_BUCKET_NAME, uploaded.json.key)), "cleared category image still in R2");
    const restored = await uploadFile(state.cookieA, "categoryImage", cat1, "e2e-cat-final.jpg", "image/jpeg");
    await jsonReq(
      `/api/admin/categories/${state.category1.id}`,
      "PATCH",
      { imageR2Key: restored.json.key, imageR2Url: restored.json.publicUrl },
      state.cookieA,
    );
  });

  await check(4, "P4.10", "Menu item image upload and save", async () => {
    await saveAndVerifyScope({
      cookie: state.cookieA,
      scope: "itemImage",
      file: itemImg1,
      fileName: "e2e-item.jpg",
      mime: "image/jpeg",
      itemId: state.item1.id,
      save: (stored) =>
        jsonReq(
          `/api/admin/items/${state.item1.id}`,
          "PATCH",
          { imageR2Key: stored.key, imageR2Url: stored.publicUrl },
          state.cookieA,
        ),
      verifyDb: async (stored) => {
        const row = await prisma.item.findUnique({ where: { id: state.item1.id } });
        assert(row?.imageR2Key === stored.key, "item db mismatch");
      },
      verifyPublic: async (stored) => {
        const res = await request(`/api/${slugA}/public/menu-items?categoryId=${state.category1.id}`);
        const item = (res.json?.items || []).find((entry) => entry.id === state.item1.id);
        assert(item?.imageR2Url === stored.publicUrl, "public item image mismatch");
      },
    });
  });

  await check(4, "P4.11", "Menu item image replacement and item deletion cleanup", async () => {
    const previous = (await prisma.item.findUnique({ where: { id: state.item1.id } })).imageR2Key;
    const uploaded = await uploadFile(state.cookieA, "itemImage", itemImg2, "e2e-item-2.jpg", "image/jpeg", {
      itemId: state.item1.id,
    });
    const saved = await jsonReq(
      `/api/admin/items/${state.item1.id}`,
      "PATCH",
      { imageR2Key: uploaded.json.key, imageR2Url: uploaded.json.publicUrl },
      state.cookieA,
    );
    assert(uploaded.status === 200 && saved.status === 200, "item replace failed");
    assert(!(await objectExists(client, env.R2_BUCKET_NAME, previous)), "old item image still in R2");
  });

  await check(4, "P4.12", "Welcome background image upload and save", async () => {
    await saveAndVerifyScope({
      cookie: state.cookieA,
      scope: "welcomeBg",
      file: welcomeImg,
      fileName: "e2e-welcome.jpg",
      mime: "image/jpeg",
      save: (stored) =>
        jsonReq(
          "/api/admin/settings",
          "PUT",
          {
            welcomeBgR2Key: stored.key,
            welcomeBgR2Url: stored.publicUrl,
            welcomeBgMimeType: "image/jpeg",
          },
          state.cookieA,
        ),
      verifyDb: async (stored) => {
        const row = await prisma.restaurant.findUnique({ where: { id: state.restaurantA.id } });
        assert(row?.welcomeBgR2Key === stored.key, "welcome db mismatch");
      },
      verifyPublic: async (stored) => {
        const res = await request(`/api/${slugA}/public/menu-bootstrap`);
        assert(res.json?.restaurant?.welcomeBgR2Url === stored.publicUrl, "public welcome mismatch");
      },
    });
  });

  await check(4, "P4.13", "Welcome background MP4 upload and save", async () => {
    const uploaded = await uploadFile(state.cookieA, "welcomeBg", mp4(), "e2e-welcome.mp4", "video/mp4");
    assert(uploaded.status === 200, `upload ${uploaded.status} ${uploaded.json?.error || ""}`);
    assert(await objectExists(client, env.R2_BUCKET_NAME, uploaded.json.key), "mp4 missing in R2");
    const publicRes = await fetch(uploaded.json.publicUrl);
    assert(publicRes.status === 200, `public mp4 ${publicRes.status}`);
    const saved = await jsonReq(
      "/api/admin/settings",
      "PUT",
      {
        welcomeBgR2Key: uploaded.json.key,
        welcomeBgR2Url: uploaded.json.publicUrl,
        welcomeBgMimeType: "video/mp4",
      },
      state.cookieA,
    );
    assert(saved.status === 200, `save ${saved.status}`);
    const row = await prisma.restaurant.findUnique({ where: { id: state.restaurantA.id } });
    assert(row?.welcomeBgR2Key === uploaded.json.key && row.welcomeBgMimeType === "video/mp4", "mp4 db mismatch");
  });

  await check(4, "P4.14", "Welcome background replacement restores image", async () => {
    const previous = (await prisma.restaurant.findUnique({ where: { id: state.restaurantA.id } })).welcomeBgR2Key;
    const uploaded = await uploadFile(state.cookieA, "welcomeBg", welcomeImg2, "e2e-welcome-2.jpg", "image/jpeg");
    const saved = await jsonReq(
      "/api/admin/settings",
      "PUT",
      {
        welcomeBgR2Key: uploaded.json.key,
        welcomeBgR2Url: uploaded.json.publicUrl,
        welcomeBgMimeType: "image/jpeg",
      },
      state.cookieA,
    );
    assert(uploaded.status === 200 && saved.status === 200, "welcome replace failed");
    assert(!(await objectExists(client, env.R2_BUCKET_NAME, previous)), "old welcome object still in R2");
  });

  await check(4, "P4.15", "Menu background image upload and save", async () => {
    await saveAndVerifyScope({
      cookie: state.cookieA,
      scope: "menuBg",
      file: menuBg1,
      fileName: "e2e-menubg.jpg",
      mime: "image/jpeg",
      save: (stored) =>
        jsonReq(
          "/api/admin/theme",
          "PUT",
          { menuBackgroundR2Key: stored.key, menuBackgroundR2Url: stored.publicUrl },
          state.cookieA,
        ),
      verifyDb: async (stored) => {
        const row = await prisma.theme.findUnique({ where: { restaurantId: state.restaurantA.id } });
        assert(row?.menuBackgroundR2Key === stored.key, "menu bg db mismatch");
      },
      verifyPublic: async (stored) => {
        const res = await request(`/api/theme?slug=${slugA}`);
        assert(res.json?.theme?.menuBackgroundR2Url === stored.publicUrl, "public theme bg mismatch");
      },
    });
  });

  await check(4, "P4.16", "Menu background replacement", async () => {
    const previous = (await prisma.theme.findUnique({ where: { restaurantId: state.restaurantA.id } }))
      .menuBackgroundR2Key;
    const uploaded = await uploadFile(state.cookieA, "menuBg", menuBg2, "e2e-menubg-2.jpg", "image/jpeg");
    const saved = await jsonReq(
      "/api/admin/theme",
      "PUT",
      { menuBackgroundR2Key: uploaded.json.key, menuBackgroundR2Url: uploaded.json.publicUrl },
      state.cookieA,
    );
    assert(uploaded.status === 200 && saved.status === 200, "menu bg replace failed");
    assert(!(await objectExists(client, env.R2_BUCKET_NAME, previous)), "old menu bg still in R2");
  });

  await check(4, "P4.17", "Image optimization reduces oversized dimensions", async () => {
    const uploaded = await uploadFile(state.cookieA, "itemImage", wide, "e2e-wide.jpg", "image/jpeg");
    assert(uploaded.status === 200, `upload ${uploaded.status}`);
    assert(uploaded.json.optimizedSize < uploaded.json.originalSize, "image was not optimized");
    const publicRes = await fetch(uploaded.json.publicUrl);
    const bytes = Buffer.from(await publicRes.arrayBuffer());
    const meta = await sharp(bytes).metadata();
    assert((meta.width || 0) <= 1920, `width ${meta.width}`);
  });

  await check(4, "P4.18", "Presigned upload can be saved after object verification", async () => {
    const png = await sharp({
      create: { width: 32, height: 32, channels: 3, background: { r: 1, g: 2, b: 3 } },
    })
      .png()
      .toBuffer();
    const signed = await jsonReq(
      "/api/r2/presign",
      "POST",
      { scope: "itemImage", fileName: "e2e-presign.png", contentType: "image/png", itemId: state.item1.id },
      state.cookieA,
    );
    assert(signed.status === 200 && signed.json?.uploadUrl, `presign ${signed.status}`);
    const put = await fetch(signed.json.uploadUrl, {
      method: "PUT",
      headers: { "Content-Type": "image/png" },
      body: png,
    });
    assert(put.status === 200 || put.status === 204, `presigned put ${put.status}`);
    assert(await objectExists(client, env.R2_BUCKET_NAME, signed.json.key), "presigned object missing");
    const saved = await jsonReq(
      `/api/admin/items/${state.item1.id}`,
      "PATCH",
      { imageR2Key: signed.json.key, imageR2Url: signed.json.publicUrl },
      state.cookieA,
    );
    assert(saved.status === 200, `save ${saved.status} ${saved.json?.error || ""}`);
  });

  await check(4, "P4.19", "Legacy Media upload and public asset serving", async () => {
    const form = new FormData();
    form.set("file", new Blob([logo1], { type: "image/jpeg" }), "legacy.jpg");
    const uploaded = await request("/api/media/upload", {
      method: "POST",
      headers: { cookie: state.cookieA },
      body: form,
    });
    assert(uploaded.status === 201 && uploaded.json?.id, `upload ${uploaded.status}`);
    const saved = await jsonReq(
      `/api/admin/items/${state.item1.id}`,
      "PATCH",
      { imageMediaId: uploaded.json.id },
      state.cookieA,
    );
    assert(saved.status === 200, `save ${saved.status}`);
    const asset = await request(`/assets/${uploaded.json.id}`);
    const apiMedia = await request(`/api/media/${uploaded.json.id}`);
    const ranged = await request(`/assets/${uploaded.json.id}`, { headers: { Range: "bytes=0-3" } });
    assert(asset.status === 200 && apiMedia.status === 200, "legacy media not served");
    assert(ranged.status === 206, `range status ${ranged.status}`);
    assert((ranged.headers.get("content-range") || "").startsWith("bytes 0-3/"), "missing content-range");
    const row = await prisma.item.findUnique({ where: { id: state.item1.id } });
    assert(row?.imageMediaId === uploaded.json.id, "legacy media id not saved");
  });

  await check(5, "P5.01", "Public restaurant welcome payload", async () => {
    const a = await request(`/api/restaurant/${slugA}`);
    const b = await request(`/data/restaurant?slug=${slugA}`);
    assert(a.status === 200 && b.status === 200, "welcome status");
    assert(a.json.slug === slugA && a.json.theme && a.json.uiSettings && a.json.media, "welcome shape");
    assert(b.json.slug === slugA, "data restaurant slug");
  });

  await check(5, "P5.02", "Public menu bootstrap structure", async () => {
    const res = await request(`/api/${slugA}/public/menu-bootstrap`);
    assert(res.status === 200, `status ${res.status}`);
    assert(res.json.restaurant && res.json.theme && Array.isArray(res.json.sections) && res.json.uiSettings && res.json.platform, "bootstrap shape");
    assert(res.json.sections[0].id === state.section2.id, "bootstrap sort");
  });

  await check(5, "P5.03", "Public full menu tree", async () => {
    const res = await request(`/data/menu?slug=${slugA}`);
    assert(res.status === 200 && Array.isArray(res.json.sections), `status ${res.status}`);
    const items = res.json.sections.flatMap((section) => section.categories || []).flatMap((category) => category.items || []);
    assert(items.some((item) => item.id === state.item1.id), "active item missing");
    assert(!items.some((item) => item.id === state.item2.id), "inactive item present");
  });

  await check(5, "P5.04", "Public menu items by category and section", async () => {
    const byCategory = await request(`/api/${slugA}/public/menu-items?categoryId=${state.category1.id}`);
    const bySection = await request(`/api/${slugA}/public/menu-items?sectionId=${state.section1.id}`);
    const both = await request(`/api/${slugA}/public/menu-items?categoryId=${state.category1.id}&sectionId=${state.section1.id}`);
    const none = await request(`/api/${slugA}/public/menu-items`);
    assert(byCategory.status === 200 && bySection.status === 200, "items status");
    assert(both.status === 400 && none.status === 400, "items validation");
    assert(byCategory.json.items.every((item) => item.isActive), "inactive item in public list");
  });

  await check(5, "P5.05", "Public theme and UI settings", async () => {
    const theme = await request(`/api/theme?slug=${slugA}`);
    const dataTheme = await request(`/data/theme?slug=${slugA}`);
    const ui = await request(`/api/ui-settings?slug=${slugA}`);
    assert(theme.status === 200 && dataTheme.status === 200 && ui.status === 200, "theme/ui status");
    assert(theme.json.theme.appBg === "#101010", "theme value");
    assert(ui.json.currency === "USD" && ui.json.itemNameSize === 18, "ui value");
  });

  await check(5, "P5.06", "Public platform settings", async () => {
    const res = await request("/api/platform-settings");
    assert(res.status === 200 && "footerLogoR2Url" in res.json, `status ${res.status}`);
  });

  await check(5, "P5.07", "Customer feedback create and admin list", async () => {
    const created = await jsonReq("/api/feedback", "POST", {
      restaurantSlug: slugA,
      staffRating: 5,
      serviceRating: 4,
      hygieneRating: 5,
      comment: "e2e-feedback",
    });
    assert(created.status === 201 && created.json?.id, `status ${created.status}`);
    const listed = await request("/api/admin/feedback", { headers: { cookie: state.cookieA } });
    assert(listed.status === 200 && listed.json.feedback.some((row) => row.comment === "e2e-feedback"), "admin feedback missing");
    const invalid = await jsonReq("/api/feedback", "POST", {
      restaurantSlug: slugA,
      staffRating: 9,
      serviceRating: 4,
      hygieneRating: 5,
    });
    assert(invalid.status === 400, `invalid rating ${invalid.status}`);
  });

  await check(5, "P5.08", "Analytics view increments", async () => {
    const res = await jsonReq("/api/analytics/view", "POST", { slug: slugA, page: "welcome" });
    assert(res.status === 200 && res.json.count >= 1, `status ${res.status}`);
  });

  await check(5, "P5.09", "Public missing restaurant returns 404", async () => {
    const res = await request("/api/does-not-exist-e2e/public/menu-bootstrap");
    assert(res.status === 404, `status ${res.status}`);
  });

  await check(5, "P5.10", "Advanced options public payload", async () => {
    const group = await jsonReq(
      `/api/admin/items/${state.item1.id}/advanced-options/groups`,
      "POST",
      { nameKu: "قەبارە", nameEn: "Size", nameAr: "الحجم" },
      state.cookieA,
    );
    assert(group.status === 201, `group ${group.status}`);
    const option = await jsonReq(
      `/api/admin/advanced-option-groups/${group.json.group.id}/options`,
      "POST",
      { nameKu: "گەورە", nameEn: "Large", nameAr: "كبير", priceAdjustment: 1000 },
      state.cookieA,
    );
    assert(option.status === 201, `option ${option.status}`);
    const pub = await request(`/api/${slugA}/public/items/${state.item1.id}/advanced-options`);
    assert(pub.status === 200 && pub.json.groups.length >= 1, `public advanced ${pub.status}`);
  });

  await check(6, "P6.01", "Unauthenticated admin settings rejected", async () => {
    const res = await request("/api/admin/settings");
    assert(res.status === 401, `status ${res.status}`);
  });

  await check(6, "P6.02", "Invalid session cookie rejected", async () => {
    const res = await request("/api/admin/check-session", {
      headers: { cookie: "admin_session=tampered.value" },
    });
    assert(res.status === 401, `status ${res.status}`);
  });

  await check(6, "P6.03", "Expired admin session rejected", async () => {
    const payload = JSON.stringify({
      restaurantId: state.restaurantA.id,
      adminUserId: "expired-admin",
      issuedAt: Date.now() - 3_600_000 - 5_000,
    });
    const cookie = `admin_session=${encodeSigned(payload, env.SESSION_SECRET)}`;
    const res = await request("/api/admin/check-session", { headers: { cookie } });
    assert(res.status === 401, `status ${res.status}`);
  });

  await check(6, "P6.04", "Cross-restaurant R2 reference rejected", async () => {
    const uploaded = await uploadFile(state.cookieA, "logo", logo1, "e2e-cross.jpg", "image/jpeg");
    const stolen = await jsonReq(
      "/api/admin/settings",
      "PUT",
      { logoR2Key: uploaded.json.key, logoR2Url: uploaded.json.publicUrl },
      state.cookieB,
    );
    assert(uploaded.status === 200 && stolen.status === 403, `status ${stolen.status}`);
  });

  await check(6, "P6.05", "Invalid R2 object reference rejected", async () => {
    const res = await jsonReq(
      "/api/admin/settings",
      "PUT",
      { logoR2Key: "not-a-valid-key", logoR2Url: "https://example.invalid/x" },
      state.cookieA,
    );
    assert(res.status === 400 || res.status === 403, `status ${res.status}`);
  });

  await check(6, "P6.06", "Missing R2 object rejected on save", async () => {
    const res = await jsonReq(
      "/api/admin/settings",
      "PUT",
      { logoR2Key: `restaurants/${state.restaurantA.id}/logo/missing-e2e.jpg` },
      state.cookieA,
    );
    assert(res.status === 400, `status ${res.status}`);
  });

  await check(6, "P6.07", "Unsupported file type rejected", async () => {
    const res = await uploadFile(state.cookieA, "logo", Buffer.from("GIF89a"), "logo.gif", "image/gif");
    assert(res.status === 400, `status ${res.status}`);
  });

  await check(6, "P6.08", "Invalid file content rejected", async () => {
    const res = await uploadFile(state.cookieA, "logo", logo1, "logo.png", "image/png");
    assert(res.status === 400, `status ${res.status}`);
  });

  await check(6, "P6.09", "Oversized image rejected", async () => {
    const huge = Buffer.concat([logo1, Buffer.alloc(8 * 1024 * 1024)]);
    const res = await uploadFile(state.cookieA, "logo", huge, "huge.jpg", "image/jpeg");
    assert(res.status === 400, `status ${res.status}`);
  });

  await check(6, "P6.10", "Reserved public slug returns 404", async () => {
    const res = await request("/api/admin/public/menu-bootstrap");
    assert(res.status === 404, `status ${res.status}`);
  });

  await check(6, "P6.11", "Debug endpoint disabled by default", async () => {
    const res = await request("/api/debug/db");
    assert(res.status === 404, `status ${res.status}`);
  });

  await check(6, "P6.12", "Admin logout clears session", async () => {
    const logout = await request("/api/admin/logout", {
      method: "POST",
      headers: { cookie: state.cookieA },
    });
    const checkSession = await request("/api/admin/check-session");
    assert(logout.status === 200, `logout ${logout.status}`);
    assert(checkSession.status === 401, `session after logout ${checkSession.status}`);
    const again = await jsonReq("/api/admin/login", "POST", { pin: "1234", slug: slugA });
    state.cookieA = cookieHeader(again.response);
    assert(again.status === 200, "relogin failed");
  });

  record(6, "P6.13", "Simulated database outage handling", "blocked", "Live Neon outage was not induced");
  record(6, "P6.14", "Simulated R2 outage handling", "blocked", "Live R2 outage was not induced");

  await cleanup(env, state, client, slugA, slugB);
  fs.writeFileSync("scripts/e2e-results.json", JSON.stringify({ results }, null, 2));
}

async function cleanup(env, state, client, slugA, slugB) {
  try {
    if (state.superCookie && state.originalPlatform) {
      await jsonReq(
        "/api/super-admin/platform-settings",
        "PUT",
        state.originalPlatform,
        state.superCookie,
      );
    }
  } catch {
    record(7, "CLEAN.01", "Restore platform settings", "failed", "restore failed");
  }

  for (const slug of [slugA, slugB]) {
    try {
      if (!state.superCookie) continue;
      const deleted = await request(`/api/super-admin/restaurants/${slug}`, {
        method: "DELETE",
        headers: { cookie: state.superCookie },
      });
      record(7, `CLEAN.${slug}`, `Delete test restaurant ${slug}`, deleted.status === 200 ? "passed" : "failed", `status ${deleted.status}`);
    } catch (error) {
      record(7, `CLEAN.${slug}`, `Delete test restaurant ${slug}`, "failed", error instanceof Error ? error.message : "unknown");
    }
  }

  try {
    const current = await prisma.platformSettings.findUnique({ where: { id: "platform-1" } });
    if (
      current?.footerLogoR2Key &&
      current.footerLogoR2Key !== state.originalPlatform?.footerLogoR2Key &&
      current.footerLogoR2Key.startsWith("platform/footer-logo/")
    ) {
      await client.send(
        new DeleteObjectCommand({ Bucket: env.R2_BUCKET_NAME, Key: current.footerLogoR2Key }),
      );
    }
    if (state.originalPlatform) {
      await prisma.platformSettings.update({
        where: { id: "platform-1" },
        data: state.originalPlatform,
      });
    }
  } catch {
    record(7, "CLEAN.02", "Restore platform R2 object", "failed", "platform cleanup failed");
  }
}

main()
  .catch((error) => {
    record(7, "E2E.FATAL", "E2E runner", "failed", error instanceof Error ? error.message : "unknown");
    fs.writeFileSync("scripts/e2e-results.json", JSON.stringify({ results }, null, 2));
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
