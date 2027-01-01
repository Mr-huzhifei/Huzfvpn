import { fireEvent, screen, waitFor, within } from '@testing-library/react';
import { afterEach, beforeEach, expect, it, vi } from 'vitest';

import IndexPage from '@/pages/index/IndexPage';
import { renderWithProviders } from './test-utils';

const { get, post } = vi.hoisted(() => ({ get: vi.fn(), post: vi.fn() }));

vi.mock('@/layouts/AppSidebar', () => ({ default: () => null }));
vi.mock('@/components/viz', async (importOriginal) => {
  const original = await importOriginal<typeof import('@/components/viz')>();
  return { ...original, Sparkline: () => null };
});
vi.mock('@/api/queries/useStatusQuery', async () => {
  const { Status } = await import('@/models/status');
  const status = new Status({ cpu: 12, mem: { current: 10, total: 100 } });
  return { useStatusQuery: () => ({ status, fetched: true, fetchError: '', refresh: vi.fn() }) };
});
vi.mock('@/utils', async (importOriginal) => {
  const original = await importOriginal<typeof import('@/utils')>();
  return { ...original, HttpUtil: { get, post } };
});

beforeEach(() => {
  vi.stubGlobal('X_UI_BASE_PATH', '/test/');
  vi.stubGlobal('X_UI_CUR_VER', 'dev+058a5a1');
  get.mockReset();
  post.mockReset();
});

afterEach(() => {
  vi.restoreAllMocks();
  vi.unstubAllGlobals();
});

it('shows version selector after leaving dev channel if update check fails', async () => {
  let infoCalls = 0;
  post.mockImplementation(async (path: string) => {
    if (path === '/panel/api/setting/defaultSettings') {
      return { success: true, obj: { devChannelEnable: true } };
    }
    if (path === '/panel/api/server/setUpdateChannel') {
      return { success: true };
    }
    return { success: false };
  });
  get.mockImplementation(async (path: string, params?: { target?: string }) => {
    if (path === '/panel/api/server/getPanelUpdateInfo') {
      if (params?.target === 'versions') {
        return { success: false };
      }
      infoCalls += 1;
      if (infoCalls === 1) {
        return {
          success: true,
          obj: {
            channel: 'dev',
            currentVersion: 'dev+058a5a1',
            currentBaseVersion: '2.0.0',
            latestVersion: 'dev+058a5a1',
            latestBaseVersion: '2.0.0',
            currentCommit: '058a5a1',
            latestCommit: '058a5a1',
            updateAvailable: false,
          },
        };
      }
      return { success: false };
    }
    return { success: true, obj: [] };
  });

  renderWithProviders(<IndexPage />);

  const versionButton = await screen.findByRole('button', { name: 'v2.0.0-dev' });
  fireEvent.click(versionButton);

  const dialog = await screen.findByRole('dialog');
  const devSwitch = within(dialog).getByRole('switch', { name: /dev channel/i });
  await waitFor(() => expect(devSwitch.getAttribute('aria-checked')).toBe('true'));
  expect(within(dialog).queryByRole('radio')).toBeNull();
  expect(within(dialog).queryByRole('textbox', { name: /version/i })).toBeNull();

  fireEvent.click(devSwitch);

  const picker = await within(dialog).findByRole('textbox', { name: /version/i });
  expect(picker).toBeTruthy();
  expect(within(dialog).getByRole('button', { name: /refresh/i })).toBeTruthy();
  await waitFor(() => expect(devSwitch.getAttribute('aria-checked')).toBe('false'));
});
