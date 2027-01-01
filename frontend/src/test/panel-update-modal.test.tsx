import { fireEvent, screen, waitFor } from '@testing-library/react';
import { Modal } from 'antd';
import { afterEach, describe, expect, it, vi } from 'vitest';

import PanelUpdateModal from '@/pages/index/PanelUpdateModal';
import { formatUpdateVersion } from '@/lib/panel-version';
import { HttpUtil, Msg } from '@/utils';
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

  it.each([true, false])(
    'only enables the Docker action with the host socket (%s)',
    async (enabled) => {
      if (enabled) {
        vi.mocked(HttpUtil.get).mockResolvedValueOnce(new Msg(true, '', ['v2.0.0']));
      }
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
      if (enabled) {
        expect(await screen.findByRole('radio', { name: 'v2.0.0' })).toBeTruthy();
      } else {
        expect(screen.queryByRole('radio')).toBeNull();
      }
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
    },
  );

  it.each(['stable', 'docker'])(
    'lists %s versions like 3x-ui and confirms on radio click even when up to date',
    async (channel) => {
      const confirm = vi.fn();
      const modal = vi
        .spyOn(Modal, 'useModal')
        .mockReturnValue([
          { confirm } as unknown as ReturnType<typeof Modal.useModal>[0],
          <span key="modal-context" />,
        ]);
      restoreUseModal = () => modal.mockRestore();
      vi.mocked(HttpUtil.get).mockResolvedValueOnce(
        new Msg(true, '', ['v1.0.0', 'v2.0.0', 'v2.10.0', 'v2.2.0', 'dev-latest']),
      );
      vi.mocked(HttpUtil.post).mockReturnValue(new Promise(() => {}));
      const onBusy = vi.fn();
      renderWithProviders(
        <PanelUpdateModal
          open
          info={{
            channel,
            currentVersion: '2.10.0',
            latestVersion: channel === 'docker' ? '' : 'v2.10.0',
            updateAvailable: false,
            dockerUpdateEnabled: true,
          }}
          onClose={vi.fn()}
          onBusy={onBusy}
        />,
      );
      const targetRadio = await screen.findByRole<HTMLInputElement>('radio', { name: 'v2.0.0' });
      const currentRadio = screen.getByRole<HTMLInputElement>('radio', { name: 'v2.10.0' });
      const labels = screen.getAllByRole('radio').map((el) => el.getAttribute('aria-label'));
      expect(labels).toEqual(['v2.10.0', 'v2.2.0', 'v2.0.0', 'v1.0.0']);
      expect(currentRadio.checked).toBe(true);
      expect(targetRadio.checked).toBe(false);
      expect(screen.queryByText('dev-latest')).toBeNull();
      expect(screen.queryByRole('textbox', { name: /select or enter a version/i })).toBeNull();

      fireEvent.click(targetRadio);
      expect(confirm).toHaveBeenCalledOnce();
      const dialog = confirm.mock.calls[0][0];
      expect(dialog.content).toContain('v2.0.0');
      expect(HttpUtil.post).not.toHaveBeenCalled();
      dialog.onOk();
      expect(HttpUtil.post).toHaveBeenCalledWith('/panel/api/server/updatePanel', {
        version: 'v2.0.0',
      });
      expect(onBusy).toHaveBeenCalledWith({ busy: true, tip: expect.stringContaining('v2.0.0') });
    },
  );

  it('offers refresh and manual input fallback when loading versions fails', async () => {
    vi.mocked(HttpUtil.get)
      .mockResolvedValueOnce(new Msg(false, 'rate limited'))
      .mockResolvedValueOnce(new Msg(true, '', ['v2.1.0', 'v2.0.0']));
    renderWithProviders(
      <PanelUpdateModal
        open
        info={{
          channel: 'stable',
          currentVersion: '2.0.0',
          latestVersion: 'v2.0.0',
          updateAvailable: false,
        }}
        onClose={vi.fn()}
        onBusy={vi.fn()}
      />,
    );
    const input = await screen.findByRole('textbox', { name: /select or enter a version/i });
    fireEvent.change(input, { target: { value: '2.0.0-rc' } });
    expect(screen.getByRole('button', { name: /Update Panel/ }).hasAttribute('disabled')).toBe(
      true,
    );
    fireEvent.change(input, { target: { value: '  2.0.0  ' } });
    expect(screen.getByRole('button', { name: /Update Panel/ }).hasAttribute('disabled')).toBe(
      false,
    );
    fireEvent.change(input, { target: { value: '   ' } });
    expect(screen.getByRole('button', { name: /up to date/i }).hasAttribute('disabled')).toBe(true);
    expect(HttpUtil.post).not.toHaveBeenCalled();

    fireEvent.click(screen.getByRole('button', { name: /refresh/i }));
    expect(await screen.findByRole('radio', { name: 'v2.1.0' })).toBeTruthy();
    await waitFor(() =>
      expect(screen.queryByRole('textbox', { name: /select or enter a version/i })).toBeNull(),
    );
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
    expect(screen.queryByRole('radio')).toBeNull();
    expect(screen.queryByRole('textbox')).toBeNull();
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
