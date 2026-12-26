# Environment configuration

Real environment files are gitignored. Example files contain names only.

## Backend (`apps/backend/.env`)

These values stay on the server:

| Name | Purpose |
| --- | --- |
| `DATABASE_URL` | Pooled Neon URL |
| `DIRECT_URL` | Direct Neon URL for migrations |
| `SESSION_SECRET` | Signs session cookies |
| `SUPER_ADMIN_PASSWORD` | Super admin PIN |
| `R2_ACCOUNT_ID` | Cloudflare account id |
| `R2_ACCESS_KEY_ID` | R2 access key |
| `R2_SECRET_ACCESS_KEY` | R2 secret |
| `R2_BUCKET_NAME` | Bucket name |
| `R2_ENDPOINT` | Optional S3 endpoint |
| `R2_PUBLIC_BASE_URL` | Public object base URL |
| `R2_PUBLIC_URL` | Fallback alias for the public base URL |
| `GEMINI_API_KEY` | Optional translation |
| `DEBUG_KEY` | Optional debug DB route |
| `DEBUG_ALLOW_PRODUCTION` | Allows the debug route in production |
| `UPLOAD_MAX_IMAGE_BYTES` | Image size limit |
| `UPLOAD_MAX_VIDEO_BYTES` | Video size limit |
| `UPLOAD_RATE_LIMIT_MAX` | Upload attempts per IP window |

See [`apps/backend/.env.example`](../apps/backend/.env.example).

## Frontend (`apps/frontend/.env`)

| Name | Purpose |
| --- | --- |
| `BACKEND_INTERNAL_URL` | Server-only backend origin used by Next.js rewrites |

Default development value: `http://127.0.0.1:3001`.

Do not add `NEXT_PUBLIC_` copies of database, R2, session, or admin secrets.

## Local setup

1. Copy `apps/backend/.env.example` to `apps/backend/.env` and fill the existing secret values.
2. Copy `apps/frontend/.env.example` to `apps/frontend/.env`.
3. Start both apps with `npm run dev`.

Prisma commands run inside `apps/backend`, so they read `apps/backend/.env`.
