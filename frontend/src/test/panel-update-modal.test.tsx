import { fireEvent, screen } from '@testing-library/react';
import { Modal } from 'antd';
import { afterEach, describe, expect, it, vi } from 'vitest';

import PanelUpdateModal from '@/pages/index/PanelUpdateModal';
import { formatUpdateVersion } from '@/lib/panel-version';
import { HttpUtil } from '@/utils';
import { renderWithProviders } from './test-utils';

let restoreUseModal = () => {};

describe('panel update modal', () => {
  afterEach(() => {
    restoreUseModal();
    restoreUseModal = () => {};
    vi.mocked(HttpUtil.post).mockReset();
  });

  it('does not invent a version for older rolling builds', () => {
    expect(formatUpdateVersion(undefined)).toBe('');
    expect(formatUpdateVersion(null)).toBe('');
    expect(formatUpdateVersion('dev+0b788890')).toBe('dev');
    expect(formatUpdateVersion('dev+0b788890', 'dev+0b788890')).toBe('dev');
    expect(formatUpdateVersion('v2.0.0')).toBe('v2.0.0');
  });

  it.each([true, false])('only enables the Docker action with the host socket (%s)', (enabled) => {
    renderWithProviders(
      <PanelUpdateModal
        open
        info={{
          channel: 'docker',
          currentVersion: '2.0.0',
          latestVersion: '',
          updateAvailable: false,
          dockerUpdateEnabled: enabled,
        }}
        devChannelEnable
        onClose={vi.fn()}
        onBusy={vi.fn()}
      />,
    );
    expect(screen.queryByRole('switch')).toBeNull();
    const button = screen.getByRole('button', { name: /check and update image/i });
    expect(button.hasAttribute('disabled')).toBe(!enabled);
    expect(!!screen.queryByText(/--enable-panel-update/)).toBe(!enabled);
    expect(!!screen.queryByText(/--compose/)).toBe(!enabled);
    if (enabled) {
      fireEvent.click(button);
      expect(screen.getByText(/latest image for Huzf/i)).toBeTruthy();
      expect(screen.queryByText(/huzf-baota/)).toBeNull();
    }
    expect(HttpUtil.post).not.toHaveBeenCalled();
  });

  it('lets the confirmation close before the update request finishes', () => {
    const confirm = vi.fn();
    const useModal = vi.spyOn(Modal, 'useModal').mockReturnValue([
      {
        confirm,
        error: vi.fn(),
        warning: vi.fn(),
      } as unknown as ReturnType<typeof Modal.useModal>[0],
      <span key="modal-context" />,
    ]);
    restoreUseModal = () => useModal.mockRestore();
    vi.mocked(HttpUtil.post).mockReturnValue(new Promise(() => {}));
    const onClose = vi.fn();
    const onBusy = vi.fn();
    renderWithProviders(
      <PanelUpdateModal
        open
        info={{
          channel: 'dev',
          currentVersion: 'dev+old',
          latestVersion: 'dev+new',
          currentBaseVersion: '2.0.0',
          latestBaseVersion: '2.1.0',
          currentCommit: 'old',
          latestCommit: 'new',
          updateAvailable: true,
        }}
        devChannelEnable
        onClose={onClose}
        onBusy={onBusy}
      />,
    );

    expect(screen.getByText('Current panel version')).toBeTruthy();
    expect(screen.getByText('Latest panel version')).toBeTruthy();
    expect(screen.getByText('v2.1.0-dev').getAttribute('title')).toBe('Latest commit: new');
    expect(screen.queryByText('new')).toBeNull();
    fireEvent.click(screen.getByRole('button', { name: /Update Panel/ }));
    expect(confirm).toHaveBeenCalledOnce();
    const config = confirm.mock.calls[0]?.[0];
    if (!config?.onOk) throw new Error('Confirmation onOk handler was not registered');

    expect(config.onOk()).toBeUndefined();
    expect(onClose).toHaveBeenCalledOnce();
    expect(HttpUtil.post).toHaveBeenCalledWith('/panel/api/server/updatePanel');
    expect(onBusy).toHaveBeenCalledWith({
      busy: true,
      tip: 'Installation is in progress, please do not refresh this page (v2.1.0-dev)',
    });
  });
});
