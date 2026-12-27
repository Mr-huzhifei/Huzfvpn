import { describe, expect, it } from 'vitest';
import { withBasePath } from './base-path';

describe('withBasePath', () => {
  it('prefixes root-relative app URLs for a GitHub Pages project site', () => {
    expect(withBasePath('/docs/guide', '/Huzfvpn')).toBe('/Huzfvpn/docs/guide');
    expect(withBasePath('/api/search', '/Huzfvpn')).toBe('/Huzfvpn/api/search');
  });

  it('leaves external, hash-only, and relative URLs unchanged', () => {
    expect(withBasePath('https://example.com/image.png', '/Huzfvpn')).toBe(
      'https://example.com/image.png',
    );
    expect(withBasePath('//cdn.example.com/image.png', '/Huzfvpn')).toBe(
      '//cdn.example.com/image.png',
    );
    expect(withBasePath('#security', '/Huzfvpn')).toBe('#security');
    expect(withBasePath('assets/image.png', '/Huzfvpn')).toBe('assets/image.png');
  });

  it('does not double-prefix an already based URL', () => {
    expect(withBasePath('/Huzfvpn/docs/guide', '/Huzfvpn')).toBe('/Huzfvpn/docs/guide');
  });

  it('leaves URLs unchanged when no project base path is configured', () => {
    expect(withBasePath('/docs/guide', '')).toBe('/docs/guide');
  });
});
