import { ConfigProvider } from 'antd';
import { fireEvent, screen, waitFor, within } from '@testing-library/react';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

import NodesPage from '@/pages/nodes/NodesPage';
import { HttpUtil, Msg } from '@/utils';
import type { NodeRecord } from '@/schemas/node';
import { renderWithProviders } from './test-utils';

const state = vi.hoisted(() => ({
  nodes: [] as NodeRecord[],
  refetch: vi.fn(),
}));

vi.mock('@/api/queries/useNodesQuery', async (importOriginal) => ({
  ...(await importOriginal<typeof import('@/api/queries/useNodesQuery')>()),
  useNodeOverviewQuery: () => ({
    nodes: state.nodes,
    loading: false,
    fetched: true,
    fetchError: '',
    refetch: state.refetch,
  }),
}));
vi.mock('@/pages/nodes/NodeFormModal', () => ({ default: () => null }));
vi.mock('@/layouts/AppSidebar', () => ({ default: () => null }));

let clipboardDescriptor: PropertyDescriptor | undefined;
let execCommandDescriptor: PropertyDescriptor | undefined;
let copiedText = '';

beforeEach(() => {
  state.nodes = [{ id: 7, name: 'edge-seven', guid: 'seven', enable: true, status: 'offline' }];
  vi.spyOn(HttpUtil, 'get').mockResolvedValue(new Msg(true, '', {}));
});
afterEach(() => {
  vi.restoreAllMocks();
  if (clipboardDescriptor) Object.defineProperty(navigator, 'clipboard', clipboardDescriptor);
  else Reflect.deleteProperty(navigator, 'clipboard');
  if (execCommandDescriptor) Object.defineProperty(document, 'execCommand', execCommandDescriptor);
  else Reflect.deleteProperty(document, 'execCommand');
});

async function openRestart(label: string) {
  fireEvent.click(screen.getByRole('button', { name: /^more$/i }));
  fireEvent.click(await screen.findByRole('menuitem', { name: label }));
  return screen.findByRole('dialog');
}

describe('remote node restart', () => {
  it('copies the panel CA through the legacy clipboard when the async API is unavailable', async () => {
    copiedText = '';
    clipboardDescriptor = Object.getOwnPropertyDescriptor(navigator, 'clipboard');
    execCommandDescriptor = Object.getOwnPropertyDescriptor(document, 'execCommand');
    Object.defineProperty(navigator, 'clipboard', { configurable: true, value: undefined });
    Object.defineProperty(document, 'execCommand', {
      configurable: true,
      value: vi.fn((command: string) => {
        if (command !== 'copy') return false;
        copiedText = window.getSelection()?.toString() ?? '';
        return true;
      }),
    });
    vi.spyOn(HttpUtil, 'post').mockResolvedValue(
      new Msg(true, '', { caCert: '-----BEGIN CERTIFICATE-----\\ntrusted-ca' }),
    );
    renderWithProviders(<NodesPage />);

    fireEvent.click(screen.getByRole('button', { name: 'Node mTLS' }));
    fireEvent.click(await screen.findByRole('button', { name: "Copy this panel's CA" }));

    await screen.findByText('CA certificate copied to clipboard');
    expect(copiedText).toBe('-----BEGIN CERTIFICATE-----\\ntrusted-ca');
  });

  it('confirms each action and sends only the selected request', async () => {
    const post = vi
      .spyOn(HttpUtil, 'post')
      .mockResolvedValue({ success: true, msg: '', obj: null });
    renderWithProviders(
      <ConfigProvider theme={{ token: { motion: false } }}>
        <NodesPage />
      </ConfigProvider>,
    );
    let dialog = await openRestart('Restart Xray');
    expect(dialog.textContent).toContain('edge-seven');
    expect(post).not.toHaveBeenCalled();
    fireEvent.click(within(dialog).getByRole('button', { name: 'Cancel' }));

    await waitFor(() => expect(screen.queryByRole('dialog')).toBeNull());
    expect(post).not.toHaveBeenCalled();
    for (const [label, action, success] of [
      ['Restart Xray', 'restartXray', 'Xray restarted on the node.'],
      [
        'Restart Panel',
        'restartPanel',
        'Panel restart request accepted. The node may be temporarily unavailable.',
      ],
    ]) {
      dialog = await openRestart(label);
      fireEvent.click(within(dialog).getByRole('button', { name: label }));
      await screen.findByText(success);
      expect(post.mock.calls.at(-1)?.[0]).toBe(`/panel/api/nodes/${action}/7`);

      await waitFor(() => expect(screen.queryByRole('dialog')).toBeNull());
    }
    expect(post).toHaveBeenCalledTimes(2);
  });

  it('keeps both actions disabled while the request is pending and reports a node rejection without retrying', async () => {
    let finish!: (msg: Msg<never>) => void;
    const post = vi.spyOn(HttpUtil, 'post').mockImplementation(
      () =>
        new Promise((resolve) => {
          finish = resolve;
        }),
    );
    renderWithProviders(
      <ConfigProvider theme={{ token: { motion: false } }}>
        <NodesPage />
      </ConfigProvider>,
    );
    const dialog = await openRestart('Restart Panel');
    fireEvent.click(within(dialog).getByRole('button', { name: 'Restart Panel' }));
    await waitFor(() => expect(post).toHaveBeenCalledTimes(1));
    fireEvent.click(screen.getByRole('button', { name: /^more$/i }));
    for (const name of ['Restart Xray', 'Restart Panel']) {
      expect((await screen.findByRole('menuitem', { name })).getAttribute('aria-disabled')).toBe(
        'true',
      );
    }
    finish({ success: false, msg: 'remote permission denied', obj: null });
    await screen.findByText('remote permission denied');
    expect(post).toHaveBeenCalledTimes(1);
  });

  it('does not offer restart for transitive nodes and disables it for disabled nodes', async () => {
    state.nodes = [
      { id: 0, name: 'child', guid: 'child', transitive: true, enable: true, status: 'online' },
    ];
    const view = renderWithProviders(
      <ConfigProvider theme={{ token: { motion: false } }}>
        <NodesPage />
      </ConfigProvider>,
    );
    expect(screen.queryByRole('button', { name: /^more$/i })).toBeNull();
    view.unmount();
    state.nodes = [{ id: 7, name: 'disabled', enable: false }];
    renderWithProviders(
      <ConfigProvider theme={{ token: { motion: false } }}>
        <NodesPage />
      </ConfigProvider>,
    );
    fireEvent.click(screen.getByRole('button', { name: /^more$/i }));
    for (const name of ['Restart Xray', 'Restart Panel']) {
      expect((await screen.findByRole('menuitem', { name })).getAttribute('aria-disabled')).toBe(
        'true',
      );
    }
  });
});
