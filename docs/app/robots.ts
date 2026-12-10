import type { MetadataRoute } from 'next';
import { withBasePath } from '@/lib/base-path';
import { siteUrl } from '@/lib/shared';

// Required for `output: 'export'`.
export const dynamic = 'force-static';

export default function robots(): MetadataRoute.Robots {
  return {
    rules: { userAgent: '*', allow: '/' },
    sitemap: `${siteUrl}${withBasePath('/sitemap.xml')}`,
  };
}
