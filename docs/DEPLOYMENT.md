# Deployment

Do not deploy from this restructuring task. These notes describe the intended production shape.

## Processes

Run two Node processes:

- Backend: `npm run start:backend` on port 3001, or another internal port
- Frontend: `npm run start:frontend` on port 3000, or behind the public reverse proxy

Set `BACKEND_INTERNAL_URL` on the frontend host to the private backend origin, for example `http://127.0.0.1:3001`.

## Public reverse proxy

Preferred production layout:

1. Public HTTPS terminates at a reverse proxy.
2. The proxy sends browser traffic to the frontend.
3. The frontend rewrites `/api/*`, `/data/*`, and `/assets/*` to the backend.
4. Public media continues to load from the R2 public base URL.

Alternatively, the reverse proxy can send `/api`, `/data`, and `/assets` directly to the backend and all other paths to the frontend. In that layout, keep those paths on the same public origin so cookies remain first-party.

## Headers

The reverse proxy must set:

- `X-Forwarded-For` or `X-Real-IP` from the connecting client
- `X-Forwarded-Proto` if the app needs to know the original scheme
- `Host` for the public hostname

Forward `Cookie`, `Set-Cookie`, `Range`, and upload request bodies without buffering limits below the configured video size.

## Cookies

Keep the public site on one origin. `SameSite=lax` cookies will not be sent on cross-site browser API calls.

## Database and storage

- Use the pooled Neon URL for `DATABASE_URL`
- Use the direct Neon URL for `DIRECT_URL` and migrations
- Do not run `prisma migrate` as part of ordinary process startup
- Keep R2 credentials on the backend only
