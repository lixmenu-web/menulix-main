/**
 * Inline script for root layout: applies last-known appBg from localStorage only.
 * Network theme loading is handled once by ThemeProvider (or server-injected data).
 * Pages without a restaurant slug use a black fallback.
 */
export function getThemeLocalStorageBootstrapScript(): string {
  return `
    (function() {
      try {
        var pathParts = window.location.pathname.split('/').filter(Boolean);
        var slug = pathParts.length > 0 && pathParts[0] !== 'super-admin' && pathParts[0] !== 'admin'
          ? pathParts[0]
          : null;
        if (!slug) {
          document.documentElement.style.setProperty('--app-bg', '#000000');
          document.body.style.backgroundColor = '#000000';
          document.documentElement.style.backgroundColor = '#000000';
          return;
        }
        var cachedTheme = localStorage.getItem('theme-appBg-' + slug);
        if (!cachedTheme) return;
        document.documentElement.style.setProperty('--app-bg', cachedTheme);
        document.body.style.backgroundColor = cachedTheme;
        document.documentElement.style.backgroundColor = cachedTheme;
      } catch (e) {}
    })();
  `
}
