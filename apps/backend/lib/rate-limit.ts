type Bucket = { count: number; resetAt: number };

const buckets = new Map<string, Bucket>();

const LOGIN_WINDOW_MS = 15 * 60 * 1000;
const LOGIN_MAX_ATTEMPTS = 5;
const UPLOAD_WINDOW_MS = 15 * 60 * 1000;

function envInt(name: string, fallback: number) {
  const parsed = Number(process.env[name]);
  return Number.isFinite(parsed) && parsed > 0 ? parsed : fallback;
}

export function consumeRateLimit(scope: string, id: string, max: number, windowMs: number) {
  const key = `${scope}:${id}`;
  const now = Date.now();
  const current = buckets.get(key);

  if (!current || now > current.resetAt) {
    buckets.set(key, { count: 1, resetAt: now + windowMs });
    return { allowed: true, remaining: max - 1 };
  }

  if (current.count >= max) {
    return { allowed: false, remaining: 0, retryAfterMs: current.resetAt - now };
  }

  current.count += 1;
  return { allowed: true, remaining: max - current.count };
}

export function consumeLoginAttempt(scope: string, ip: string) {
  return consumeRateLimit(scope, ip, LOGIN_MAX_ATTEMPTS, LOGIN_WINDOW_MS);
}

export function consumeUploadAttempt(ip: string) {
  return consumeRateLimit("upload", ip, envInt("UPLOAD_RATE_LIMIT_MAX", 30), UPLOAD_WINDOW_MS);
}

export function resetLoginAttempts(scope: string, ip: string) {
  buckets.delete(`${scope}:${ip}`);
}
