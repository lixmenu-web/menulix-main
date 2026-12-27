import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  detectFileKind,
  validateDeclaredUpload,
  validateFileContent,
} from "../lib/images";
import {
  getR2Endpoint,
  getR2PublicBaseUrl,
  isPlatformFooterKey,
  isRestaurantOwnedKey,
  publicUrlForKey,
} from "../lib/r2";
import { consumeLoginAttempt, consumeUploadAttempt, resetLoginAttempts } from "../lib/rate-limit";
import { isPin4, safeEqual } from "../lib/auth";
import { validateSlug } from "@menulix/shared";

const jpeg = Buffer.from([0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10]);
const png = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
const webp = Buffer.concat([Buffer.from("RIFF"), Buffer.from([0, 0, 0, 0]), Buffer.from("WEBP")]);
const mp4 = Buffer.concat([Buffer.from([0, 0, 0, 24]), Buffer.from("ftyp"), Buffer.from("isom")]);

describe("upload content validation", () => {
  it("detects allowed magic bytes", () => {
    assert.equal(detectFileKind(jpeg), "image/jpeg");
    assert.equal(detectFileKind(png), "image/png");
    assert.equal(detectFileKind(webp), "image/webp");
    assert.equal(detectFileKind(mp4), "video/mp4");
    assert.equal(detectFileKind(Buffer.from("not-a-file")), null);
  });

  it("rejects mismatched extensions and MIME types", () => {
    assert.equal(validateDeclaredUpload("logo.png", "image/png", "logo"), null);
    assert.ok(validateDeclaredUpload("logo.exe", "image/png", "logo"));
    assert.ok(validateDeclaredUpload("clip.mp4", "video/mp4", "logo"));
    assert.equal(validateDeclaredUpload("clip.mp4", "video/mp4", "welcomeBg"), null);
  });

  it("rejects content that does not match the declared MIME type", () => {
    const result = validateFileContent({
      buffer: png,
      fileName: "logo.jpg",
      declaredMime: "image/jpeg",
      scope: "logo",
    });
    assert.ok("error" in result);
  });
});

describe("R2 env aliases and tenant keys", () => {
  it("prefers R2_PUBLIC_BASE_URL and falls back to R2_PUBLIC_URL", () => {
    const previousBase = process.env.R2_PUBLIC_BASE_URL;
    const previousAlias = process.env.R2_PUBLIC_URL;
    process.env.R2_PUBLIC_BASE_URL = "https://cdn.example/base";
    process.env.R2_PUBLIC_URL = "https://cdn.example/alias";
    assert.equal(getR2PublicBaseUrl(), "https://cdn.example/base");
    process.env.R2_PUBLIC_BASE_URL = "";
    assert.equal(getR2PublicBaseUrl(), "https://cdn.example/alias");
    process.env.R2_PUBLIC_BASE_URL = previousBase;
    process.env.R2_PUBLIC_URL = previousAlias;
  });

  it("derives the R2 endpoint from the account id when needed", () => {
    const previousEndpoint = process.env.R2_ENDPOINT;
    const previousAccount = process.env.R2_ACCOUNT_ID;
    process.env.R2_ENDPOINT = "";
    process.env.R2_ACCOUNT_ID = "abc123";
    assert.equal(getR2Endpoint(), "https://abc123.r2.cloudflarestorage.com");
    process.env.R2_ENDPOINT = previousEndpoint;
    process.env.R2_ACCOUNT_ID = previousAccount;
  });

  it("keeps restaurant object keys tenant-scoped", () => {
    process.env.R2_PUBLIC_BASE_URL = process.env.R2_PUBLIC_BASE_URL || "https://cdn.example";
    assert.equal(isRestaurantOwnedKey("restaurants/rest_1/logo/file.png", "rest_1"), true);
    assert.equal(isRestaurantOwnedKey("restaurants/rest_2/logo/file.png", "rest_1"), false);
    assert.equal(isRestaurantOwnedKey("restaurants/rest_1/../secret", "rest_1"), false);
    assert.equal(isPlatformFooterKey("platform/footer-logo/file.png"), true);
    assert.equal(publicUrlForKey("restaurants/rest_1/logo/file.png").endsWith("/restaurants/rest_1/logo/file.png"), true);
  });
});

describe("auth helpers", () => {
  it("accepts only 4 digit PINs", () => {
    assert.equal(isPin4("1234"), true);
    assert.equal(isPin4("123"), false);
    assert.equal(isPin4("12345"), false);
  });

  it("compares secrets without leaking length through early return of content", () => {
    assert.equal(safeEqual("abcd", "abcd"), true);
    assert.equal(safeEqual("abcd", "abce"), false);
    assert.equal(safeEqual("abcd", "abc"), false);
  });

  it("locks login after repeated failures", () => {
    resetLoginAttempts("test-login", "1.1.1.1");
    for (let i = 0; i < 5; i += 1) {
      assert.equal(consumeLoginAttempt("test-login", "1.1.1.1").allowed, true);
    }
    assert.equal(consumeLoginAttempt("test-login", "1.1.1.1").allowed, false);
  });

  it("rate limits uploads", () => {
    const ip = `upload-${Date.now()}`;
    let last = consumeUploadAttempt(ip);
    for (let i = 1; i < 30; i += 1) last = consumeUploadAttempt(ip);
    assert.equal(last.allowed, true);
    assert.equal(consumeUploadAttempt(ip).allowed, false);
  });
});

describe("slug rules", () => {
  it("rejects reserved and invalid slugs", () => {
    assert.equal(validateSlug("demo-cafe"), null);
    assert.ok(validateSlug("admin"));
    assert.ok(validateSlug("-bad"));
    assert.ok(validateSlug("bad--slug"));
  });
});
