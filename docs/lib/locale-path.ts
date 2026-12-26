export function localePath(locale: string, defaultLocale: string, path: string): string {
  const normalizedPath = path.startsWith('/') ? path : `/${path}`;
  const localePrefix = locale === defaultLocale ? '' : `/${locale}`;
  if (normalizedPath === '/') return localePrefix ? `${localePrefix}/` : '/';
  return `${localePrefix}${normalizedPath}`;
}
