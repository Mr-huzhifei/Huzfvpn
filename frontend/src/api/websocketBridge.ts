import { useEffect } from 'react';
import { useQueryClient } from '@tanstack/react-query';

import { getSharedWebSocketClient } from '@/api/websocket';
import { keys } from '@/api/queryKeys';

type Handler = (payload: unknown) => void;
type InvalidationType = 'inbounds' | 'clients' | 'outbounds' | 'client_stats' | 'nodes';

const invalidationKeys: Record<InvalidationType, readonly (readonly unknown[])[]> = {
  inbounds: [keys.inbounds.root()],
  clients: [keys.clients.root()],
  outbounds: [keys.xray.config(), keys.xray.outboundsTraffic()],
  client_stats: [keys.inbounds.root(), keys.clients.root()],
  nodes: [keys.nodes.root()],
};

function isInvalidationType(type: unknown): type is InvalidationType {
  return typeof type === 'string' && Object.hasOwn(invalidationKeys, type);
}

export function useWebSocketBridge() {
  const queryClient = useQueryClient();

  useEffect(() => {
    const client = getSharedWebSocketClient();
    const pendingInvalidations = new Set<InvalidationType>();
    let invalidateTimer: number | undefined;
    let hasConnected = false;

    const invalidateKeys = (types: Iterable<InvalidationType>) => {
      for (const type of types) {
        for (const queryKey of invalidationKeys[type]) {
          void queryClient.invalidateQueries({ queryKey });
        }
      }
    };

    const onInvalidate: Handler = (payload) => {
      const p = payload as { type?: string } | undefined;
      if (!p || !isInvalidationType(p.type)) return;
      pendingInvalidations.add(p.type);
      if (invalidateTimer !== undefined) return;
      invalidateTimer = window.setTimeout(() => {
        invalidateTimer = undefined;
        invalidateKeys(pendingInvalidations);
        pendingInvalidations.clear();
      }, 200);
    };

    const onConnected = () => {
      if (hasConnected) {
        invalidateKeys(['inbounds', 'clients', 'outbounds', 'nodes']);
      } else {
        hasConnected = true;
      }
    };

    const onOutbounds: Handler = (payload) => {
      if (!Array.isArray(payload)) return;
      queryClient.setQueryData(keys.xray.outboundsTraffic(), payload);
    };

    const onNodes: Handler = (payload) => {
      if (!Array.isArray(payload)) return;
      queryClient.setQueryData(keys.nodes.list(), payload);
    };

    const onInbounds: Handler = (payload) => {
      if (!Array.isArray(payload)) return;
      queryClient.setQueryData(keys.inbounds.slim(), payload);
    };

    client.on('invalidate', onInvalidate);
    client.on('connected', onConnected);
    client.on('outbounds', onOutbounds);
    client.on('nodes', onNodes);
    client.on('inbounds', onInbounds);
    if (client.isConnected) {
      hasConnected = true;
      invalidateKeys(['inbounds', 'clients', 'outbounds', 'nodes']);
    }
    client.connect();

    return () => {
      client.off('invalidate', onInvalidate);
      client.off('connected', onConnected);
      client.off('outbounds', onOutbounds);
      client.off('nodes', onNodes);
      client.off('inbounds', onInbounds);
      clearTimeout(invalidateTimer);
    };
  }, [queryClient]);
}
