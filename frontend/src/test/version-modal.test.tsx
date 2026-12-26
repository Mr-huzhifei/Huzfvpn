import { fireEvent, screen, waitFor } from '@testing-library/react';
import { afterEach, expect, it, vi } from 'vitest';
import { Status } from '@/models/status';
import VersionModal from '@/pages/index/VersionModal';
import { HttpUtil, Msg } from '@/utils';
import { renderWithProviders } from './test-utils';

afterEach(() => vi.restoreAllMocks());

function showVersions() {
  renderWithProviders(
    <VersionModal open status={new Status()} onBusy={vi.fn()} onClose={vi.fn()} />,
  );
}

it('keeps all six GeoFiles actions usable while GitHub versions are still loading', async () => {
  vi.spyOn(HttpUtil, 'get').mockReturnValue(new Promise(() => {}));
  const post = vi.spyOn(HttpUtil, 'post').mockResolvedValue(new Msg(true, '', null));
  showVersions();
  const section = screen.getByText('GeoFiles');
  expect(section.closest('.ant-spin-blur')).toBeNull();
  fireEvent.click(section);
  for (const name of ['geoip', 'geosite', 'geoip_IR', 'geosite_IR', 'geoip_RU', 'geosite_RU']) {
    expect(await screen.findByRole('button', { name: 'Update ' + name + '.dat' })).toBeTruthy();
  }
  fireEvent.click(screen.getByRole('button', { name: 'Update geoip_RU.dat' }));
  fireEvent.click(await screen.findByRole('button', { name: 'Confirm' }));
  await waitFor(() =>
    expect(post).toHaveBeenCalledWith('/panel/api/server/updateGeofile/geoip_RU.dat'),
  );
});

it('lets the user retry a failed version list without closing the modal', async () => {
  vi.spyOn(HttpUtil, 'get')
    .mockResolvedValueOnce(new Msg(false, '', null))
    .mockResolvedValueOnce(new Msg(true, '', ['v26.12.22']));
  showVersions();
  fireEvent.click(await screen.findByRole('button', { name: 'Refresh' }));
  expect(await screen.findByRole('radio', { name: 'v26.12.22' })).toBeTruthy();
});

it('uses the batch endpoint for Update all even if the version list is empty', async () => {
  vi.spyOn(HttpUtil, 'get').mockResolvedValue(new Msg(true, '', []));
  const post = vi.spyOn(HttpUtil, 'post').mockResolvedValue(new Msg(true, '', null));
  showVersions();
  fireEvent.click(screen.getByText('GeoFiles'));
  fireEvent.click(await screen.findByRole('button', { name: 'Update all' }));
  fireEvent.click(await screen.findByRole('button', { name: 'Confirm' }));
  await waitFor(() => expect(post).toHaveBeenCalledWith('/panel/api/server/updateGeofile'));
});
