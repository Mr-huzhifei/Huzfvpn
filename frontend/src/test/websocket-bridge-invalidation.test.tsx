import { act, renderHook, waitFor } from '@testing-library/react';
import { QueryClientProvider, useQuery } from '@tanstack/react-query';
import type { ReactNode } from 'react';
import { afterEach, describe, expect, it, vi } from 'vitest';

import { keys } from '@/api/queryKeys';
import { getSharedWebSocketClient } from '@/api/websocket';
import { useWebSocketBridge } from '@/api/websocketBridge';
import { makeTestQueryClient } from './test-utils';

class FixtureSocket extends EventTarget {
  static readonly CONNECTING = 0;
  static readonly OPEN = 1;
  static readonly CLOSING = 2;
  static readonly CLOSED = 3;
  readyState = FixtureSocket.CONNECTING;
  constructor(sockets: FixtureSocket[]) {
    super();
    sockets.push(this);
  }
  close() {}
}

describe('websocket bridge invalidation', () => {
  afterEach(() => {
    getSharedWebSocketClient().disconnect();
    vi.unstubAllGlobals();
  });

  it('refetches outbound and client-stat query families for their invalidate events', async () => {
    const sockets: FixtureSocket[] = [];
    vi.stubGlobal(
      'WebSocket',
      class extends FixtureSocket {
        constructor() {
          super(sockets);
        }
      },
    );
    const queryClient = makeTestQueryClient();
    const fetches = {
      config: vi.fn(async () => ({ xraySetting: {} })),
      outbounds: vi.fn(async () => []),
      inbounds: vi.fn(async () => []),
      clients: vi.fn(async () => []),
      nodes: vi.fn(async () => []),
    };
    const wrapper = ({ children }: { children: ReactNode }) => (
      <QueryClientProvider client={queryClient}>{children}</QueryClientProvider>
    );
    const { unmount } = renderHook(
      () => {
        useWebSocketBridge();
        useQuery({ queryKey: keys.xray.config(), queryFn: fetches.config });
        useQuery({ queryKey: keys.xray.outboundsTraffic(), queryFn: fetches.outbounds });
        useQuery({ queryKey: keys.inbounds.slim(), queryFn: fetches.inbounds });
        useQuery({ queryKey: keys.clients.all(), queryFn: fetches.clients });
        useQuery({ queryKey: keys.nodes.overview(), queryFn: fetches.nodes });
      },
      { wrapper },
    );

    try {
      await waitFor(() => {
        for (const fetch of Object.values(fetches)) expect(fetch).toHaveBeenCalledTimes(1);
      });
      const socket = sockets[0];
      if (!socket) throw new Error('WebSocket was not created');
      act(() => {
        for (const type of ['outbounds', 'client_stats']) {
          socket.dispatchEvent(
            new MessageEvent('message', {
              data: JSON.stringify({ type: 'invalidate', payload: { type } }),
            }),
          );
        }
      });
      await waitFor(() => {
        for (const name of ['config', 'outbounds', 'inbounds', 'clients'] as const) {
          expect(fetches[name]).toHaveBeenCalledTimes(2);
        }
      });
      expect(fetches.nodes).toHaveBeenCalledTimes(1);
    } finally {
      unmount();
    }
  });

  it('refreshes cache when mounted after the shared socket is already connected', async () => {
    const sockets: FixtureSocket[] = [];
    vi.stubGlobal(
      'WebSocket',
      class extends FixtureSocket {
        constructor() {
          super(sockets);
        }
      },
    );
    const client = getSharedWebSocketClient();
    client.connect();
    const socket = sockets[0];
    if (!socket) throw new Error('WebSocket was not created');
    act(() => socket.dispatchEvent(new Event('open')));

    const queryClient = makeTestQueryClient();
    const key = keys.inbounds.options();
    queryClient.setQueryData(key, ['stale']);
    const fetchInbounds = vi.fn(async () => ['fresh']);
    const wrapper = ({ children }: { children: ReactNode }) => (
      <QueryClientProvider client={queryClient}>{children}</QueryClientProvider>
    );
    const { unmount } = renderHook(
      () => {
        useWebSocketBridge();
        useQuery({ queryKey: key, queryFn: fetchInbounds, staleTime: Infinity });
      },
      { wrapper },
    );

    try {
      await waitFor(() => {
        expect(fetchInbounds).toHaveBeenCalledTimes(1);
        expect(queryClient.getQueryData(key)).toEqual(['fresh']);
      });
    } finally {
      unmount();
    }
  });

  it('refetches live query families after reconnect but not on the first connection', async () => {
    const sockets: FixtureSocket[] = [];
    vi.stubGlobal(
      'WebSocket',
      class extends FixtureSocket {
        constructor() {
          super(sockets);
        }
      },
    );
    const queryClient = makeTestQueryClient();
    const fetchInbounds = vi.fn(async () => []);
    const fetchClients = vi.fn(async () => []);
    const fetchOutbounds = vi.fn(async () => []);
    const fetchNodes = vi.fn(async () => []);
    const wrapper = ({ children }: { children: ReactNode }) => (
      <QueryClientProvider client={queryClient}>{children}</QueryClientProvider>
    );
    const { unmount } = renderHook(
      () => {
        useWebSocketBridge();
        useQuery({ queryKey: keys.inbounds.slim(), queryFn: fetchInbounds });
        useQuery({ queryKey: keys.clients.all(), queryFn: fetchClients });
        useQuery({ queryKey: keys.xray.outboundsTraffic(), queryFn: fetchOutbounds });
        useQuery({ queryKey: keys.nodes.overview(), queryFn: fetchNodes });
      },
      { wrapper },
    );

    try {
      await waitFor(() => {
        for (const fetch of [fetchInbounds, fetchClients, fetchOutbounds, fetchNodes]) {
          expect(fetch).toHaveBeenCalledTimes(1);
        }
      });
      const client = getSharedWebSocketClient();
      const firstSocket = sockets[0];
      if (!firstSocket) throw new Error('Initial WebSocket was not created');
      act(() => firstSocket.dispatchEvent(new Event('open')));
      expect(fetchInbounds).toHaveBeenCalledTimes(1);
      expect(fetchClients).toHaveBeenCalledTimes(1);
      expect(fetchOutbounds).toHaveBeenCalledTimes(1);
      expect(fetchNodes).toHaveBeenCalledTimes(1);

      act(() => firstSocket.dispatchEvent(new Event('close')));
      client.connect();
      const reconnectedSocket = sockets[1];
      if (!reconnectedSocket) throw new Error('Reconnected WebSocket was not created');
      act(() => reconnectedSocket.dispatchEvent(new Event('open')));
      await waitFor(() => {
        for (const fetch of [fetchInbounds, fetchClients, fetchOutbounds, fetchNodes]) {
          expect(fetch).toHaveBeenCalledTimes(2);
        }
      });
    } finally {
      unmount();
    }
  });
});
