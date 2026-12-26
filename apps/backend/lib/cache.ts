type CacheEntry = { expiresAt: number; value: unknown };

const store = new Map<string, CacheEntry>();

export function cacheGet<T>(key: string): T | null {
  const entry = store.get(key);
  if (!entry) return null;
  if (Date.now() > entry.expiresAt) {
    store.delete(key);
    return null;
  }
  return entry.value as T;
}

export function cacheSet(key: string, value: unknown, ttlMs: number) {
  store.set(key, { value, expiresAt: Date.now() + ttlMs });
}

export function cacheDeletePrefix(prefix: string) {
  for (const key of store.keys()) {
    if (key.startsWith(prefix)) store.delete(key);
  }
}

export function invalidateRestaurantCaches(slug: string) {
  cacheDeletePrefix(`restaurant:${slug}`);
  cacheDeletePrefix(`theme:${slug}`);
  cacheDeletePrefix(`welcome:${slug}`);
  cacheDeletePrefix(`menu:${slug}`);
  cacheDeletePrefix(`ui:${slug}`);
  cacheDeletePrefix(`bootstrap:${slug}`);
}

export function invalidateMenuCaches(slug: string) {
  cacheDeletePrefix(`menu:${slug}`);
  cacheDeletePrefix(`bootstrap:${slug}`);
}

export function invalidatePlatformCaches() {
  cacheDeletePrefix("platform:");
}
