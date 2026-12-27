# Media workflow

Uploads never write restaurant configuration by themselves. The frontend always uploads first, then saves the returned reference through the owning admin endpoint.

## Supported scopes

| Scope | Auth | Save endpoint | Fields |
| --- | --- | --- | --- |
| `logo` | Restaurant admin | `PUT /api/admin/settings` | `logoR2Key`, `logoR2Url` or `logoMediaId` |
| `footerLogo` | Restaurant admin | `PUT /api/admin/settings` | `footerLogoR2Key`, `footerLogoR2Url` or `footerLogoMediaId` |
| `welcomeBg` | Restaurant admin | `PUT /api/admin/settings` | `welcomeBgR2Key`, `welcomeBgR2Url`, `welcomeBgMimeType` or `welcomeBackgroundMediaId` |
| `menuBg` | Restaurant admin | `PUT /api/admin/theme` | `menuBackgroundR2Key`, `menuBackgroundR2Url` |
| `categoryImage` | Restaurant admin | `POST/PATCH /api/admin/categories` | `imageR2Key`, `imageR2Url` or `imageMediaId` |
| `itemImage` | Restaurant admin | `POST/PATCH /api/admin/items` | `imageR2Key`, `imageR2Url` or `imageMediaId` |
| `platformFooterLogo` | Super admin | `PUT /api/super-admin/platform-settings` | `footerLogoR2Key`, `footerLogoR2Url` |

Allowed files:

- Images: `.jpg` / `.jpeg` / `.png` / `.webp` with matching MIME and magic bytes
- Welcome background only: `.mp4` / `video/mp4`
- Default limits: 8 MiB images, 40 MiB video

## Direct upload workflow

1. Select a file in the admin UI.
2. Validate locally with `validateSelectedFileContent(file, scope)`.
3. Upload with `apiClient.media.uploadR2(file, scope, { onProgress, restaurantId, itemId })`.
4. Receive `{ key, publicUrl, contentType, originalSize, optimizedSize }`.
5. Save the reference on the owning record, for example:

```ts
await apiClient.admin.updateSettings({
  logoR2Key: uploaded.key,
  logoR2Url: uploaded.publicUrl,
});
```

6. Retrieve the saved configuration with `GET /api/admin/settings`, `GET /api/admin/theme`, or the matching category/item admin read.
7. Display the media on the customer site with `resolveMediaUrl({ r2Url, mediaId })`.

The backend re-validates the R2 object on save: the key must belong to the current restaurant or platform prefix, the object must exist, and the stored bytes must still be an allowed type.

## Presigned upload workflow

1. Select and validate the file.
2. Call `apiClient.media.uploadPresigned(file, scope)`.
3. The client requests `POST /api/r2/presign`, then `PUT`s the original file to `uploadUrl`.
4. Receive `{ key, publicUrl }`.
5. Save `key` and `publicUrl` through the same admin endpoints as direct upload.
6. The save step verifies the object. A missing or invalid object returns `400`.

Presign checks declared MIME and extension only. Content, size, and tenant ownership are enforced when the reference is saved.

## Legacy Media workflow

1. Upload with `apiClient.media.uploadLegacy(file)`.
2. Receive `{ id, mimeType, size }`.
3. Save `imageMediaId` / `logoMediaId` / `footerLogoMediaId` / `welcomeBackgroundMediaId`.
4. Customer pages use `/assets/{mediaId}` when no R2 URL exists.

## Replacement

1. Upload the new file.
2. Save the new key/URL on the same record.
3. After a successful database write, the backend deletes the previous R2 object.
4. Refetch admin and public payloads.

If the save fails, the previous object stays in place and the new object may remain unused in R2. Retry the save with the same key/URL; do not upload again unless the first object is gone.

## Deletion

- Clear a restaurant or theme image by saving `null` keys/URLs.
- Delete a category or item to remove its R2 image.
- Delete a restaurant as super admin to remove `restaurants/{id}/` objects after the database delete.

## Failure and retry

| Failure | Frontend behavior |
| --- | --- |
| Local validation error | Do not upload |
| `400` upload rejection | Show the backend `error` string; let the user pick another file |
| `401` | Redirect to login |
| `403` | The file or restaurant does not belong to this session |
| `429` | Wait and retry later |
| Network abort | Treat as cancelled; retry is safe |
| Upload succeeded, save failed | Retry the save with the returned `key` and `publicUrl` |
| Presigned PUT failed | Retry the PUT or start a new presign |

Unused uploaded objects are not attached to public pages until a save succeeds.

## Customer display

```ts
const logoUrl = resolveMediaUrl({
  r2Url: restaurant.logoR2Url,
  mediaId: restaurant.logoMediaId,
});
```

Welcome video uses `welcomeBgR2Url` and `welcomeBgMimeType === "video/mp4"`. Legacy welcome media is `/assets/{welcomeBackgroundMediaId}`.
