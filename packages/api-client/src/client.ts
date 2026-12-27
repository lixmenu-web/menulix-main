import { MenulixApiError } from "./errors";
import { validateSelectedFileContent } from "./media";
import type {
  AdminBootstrap,
  AdminCategory,
  AdminItem,
  AdminLoginResponse,
  AdminSection,
  AdminSessionResponse,
  AdminStatistics,
  AdvancedOption,
  AdvancedOptionGroup,
  AdvancedOptionsPayload,
  AnalyticsPage,
  FeedbackEntry,
  ItemLevel,
  LegacyMediaUploadResult,
  MenuBootstrap,
  MenuTemplateId,
  OkResponse,
  PlatformSettings,
  PublicMenuItem,
  PublicSection,
  PublicUiSettings,
  R2PresignResult,
  R2UploadResult,
  ReorderItem,
  RestaurantAdminAccount,
  RestaurantBranding,
  RestaurantPublic,
  RestaurantSettingsUpdate,
  SuperAdminRestaurant,
  SuperAdminSessionResponse,
  ThemeSettings,
  ThemeUpdate,
  TranslationWarning,
  UiSettings,
  UiSettingsUpdate,
  UploadScope,
} from "@menulix/types";

export type ApiClientOptions = {
  baseUrl?: string;
  credentials?: RequestCredentials;
  headers?: HeadersInit;
  onSessionExpired?: (error: MenulixApiError) => void;
};

export type RequestOptions = {
  signal?: AbortSignal;
  headers?: HeadersInit;
};

export type UploadProgress = {
  loaded: number;
  total: number;
  percent: number;
};

export type UploadOptions = RequestOptions & {
  onProgress?: (progress: UploadProgress) => void;
  restaurantId?: string;
  itemId?: string;
  skipClientValidation?: boolean;
};

type JsonMethod = "GET" | "POST" | "PATCH" | "PUT" | "DELETE";

function joinUrl(baseUrl: string, path: string) {
  if (!baseUrl) return path;
  return `${baseUrl.replace(/\/$/, "")}${path}`;
}

async function parseBody(response: Response) {
  const text = await response.text();
  if (!text) return null;
  try {
    return JSON.parse(text) as unknown;
  } catch {
    return text;
  }
}

export function createApiClient(options: ApiClientOptions = {}) {
  const baseUrl = options.baseUrl ?? "";
  const credentials = options.credentials ?? "include";

  async function request<T>(
    method: JsonMethod,
    path: string,
    body?: unknown,
    requestOptions: RequestOptions = {},
  ): Promise<T> {
    const headers = new Headers(options.headers);
    if (requestOptions.headers) {
      new Headers(requestOptions.headers).forEach((value, key) => headers.set(key, value));
    }
    if (body !== undefined && !(body instanceof FormData) && !headers.has("Content-Type")) {
      headers.set("Content-Type", "application/json");
    }

    const response = await fetch(joinUrl(baseUrl, path), {
      method,
      credentials,
      headers,
      signal: requestOptions.signal,
      body: body === undefined ? undefined : body instanceof FormData ? body : JSON.stringify(body),
    });

    const payload = await parseBody(response);
    if (!response.ok) {
      const message =
        payload && typeof payload === "object" && "error" in payload && typeof payload.error === "string"
          ? payload.error
          : `Request failed with status ${response.status}`;
      const error = new MenulixApiError(message, response.status, payload);
      if (error.isSessionExpired) options.onSessionExpired?.(error);
      throw error;
    }
    return payload as T;
  }

  function uploadWithProgress<T>(
    path: string,
    form: FormData,
    requestOptions: UploadOptions = {},
  ): Promise<T> {
    if (typeof XMLHttpRequest === "undefined") {
      return request<T>("POST", path, form, requestOptions);
    }

    return new Promise<T>((resolve, reject) => {
      const xhr = new XMLHttpRequest();
      xhr.open("POST", joinUrl(baseUrl, path));
      xhr.withCredentials = credentials === "include";
      const headers = new Headers(options.headers);
      if (requestOptions.headers) {
        new Headers(requestOptions.headers).forEach((value, key) => headers.set(key, value));
      }
      headers.forEach((value, key) => xhr.setRequestHeader(key, value));

      const abort = () => xhr.abort();
      requestOptions.signal?.addEventListener("abort", abort);

      xhr.upload.onprogress = (event) => {
        if (!requestOptions.onProgress) return;
        const total = event.total || 0;
        requestOptions.onProgress({
          loaded: event.loaded,
          total,
          percent: total ? Math.round((event.loaded / total) * 100) : 0,
        });
      };

      xhr.onerror = () => reject(new MenulixApiError("Network error", 0));
      xhr.onabort = () => reject(new DOMException("Aborted", "AbortError"));
      xhr.onload = () => {
        requestOptions.signal?.removeEventListener("abort", abort);
        let payload: unknown = null;
        try {
          payload = xhr.responseText ? JSON.parse(xhr.responseText) : null;
        } catch {
          payload = xhr.responseText;
        }
        if (xhr.status < 200 || xhr.status >= 300) {
          const message =
            payload && typeof payload === "object" && "error" in payload && typeof payload.error === "string"
              ? payload.error
              : `Request failed with status ${xhr.status}`;
          const error = new MenulixApiError(message, xhr.status, payload);
          if (error.isSessionExpired) options.onSessionExpired?.(error);
          reject(error);
          return;
        }
        resolve(payload as T);
      };

      xhr.send(form);
    });
  }

  async function prepareUpload(file: File, scope: UploadScope, skipClientValidation?: boolean) {
    if (skipClientValidation) return;
    const error = await validateSelectedFileContent(file, scope);
    if (error) throw new MenulixApiError(error, 400);
  }

  return {
    request,
    auth: {
      adminLogin: (pin: string, slug: string, requestOptions?: RequestOptions) =>
        request<AdminLoginResponse>("POST", "/api/admin/login", { pin, slug }, requestOptions),
      adminLogout: (requestOptions?: RequestOptions) =>
        request<OkResponse>("POST", "/api/admin/logout", undefined, requestOptions),
      adminSession: (requestOptions?: RequestOptions) =>
        request<AdminSessionResponse>("GET", "/api/admin/check-session", undefined, requestOptions),
      superAdminLogin: (pin: string, requestOptions?: RequestOptions) =>
        request<OkResponse>("POST", "/api/super-admin/login", { pin }, requestOptions),
      superAdminLogout: (requestOptions?: RequestOptions) =>
        request<OkResponse>("POST", "/api/super-admin/logout", undefined, requestOptions),
      superAdminSession: (requestOptions?: RequestOptions) =>
        request<SuperAdminSessionResponse>("GET", "/api/super-admin/check-session", undefined, requestOptions),
    },
    superAdmin: {
      listRestaurants: (requestOptions?: RequestOptions) =>
        request<{ restaurants: SuperAdminRestaurant[] }>("GET", "/api/super-admin/restaurants", undefined, requestOptions),
      createRestaurant: (
        body: { slug: string; nameEn: string; nameKu?: string; nameAr?: string },
        requestOptions?: RequestOptions,
      ) =>
        request<{ restaurant: RestaurantBranding; uiSettings: UiSettings; theme: ThemeSettings }>(
          "POST",
          "/api/super-admin/restaurants",
          body,
          requestOptions,
        ),
      deleteRestaurant: (slug: string, requestOptions?: RequestOptions) =>
        request<OkResponse>("DELETE", `/api/super-admin/restaurants/${encodeURIComponent(slug)}`, undefined, requestOptions),
      listAdmins: (restaurantId: string, requestOptions?: RequestOptions) =>
        request<{ admins: RestaurantAdminAccount[] }>(
          "GET",
          `/api/super-admin/admins?restaurantId=${encodeURIComponent(restaurantId)}`,
          undefined,
          requestOptions,
        ),
      createAdmin: (
        body: { restaurantId: string; pin: string; displayName?: string },
        requestOptions?: RequestOptions,
      ) => request<{ admin: RestaurantAdminAccount }>("POST", "/api/super-admin/admins", body, requestOptions),
      updateAdminPin: (adminId: string, newPin: string, requestOptions?: RequestOptions) =>
        request<{ admin: RestaurantAdminAccount }>("PUT", "/api/super-admin/admins", { adminId, newPin }, requestOptions),
      deleteAdmin: (adminId: string, requestOptions?: RequestOptions) =>
        request<OkResponse>("DELETE", "/api/super-admin/admins", { adminId }, requestOptions),
      getPlatformSettings: (requestOptions?: RequestOptions) =>
        request<PlatformSettings>("GET", "/api/super-admin/platform-settings", undefined, requestOptions),
      updatePlatformSettings: (body: PlatformSettings, requestOptions?: RequestOptions) =>
        request<PlatformSettings>("PUT", "/api/super-admin/platform-settings", body, requestOptions),
    },
    admin: {
      bootstrap: (slug: string, requestOptions?: RequestOptions) =>
        request<AdminBootstrap>("GET", `/api/${encodeURIComponent(slug)}/admin/bootstrap`, undefined, requestOptions),
      getSettings: (requestOptions?: RequestOptions) =>
        request<{ settings: RestaurantBranding }>("GET", "/api/admin/settings", undefined, requestOptions),
      updateSettings: (body: RestaurantSettingsUpdate, requestOptions?: RequestOptions) =>
        request<{ settings: RestaurantBranding }>("PUT", "/api/admin/settings", body, requestOptions),
      getBranding: (requestOptions?: RequestOptions) =>
        request<{ brandColors: unknown }>("GET", "/api/admin/branding", undefined, requestOptions),
      updateBranding: (brandColors: unknown, requestOptions?: RequestOptions) =>
        request<{ brandColors: unknown }>("PUT", "/api/admin/branding", { brandColors }, requestOptions),
      getTheme: (requestOptions?: RequestOptions) =>
        request<{ theme: ThemeSettings }>("GET", "/api/admin/theme", undefined, requestOptions),
      updateTheme: (body: ThemeUpdate, requestOptions?: RequestOptions) =>
        request<{ theme: ThemeSettings }>("PUT", "/api/admin/theme", body, requestOptions),
      getThemeBySlug: (slug: string, requestOptions?: RequestOptions) =>
        request<{ theme: ThemeSettings }>("GET", `/api/${encodeURIComponent(slug)}/admin/theme`, undefined, requestOptions),
      updateThemeBySlug: (slug: string, body: ThemeUpdate, requestOptions?: RequestOptions) =>
        request<{ theme: ThemeSettings }>("PUT", `/api/${encodeURIComponent(slug)}/admin/theme`, body, requestOptions),
      getUiSettings: (requestOptions?: RequestOptions) =>
        request<{ uiSettings: UiSettings }>("GET", "/api/admin/ui-settings", undefined, requestOptions),
      updateUiSettings: (body: UiSettingsUpdate, requestOptions?: RequestOptions) =>
        request<{ uiSettings: UiSettings }>("PUT", "/api/admin/ui-settings", body, requestOptions),
      getTemplate: (requestOptions?: RequestOptions) =>
        request<{ menuTemplateId: MenuTemplateId }>("GET", "/api/admin/template", undefined, requestOptions),
      updateTemplate: (menuTemplateId: MenuTemplateId, requestOptions?: RequestOptions) =>
        request<{ menuTemplateId: MenuTemplateId }>("PUT", "/api/admin/template", { menuTemplateId }, requestOptions),
      getMenu: (requestOptions?: RequestOptions) =>
        request<{ sections: AdminSection[] }>("GET", "/api/admin/menu", undefined, requestOptions),
      getFeedback: (requestOptions?: RequestOptions) =>
        request<{ feedback: FeedbackEntry[] }>("GET", "/api/admin/feedback", undefined, requestOptions),
      getStatistics: (requestOptions?: RequestOptions) =>
        request<AdminStatistics>("GET", "/api/admin/statistics", undefined, requestOptions),
      createSection: (
        body: { nameKu: string; nameEn: string; nameAr?: string; sortOrder?: number; isActive?: boolean },
        requestOptions?: RequestOptions,
      ) =>
        request<{ section: AdminSection; translationWarning: TranslationWarning }>(
          "POST",
          "/api/admin/sections",
          body,
          requestOptions,
        ),
      updateSection: (
        id: string,
        body: Partial<{ nameKu: string; nameEn: string; nameAr: string; sortOrder: number; isActive: boolean }>,
        requestOptions?: RequestOptions,
      ) =>
        request<{ section: AdminSection; translationWarning: TranslationWarning }>(
          "PATCH",
          `/api/admin/sections/${encodeURIComponent(id)}`,
          body,
          requestOptions,
        ),
      deleteSection: (id: string, requestOptions?: RequestOptions) =>
        request<OkResponse>("DELETE", `/api/admin/sections/${encodeURIComponent(id)}`, undefined, requestOptions),
      reorderSections: (items: ReorderItem[], requestOptions?: RequestOptions) =>
        request<OkResponse>("POST", "/api/admin/sections/reorder", { items }, requestOptions),
      createCategory: (
        body: {
          sectionId: string;
          nameKu: string;
          nameEn: string;
          nameAr?: string;
          sortOrder?: number;
          isActive?: boolean;
          imageMediaId?: string | null;
          imageR2Key?: string | null;
          imageR2Url?: string | null;
        },
        requestOptions?: RequestOptions,
      ) =>
        request<{ category: AdminCategory; translationWarning: TranslationWarning }>(
          "POST",
          "/api/admin/categories",
          body,
          requestOptions,
        ),
      updateCategory: (
        id: string,
        body: Partial<{
          sectionId: string;
          nameKu: string;
          nameEn: string;
          nameAr: string;
          sortOrder: number;
          isActive: boolean;
          imageMediaId: string | null;
          imageR2Key: string | null;
          imageR2Url: string | null;
        }>,
        requestOptions?: RequestOptions,
      ) =>
        request<{ category: AdminCategory; translationWarning: TranslationWarning }>(
          "PATCH",
          `/api/admin/categories/${encodeURIComponent(id)}`,
          body,
          requestOptions,
        ),
      deleteCategory: (id: string, requestOptions?: RequestOptions) =>
        request<OkResponse>("DELETE", `/api/admin/categories/${encodeURIComponent(id)}`, undefined, requestOptions),
      reorderCategories: (items: ReorderItem[], requestOptions?: RequestOptions) =>
        request<OkResponse>("POST", "/api/admin/categories/reorder", { items }, requestOptions),
      createItem: (
        body: {
          categoryId: string;
          nameKu: string;
          nameEn: string;
          nameAr?: string;
          descriptionKu?: string | null;
          descriptionEn?: string | null;
          descriptionAr?: string | null;
          price: number;
          sortOrder?: number;
          isActive?: boolean;
          imageMediaId?: string | null;
          imageR2Key?: string | null;
          imageR2Url?: string | null;
        },
        requestOptions?: RequestOptions,
      ) =>
        request<{ item: AdminItem; translationWarning: TranslationWarning }>(
          "POST",
          "/api/admin/items",
          body,
          requestOptions,
        ),
      updateItem: (
        id: string,
        body: Partial<{
          categoryId: string;
          nameKu: string;
          nameEn: string;
          nameAr: string;
          descriptionKu: string | null;
          descriptionEn: string | null;
          descriptionAr: string | null;
          price: number;
          sortOrder: number;
          isActive: boolean;
          imageMediaId: string | null;
          imageR2Key: string | null;
          imageR2Url: string | null;
        }>,
        requestOptions?: RequestOptions,
      ) =>
        request<{ item: AdminItem; translationWarning: TranslationWarning }>(
          "PATCH",
          `/api/admin/items/${encodeURIComponent(id)}`,
          body,
          requestOptions,
        ),
      deleteItem: (id: string, requestOptions?: RequestOptions) =>
        request<OkResponse>("DELETE", `/api/admin/items/${encodeURIComponent(id)}`, undefined, requestOptions),
      reorderItems: (items: ReorderItem[], requestOptions?: RequestOptions) =>
        request<OkResponse>("POST", "/api/admin/items/reorder", { items }, requestOptions),
      getAdvancedOptions: (itemId: string, requestOptions?: RequestOptions) =>
        request<{ itemId: string } & AdvancedOptionsPayload>(
          "GET",
          `/api/admin/items/${encodeURIComponent(itemId)}/advanced-options`,
          undefined,
          requestOptions,
        ),
      createOptionGroup: (
        itemId: string,
        body: { nameKu: string; nameEn: string; nameAr: string; selectionMode?: "single" | "multiple" },
        requestOptions?: RequestOptions,
      ) =>
        request<{ group: AdvancedOptionGroup }>(
          "POST",
          `/api/admin/items/${encodeURIComponent(itemId)}/advanced-options/groups`,
          body,
          requestOptions,
        ),
      createItemLevel: (
        itemId: string,
        body: { nameKu: string; nameEn: string; nameAr: string; value: number; sortOrder?: number; isActive?: boolean },
        requestOptions?: RequestOptions,
      ) =>
        request<{ level: ItemLevel }>(
          "POST",
          `/api/admin/items/${encodeURIComponent(itemId)}/advanced-options/levels`,
          body,
          requestOptions,
        ),
      updateOptionGroup: (
        groupId: string,
        body: Partial<{
          nameKu: string;
          nameEn: string;
          nameAr: string;
          selectionMode: "single" | "multiple";
          sortOrder: number;
          isActive: boolean;
        }>,
        requestOptions?: RequestOptions,
      ) =>
        request<{ group: AdvancedOptionGroup }>(
          "PATCH",
          `/api/admin/advanced-option-groups/${encodeURIComponent(groupId)}`,
          body,
          requestOptions,
        ),
      deleteOptionGroup: (groupId: string, requestOptions?: RequestOptions) =>
        request<OkResponse>(
          "DELETE",
          `/api/admin/advanced-option-groups/${encodeURIComponent(groupId)}`,
          undefined,
          requestOptions,
        ),
      createOption: (
        groupId: string,
        body: {
          nameKu: string;
          nameEn: string;
          nameAr: string;
          priceAdjustment?: number | null;
          sortOrder?: number;
          isActive?: boolean;
        },
        requestOptions?: RequestOptions,
      ) =>
        request<{ option: AdvancedOption }>(
          "POST",
          `/api/admin/advanced-option-groups/${encodeURIComponent(groupId)}/options`,
          body,
          requestOptions,
        ),
      reorderOptionGroups: (items: ReorderItem[], requestOptions?: RequestOptions) =>
        request<OkResponse>("POST", "/api/admin/advanced-option-groups/reorder", { items }, requestOptions),
      updateOption: (
        optionId: string,
        body: Partial<{
          nameKu: string;
          nameEn: string;
          nameAr: string;
          priceAdjustment: number | null;
          sortOrder: number;
          isActive: boolean;
        }>,
        requestOptions?: RequestOptions,
      ) =>
        request<{ option: AdvancedOption }>(
          "PATCH",
          `/api/admin/advanced-options/${encodeURIComponent(optionId)}`,
          body,
          requestOptions,
        ),
      deleteOption: (optionId: string, requestOptions?: RequestOptions) =>
        request<OkResponse>("DELETE", `/api/admin/advanced-options/${encodeURIComponent(optionId)}`, undefined, requestOptions),
      reorderOptions: (items: ReorderItem[], requestOptions?: RequestOptions) =>
        request<OkResponse>("POST", "/api/admin/advanced-options/reorder", { items }, requestOptions),
      updateItemLevel: (
        levelId: string,
        body: Partial<{
          nameKu: string;
          nameEn: string;
          nameAr: string;
          value: number;
          sortOrder: number;
          isActive: boolean;
        }>,
        requestOptions?: RequestOptions,
      ) =>
        request<{ level: ItemLevel }>(
          "PATCH",
          `/api/admin/item-levels/${encodeURIComponent(levelId)}`,
          body,
          requestOptions,
        ),
      deleteItemLevel: (levelId: string, requestOptions?: RequestOptions) =>
        request<OkResponse>("DELETE", `/api/admin/item-levels/${encodeURIComponent(levelId)}`, undefined, requestOptions),
    },
    public: {
      getRestaurant: (slug: string, requestOptions?: RequestOptions) =>
        request<RestaurantPublic>("GET", `/api/restaurant/${encodeURIComponent(slug)}`, undefined, requestOptions),
      getRestaurantData: (slug: string, requestOptions?: RequestOptions) =>
        request<RestaurantPublic>("GET", `/data/restaurant?slug=${encodeURIComponent(slug)}`, undefined, requestOptions),
      getMenuBootstrap: (slug: string, requestOptions?: RequestOptions) =>
        request<MenuBootstrap>("GET", `/api/${encodeURIComponent(slug)}/public/menu-bootstrap`, undefined, requestOptions),
      getMenu: (slug: string, requestOptions?: RequestOptions) =>
        request<{ sections: PublicSection[] }>("GET", `/data/menu?slug=${encodeURIComponent(slug)}`, undefined, requestOptions),
      getMenuItems: (
        slug: string,
        query: { categoryId: string } | { sectionId: string },
        requestOptions?: RequestOptions,
      ) => {
        const params = new URLSearchParams(query);
        return request<{ items: PublicMenuItem[] }>(
          "GET",
          `/api/${encodeURIComponent(slug)}/public/menu-items?${params.toString()}`,
          undefined,
          requestOptions,
        );
      },
      getAdvancedOptions: (slug: string, itemId: string, requestOptions?: RequestOptions) =>
        request<{ itemId: string } & AdvancedOptionsPayload>(
          "GET",
          `/api/${encodeURIComponent(slug)}/public/items/${encodeURIComponent(itemId)}/advanced-options`,
          undefined,
          requestOptions,
        ),
      getTheme: (slug?: string, requestOptions?: RequestOptions) =>
        request<{ theme: ThemeSettings }>(
          "GET",
          slug ? `/api/theme?slug=${encodeURIComponent(slug)}` : "/api/theme",
          undefined,
          requestOptions,
        ),
      getThemeData: (slug?: string, requestOptions?: RequestOptions) =>
        request<{ theme: ThemeSettings }>(
          "GET",
          slug ? `/data/theme?slug=${encodeURIComponent(slug)}` : "/data/theme",
          undefined,
          requestOptions,
        ),
      getUiSettings: (query: { slug: string } | { restaurantId: string }, requestOptions?: RequestOptions) => {
        const params = new URLSearchParams(query);
        return request<PublicUiSettings>("GET", `/api/ui-settings?${params.toString()}`, undefined, requestOptions);
      },
      getPlatformSettings: (requestOptions?: RequestOptions) =>
        request<PlatformSettings>("GET", "/api/platform-settings", undefined, requestOptions),
      submitFeedback: (
        body: {
          restaurantSlug: string;
          staffRating: number;
          serviceRating: number;
          hygieneRating: number;
          satisfactionEmoji?: string | null;
          phoneNumber?: string | null;
          tableNumber?: string | null;
          comment?: string | null;
        },
        requestOptions?: RequestOptions,
      ) => request<{ ok: true; id: string }>("POST", "/api/feedback", body, requestOptions),
      trackView: (slug: string, page: AnalyticsPage, requestOptions?: RequestOptions) =>
        request<{ ok: true; count: number }>("POST", "/api/analytics/view", { slug, page }, requestOptions),
    },
    media: {
      uploadR2: async (
        file: File,
        scope: UploadScope,
        uploadOptions: UploadOptions = {},
      ): Promise<R2UploadResult> => {
        await prepareUpload(file, scope, uploadOptions.skipClientValidation);
        const form = new FormData();
        form.set("file", file);
        form.set("scope", scope);
        if (uploadOptions.restaurantId) form.set("restaurantId", uploadOptions.restaurantId);
        if (uploadOptions.itemId) form.set("itemId", uploadOptions.itemId);
        return uploadWithProgress<R2UploadResult>("/api/r2/upload", form, uploadOptions);
      },
      presignR2: (
        body: {
          scope: UploadScope;
          fileName: string;
          contentType: string;
          restaurantId?: string;
          itemId?: string;
        },
        requestOptions?: RequestOptions,
      ) => request<R2PresignResult>("POST", "/api/r2/presign", body, requestOptions),
      putPresigned: async (
        uploadUrl: string,
        file: File,
        uploadOptions: UploadOptions = {},
      ): Promise<void> => {
        if (typeof XMLHttpRequest === "undefined") {
          const response = await fetch(uploadUrl, {
            method: "PUT",
            headers: { "Content-Type": file.type },
            body: file,
            signal: uploadOptions.signal,
          });
          if (!response.ok) throw new MenulixApiError("Presigned upload failed", response.status);
          return;
        }

        await new Promise<void>((resolve, reject) => {
          const xhr = new XMLHttpRequest();
          xhr.open("PUT", uploadUrl);
          xhr.setRequestHeader("Content-Type", file.type);
          const abort = () => xhr.abort();
          uploadOptions.signal?.addEventListener("abort", abort);
          xhr.upload.onprogress = (event) => {
            if (!uploadOptions.onProgress) return;
            const total = event.total || 0;
            uploadOptions.onProgress({
              loaded: event.loaded,
              total,
              percent: total ? Math.round((event.loaded / total) * 100) : 0,
            });
          };
          xhr.onerror = () => reject(new MenulixApiError("Network error", 0));
          xhr.onabort = () => reject(new DOMException("Aborted", "AbortError"));
          xhr.onload = () => {
            uploadOptions.signal?.removeEventListener("abort", abort);
            if (xhr.status < 200 || xhr.status >= 300) {
              reject(new MenulixApiError("Presigned upload failed", xhr.status));
              return;
            }
            resolve();
          };
          xhr.send(file);
        });
      },
      uploadPresigned: async (
        file: File,
        scope: UploadScope,
        uploadOptions: UploadOptions = {},
      ): Promise<R2PresignResult> => {
        await prepareUpload(file, scope, uploadOptions.skipClientValidation);
        const signed = await request<R2PresignResult>(
          "POST",
          "/api/r2/presign",
          {
            scope,
            fileName: file.name,
            contentType: file.type,
            restaurantId: uploadOptions.restaurantId,
            itemId: uploadOptions.itemId,
          },
          uploadOptions,
        );
        await (async () => {
          if (typeof XMLHttpRequest === "undefined") {
            const response = await fetch(signed.uploadUrl, {
              method: "PUT",
              headers: { "Content-Type": file.type },
              body: file,
              signal: uploadOptions.signal,
            });
            if (!response.ok) throw new MenulixApiError("Presigned upload failed", response.status);
            return;
          }
          await new Promise<void>((resolve, reject) => {
            const xhr = new XMLHttpRequest();
            xhr.open("PUT", signed.uploadUrl);
            xhr.setRequestHeader("Content-Type", file.type);
            const abort = () => xhr.abort();
            uploadOptions.signal?.addEventListener("abort", abort);
            xhr.upload.onprogress = (event) => {
              if (!uploadOptions.onProgress) return;
              const total = event.total || 0;
              uploadOptions.onProgress({
                loaded: event.loaded,
                total,
                percent: total ? Math.round((event.loaded / total) * 100) : 0,
              });
            };
            xhr.onerror = () => reject(new MenulixApiError("Network error", 0));
            xhr.onabort = () => reject(new DOMException("Aborted", "AbortError"));
            xhr.onload = () => {
              uploadOptions.signal?.removeEventListener("abort", abort);
              if (xhr.status < 200 || xhr.status >= 300) {
                reject(new MenulixApiError("Presigned upload failed", xhr.status));
                return;
              }
              resolve();
            };
            xhr.send(file);
          });
        })();
        return signed;
      },
      uploadLegacy: async (file: File, uploadOptions: UploadOptions = {}): Promise<LegacyMediaUploadResult> => {
        await prepareUpload(file, "itemImage", uploadOptions.skipClientValidation);
        const form = new FormData();
        form.set("file", file);
        return uploadWithProgress<LegacyMediaUploadResult>("/api/media/upload", form, uploadOptions);
      },
    },
  };
}

export type MenulixApiClient = ReturnType<typeof createApiClient>;

export const apiClient = createApiClient();
