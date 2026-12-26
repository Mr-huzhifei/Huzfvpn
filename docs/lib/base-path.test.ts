import { describe, expect, it } from 'vitest';
import { withBasePath } from './base-path';

describe('withBasePath', () => {
  it('prefixes root-relative app URLs for a GitHub Pages project site', () => {
    expect(withBasePath('/docs/guide', '/Huzfvpn-new')).toBe('/Huzfvpn-new/docs/guide');
    expect(withBasePath('/api/search', '/Huzfvpn-new')).toBe('/Huzfvpn-new/api/search');
  });

  it('leaves external, hash-only, and relative URLs unchanged', () => {
    expect(withBasePath('https://example.com/image.png', '/Huzfvpn-new')).toBe(
      'https://example.com/image.png',
    );
    expect(withBasePath('//cdn.example.com/image.png', '/Huzfvpn-new')).toBe(
      '//cdn.example.com/image.png',
    );
    expect(withBasePath('#security', '/Huzfvpn-new')).toBe('#security');
    expect(withBasePath('assets/image.png', '/Huzfvpn-new')).toBe('assets/image.png');
  });

  it('does not double-prefix an already based URL', () => {
    expect(withBasePath('/Huzfvpn-new/docs/guide', '/Huzfvpn-new')).toBe('/Huzfvpn-new/docs/guide');
  });

  it('leaves URLs unchanged when no project base path is configured', () => {
    expect(withBasePath('/docs/guide', '')).toBe('/docs/guide');
  });
});
