import { fireEvent, screen, waitFor } from '@testing-library/react';
import { afterEach, describe, expect, it, vi } from 'vitest';

import SubLinksModal from '@/pages/clients/SubLinksModal';
import { renderWithProviders } from './test-utils';

vi.mock('@/api/groupClients', () => ({
  GROUP_CLIENT_PAGE_SIZE: 100,
  groupSubscriptionExportPath: (group: string) =>
    `/panel/api/clients/groups/subLinks/export?group=${group}`,
  useGroupClientPage: () => ({
    data: { items: [{ email: 'alice@example.test', subId: 'page-id' }], total: 2 },
    isFetching: false,
    isError: false,
    error: null,
  }),
}));

let copiedText = '';
let execCommandDescriptor: PropertyDescriptor | undefined;
let clipboardDescriptor: PropertyDescriptor | undefined;

function useLegacyClipboard() {
  copiedText = '';
  execCommandDescriptor = Object.getOwnPropertyDescriptor(document, 'execCommand');
  clipboardDescriptor = Object.getOwnPropertyDescriptor(navigator, 'clipboard');
  Object.defineProperty(navigator, 'clipboard', { configurable: true, value: undefined });
  Object.defineProperty(document, 'execCommand', {
    configurable: true,
    value: vi.fn((command: string) => {
      if (command !== 'copy') return false;
      copiedText = window.getSelection()?.toString() ?? '';
      return true;
    }),
  });
}

afterEach(() => {
  if (execCommandDescriptor) Object.defineProperty(document, 'execCommand', execCommandDescriptor);
  else Reflect.deleteProperty(document, 'execCommand');
  if (clipboardDescriptor) Object.defineProperty(navigator, 'clipboard', clipboardDescriptor);
  else Reflect.deleteProperty(navigator, 'clipboard');
});

const subSettings = {
  enable: true,
  subURI: 'https://sub.example.test/',
  subJsonURI: '',
  subJsonEnable: false,
};

describe('subscription links clipboard fallback', () => {
  it('copies individual links through the legacy clipboard when the async API is unavailable', async () => {
    useLegacyClipboard();
    renderWithProviders(
      <SubLinksModal
        open
        emails={['alice@example.test']}
        clients={[{ email: 'alice@example.test', subId: 'client-id' }]}
        subSettings={subSettings}
        onOpenChange={() => {}}
      />,
    );

    fireEvent.click(await screen.findByRole('button', { name: 'Copy' }));

    expect(copiedText).toBe('https://sub.example.test/client-id');
  });

  it('keeps the full group export endpoint and copies its response through the fallback', async () => {
    useLegacyClipboard();
    const fetchMock = vi.fn(async (input: RequestInfo | URL) => {
      expect(String(input)).toBe('/panel/api/clients/groups/subLinks/export?group=staff');
      return new Response('all-one\nall-two', {
        status: 200,
        headers: { 'Content-Type': 'text/plain; charset=utf-8' },
      });
    });
    vi.stubGlobal('fetch', fetchMock);
    renderWithProviders(
      <SubLinksModal open group="staff" subSettings={subSettings} onOpenChange={() => {}} />,
    );

    fireEvent.click(await screen.findByRole('button', { name: 'Copy all' }));

    await waitFor(() => expect(copiedText).toBe('all-one\nall-two'));
    expect(fetchMock).toHaveBeenCalledTimes(1);
    vi.unstubAllGlobals();
  });
});
