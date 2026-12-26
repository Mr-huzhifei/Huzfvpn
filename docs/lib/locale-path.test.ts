import { describe, expect, it } from 'vitest';
import { localePath } from './locale-path';

describe('localePath', () => {
  it('serves the configured default locale at the site root', () => {
    expect(localePath('zh', 'zh', '/')).toBe('/');
    expect(localePath('zh', 'zh', '/docs/guide/installation')).toBe('/docs/guide/installation');
  });

  it('keeps other locale home pages and docs under an explicit locale prefix', () => {
    expect(localePath('en', 'zh', '/')).toBe('/en/');
    expect(localePath('en', 'zh', '/docs/guide/installation')).toBe('/en/docs/guide/installation');
  });
});
