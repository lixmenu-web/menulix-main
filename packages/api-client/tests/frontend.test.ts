import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { MenulixApiError } from "../src/errors";
import { resolveMediaUrl, validateSelectedFile } from "../src/media";

describe("frontend media helpers", () => {
  it("resolves public media URLs with the documented fallback order", () => {
    assert.equal(resolveMediaUrl({ r2Url: "https://cdn.example/logo.png", mediaId: "m1" }), "https://cdn.example/logo.png");
    assert.equal(resolveMediaUrl({ mediaId: "m1" }), "/assets/m1");
    assert.equal(resolveMediaUrl({}), null);
  });

  it("rejects unsupported files before upload", () => {
    const gif = new File(["GIF89a"], "logo.gif", { type: "image/gif" });
    assert.ok(validateSelectedFile({ file: gif, scope: "logo" }));
    const video = new File(["video"], "clip.mp4", { type: "video/mp4" });
    assert.ok(validateSelectedFile({ file: video, scope: "logo" }));
    assert.equal(validateSelectedFile({ file: video, scope: "welcomeBg" }), null);
  });
});

describe("frontend API errors", () => {
  it("detects expired sessions", () => {
    const error = new MenulixApiError("SESSION_EXPIRED", 401);
    assert.equal(error.isSessionExpired, true);
    assert.equal(error.isUnauthorized, true);
  });
});
