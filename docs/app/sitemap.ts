import type { MetadataRoute } from 'next';
import { source } from '@/lib/source';
import { i18n } from '@/lib/i18n';
import { localePath } from '@/lib/locale-path';
import { siteUrl } from '@/lib/shared';
import { withBasePath } from '@/lib/base-path';

// Required for `output: 'export'`.
export const dynamic = 'force-static';

// List each localized home and the canonical pages for the English docs section.
export default function sitemap(): MetadataRoute.Sitemap {
  const entries: MetadataRoute.Sitemap = [];

  for (const lang of i18n.languages) {
    const localeHome = localePath(lang, i18n.defaultLanguage, '/');
    entries.push({
      url: `${siteUrl}${withBasePath(localeHome)}`,
      changeFrequency: 'weekly',
      priority: 1,
    });
  }

  for (const page of source.getPages('en')) {
    entries.push({
      url: `${siteUrl}${withBasePath(page.url)}`,
      changeFrequency: 'weekly',
      priority: 0.8,
    });
  }

  return entries;
}
