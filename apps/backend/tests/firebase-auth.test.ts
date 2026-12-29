import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { requireAdminSession, requireFirebaseUser } from "../lib/auth";
import { extractBearerToken } from "../lib/firebase-admin";

describe("extractBearerToken", () => {
  it("parses valid Bearer tokens and rejects invalid headers", () => {
    assert.equal(extractBearerToken("Bearer abc.def.ghi"), "abc.def.ghi");
    assert.equal(extractBearerToken("bearer token123"), "token123");
    assert.equal(extractBearerToken(null), null);
    assert.equal(extractBearerToken("Basic abc123"), null);
    assert.equal(extractBearerToken("Bearer "), null);
  });
});

describe("requireAdminSession (Firebase ID token + DB authorization)", () => {
  const validUser = {
    uid: "fb-uid-1",
    email: "admin@menulix.app",
    emailVerified: true,
    name: "Test Admin",
  };

  const validAdmin = {
    id: "admin-1",
    restaurantId: "rest-1",
    isActive: true,
    restaurant: { id: "rest-1", slug: "sample-bistro" },
  };

  it("rejects missing Authorization header with 401", async () => {
    const result = await requireAdminSession(undefined, {
      getAuthorizationHeader: async () => null,
    });
    assert.ok("error" in result);
    assert.equal(result.error.status, 401);
  });

  it("rejects invalid Firebase ID token with 401 INVALID_TOKEN", async () => {
    const result = await requireAdminSession(undefined, {
      getAuthorizationHeader: async () => "Bearer bad-token",
      verifyToken: async () => {
        throw Object.assign(new Error("bad token"), { code: "auth/argument-error" });
      },
    });
    assert.ok("error" in result);
    assert.equal(result.error.status, 401);
    const body = (await result.error.json()) as { error: string };
    assert.equal(body.error, "INVALID_TOKEN");
  });

  it("rejects expired Firebase ID token with 401 SESSION_EXPIRED", async () => {
    const result = await requireAdminSession(undefined, {
      getAuthorizationHeader: async () => "Bearer expired-token",
      verifyToken: async () => {
        throw Object.assign(new Error("expired"), { code: "auth/id-token-expired" });
      },
    });
    assert.ok("error" in result);
    assert.equal(result.error.status, 401);
    const body = (await result.error.json()) as { error: string };
    assert.equal(body.error, "SESSION_EXPIRED");
  });

  it("grants access to unverified email with valid Firebase token and active AdminUser", async () => {
    const result = await requireAdminSession("sample-bistro", {
      getAuthorizationHeader: async () => "Bearer valid-token",
      verifyToken: async () => ({ ...validUser, emailVerified: false }),
      findAdminByFirebaseUid: async () => validAdmin,
    });
    assert.ok(!("error" in result));
    assert.equal(result.restaurantId, "rest-1");
    assert.equal(result.restaurantSlug, "sample-bistro");
    assert.equal(result.adminUserId, "admin-1");
    assert.equal(result.firebaseUid, "fb-uid-1");
    assert.equal(result.emailVerified, false);
  });

  it("rejects Firebase user with no authorized AdminUser record (403)", async () => {
    const result = await requireAdminSession(undefined, {
      getAuthorizationHeader: async () => "Bearer valid-token",
      verifyToken: async () => validUser,
      findAdminByFirebaseUid: async () => null,
    });
    assert.ok("error" in result);
    assert.equal(result.error.status, 403);
    const body = (await result.error.json()) as { error: string };
    assert.equal(body.error, "ADMIN_NOT_AUTHORIZED");
  });

  it("rejects inactive/revoked AdminUser with 403 ADMIN_NOT_AUTHORIZED", async () => {
    const result = await requireAdminSession(undefined, {
      getAuthorizationHeader: async () => "Bearer valid-token",
      verifyToken: async () => validUser,
      findAdminByFirebaseUid: async () => ({ ...validAdmin, isActive: false }),
    });
    assert.ok("error" in result);
    assert.equal(result.error.status, 403);
  });

  it("enforces restaurant tenant isolation on slug mismatch (403)", async () => {
    const result = await requireAdminSession("other-restaurant", {
      getAuthorizationHeader: async () => "Bearer valid-token",
      verifyToken: async () => validUser,
      findAdminByFirebaseUid: async () => validAdmin,
    });
    assert.ok("error" in result);
    assert.equal(result.error.status, 403);
    const body = (await result.error.json()) as { error: string };
    assert.equal(body.error, "SESSION_RESTAURANT_MISMATCH");
  });

  it("grants access to verified, active, authorized restaurant admin", async () => {
    const result = await requireAdminSession("sample-bistro", {
      getAuthorizationHeader: async () => "Bearer valid-token",
      verifyToken: async () => validUser,
      findAdminByFirebaseUid: async () => validAdmin,
    });
    assert.ok(!("error" in result));
    assert.equal(result.restaurantId, "rest-1");
    assert.equal(result.restaurantSlug, "sample-bistro");
    assert.equal(result.adminUserId, "admin-1");
    assert.equal(result.firebaseUid, "fb-uid-1");
    assert.equal(result.emailVerified, true);
  });
});

describe("requireFirebaseUser (onboarding auth without email verification)", () => {
  it("rejects missing Authorization header with 401", async () => {
    const result = await requireFirebaseUser({
      getAuthorizationHeader: async () => null,
    });
    assert.ok("error" in result);
    assert.equal(result.error.status, 401);
  });

  it("rejects invalid Firebase ID token with 401", async () => {
    const result = await requireFirebaseUser({
      getAuthorizationHeader: async () => "Bearer bad",
      verifyToken: async () => {
        throw Object.assign(new Error("invalid"), { code: "auth/argument-error" });
      },
    });
    assert.ok("error" in result);
    assert.equal(result.error.status, 401);
  });

  it("accepts unverified Firebase user with valid ID token", async () => {
    const result = await requireFirebaseUser({
      getAuthorizationHeader: async () => "Bearer valid",
      verifyToken: async () => ({
        uid: "new-uid",
        email: "newowner@menulix.app",
        emailVerified: false,
        name: "New Owner",
      }),
    });
    assert.ok(!("error" in result));
    assert.equal(result.user.uid, "new-uid");
    assert.equal(result.user.emailVerified, false);
  });
});
