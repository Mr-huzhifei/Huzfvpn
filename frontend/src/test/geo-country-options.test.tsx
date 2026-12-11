import { screen, waitFor } from '@testing-library/react';
import { afterEach, expect, test, vi } from 'vitest';

import { useGeoCountryOptions } from '@/pages/xray/basics/useGeoCountryOptions';
import { HttpUtil, Msg } from '@/utils';
import { renderWithProviders } from './test-utils';

function GeoCountryOptionsHarness() {
  const ipOptions = useGeoCountryOptions('ip', [{ label: 'Private IPs', value: 'geoip:private' }]);
  const domainOptions = useGeoCountryOptions('site', [
    { label: 'Private DNS', value: 'geosite:private' },
  ]);
  return (
    <div>
      <ul aria-label="IP options">
        {ipOptions.map((option) => (
          <li key={option.value}>
            {option.label} {option.value}
          </li>
        ))}
      </ul>
      <ul aria-label="Domain options">
        {domainOptions.map((option) => (
          <li key={option.value}>
            {option.label} {option.value}
          </li>
        ))}
      </ul>
    </div>
  );
}

afterEach(() => {
  vi.restoreAllMocks();
});

test('shows countries discovered in the installed GeoIP database beyond curated shortcuts', async () => {
  const get = vi
    .spyOn(HttpUtil, 'get')
    .mockImplementation(async (url: string, params?: unknown) => {
      if (!url.includes('/geodata/categories')) return new Msg(true, '', []);
      const file = (params as { file?: string } | undefined)?.file;
      return new Msg(true, '', {
        total: 3,
        items:
          file === 'geoip.dat'
            ? [
                { code: 'cn', entries: 1, attributes: [] },
                { code: 'gb', entries: 1, attributes: [] },
                { code: 'private', entries: 2, attributes: [] },
              ]
            : [
                { code: 'cn', entries: 1, attributes: [] },
                { code: 'gb', entries: 1, attributes: [] },
                { code: 'google', entries: 2, attributes: [] },
              ],
      });
    });

  renderWithProviders(<GeoCountryOptionsHarness />);

  expect(await screen.findByText('🇬🇧 United Kingdom geoip:gb')).toBeTruthy();
  expect(screen.getByText('Private IPs geoip:private')).toBeTruthy();
  expect(screen.getByText('🇬🇧 United Kingdom geosite:gb')).toBeTruthy();
  expect(screen.getByText('Private DNS geosite:private')).toBeTruthy();
  await waitFor(() => {
    expect(get).toHaveBeenCalledWith(
      '/panel/api/xray/geodata/categories',
      { file: 'geoip.dat', q: '' },
      { silent: true },
    );
    expect(get).toHaveBeenCalledWith(
      '/panel/api/xray/geodata/categories',
      { file: 'geosite.dat', q: '' },
      { silent: true },
    );
  });
});
