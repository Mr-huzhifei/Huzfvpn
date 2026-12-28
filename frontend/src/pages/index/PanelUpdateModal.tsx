import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { Alert, App, Button, Modal, Switch, Tag } from 'antd';
import { CloudDownloadOutlined } from '@ant-design/icons';

import { HttpUtil, PromiseUtil } from '@/utils';
import { formatUpdateVersion } from '@/lib/panel-version';
import type { PanelUpdateStatus } from '@/generated/types';
import './PanelUpdateModal.css';

type UpdateOutcome = 'success' | 'failed' | 'timeout' | 'rolledBack' | 'recoveryFailed';

export interface PanelUpdateInfo {
  channel?: string;
  currentVersion: string;
  latestVersion: string;
  currentBaseVersion?: string;
  latestBaseVersion?: string;
  currentCommit?: string;
  latestCommit?: string;
  updateAvailable: boolean;
  dockerUpdateEnabled?: boolean;
}

interface BusyEvent {
  busy: boolean;
  tip?: string;
}

interface PanelUpdateModalProps {
  open: boolean;
  info: PanelUpdateInfo;
  devChannelEnable?: boolean;
  onChannelChange?: (dev: boolean) => void | Promise<void>;
  onClose: () => void;
  onBusy: (e: BusyEvent) => void;
}

export default function PanelUpdateModal({
  open,
  info,
  devChannelEnable,
  onChannelChange,
  onClose,
  onBusy,
}: PanelUpdateModalProps) {
  const { t } = useTranslation();
  const [modal, contextHolder] = Modal.useModal();
  const { message: messageApi } = App.useApp();
  const [channelBusy, setChannelBusy] = useState(false);
  const docker = info.channel === 'docker';
  const canUpdate = docker ? !!info.dockerUpdateEnabled : info.updateAvailable;

  const current = formatUpdateVersion(
    window.X_UI_CUR_VER || info.currentVersion,
    info.currentBaseVersion || info.currentVersion,
  );
  const latest = formatUpdateVersion(info.latestVersion, info.latestBaseVersion);

  async function pollUpdateStatus(expectedRunId: string): Promise<UpdateOutcome> {
    await PromiseUtil.sleep(5000);
    // A slow release archive may take several minutes before the restart.
    const deadline = Date.now() + (docker ? 20 : 10) * 60_000;
    while (Date.now() < deadline) {
      try {
        const msg = await HttpUtil.get<PanelUpdateStatus>(
          '/panel/api/server/getUpdateStatus',
          undefined,
          { silent: true, timeout: 2000 },
        );
        const status = msg?.obj ?? undefined;
        if (status?.runId === expectedRunId) {
          if (status.state === 'success') return 'success';
          if (status.state === 'failed') {
            if (docker && status.exitCode === 21) return 'rolledBack';
            if (docker && status.exitCode === 22) return 'recoveryFailed';
            return 'failed';
          }
        }
      } catch {
        /* still restarting */
      }
      await PromiseUtil.sleep(2000);
    }
    return 'timeout';
  }

  async function handleChannel(checked: boolean) {
    if (!onChannelChange) return;
    setChannelBusy(true);
    try {
      await onChannelChange(checked);
    } finally {
      setChannelBusy(false);
    }
  }

  async function runPanelUpdate() {
    const baseTip = t('pages.index.dontRefresh');
    const tip = latest ? `${baseTip} (${latest})` : baseTip;
    onClose();
    onBusy({ busy: true, tip });
    let outcome: UpdateOutcome;
    try {
      const result = await HttpUtil.post<{ runId: string }>('/panel/api/server/updatePanel');
      if (!result?.success) return;
      outcome = result.obj?.runId ? await pollUpdateStatus(result.obj.runId) : 'timeout';
    } catch {
      outcome = 'timeout';
    } finally {
      onBusy({ busy: false });
    }
    if (outcome === 'success') {
      if (docker) messageApi.success(t('pages.index.panelUpToDate'));
      await PromiseUtil.sleep(docker ? 1600 : 800);
      window.location.reload();
      return;
    }
    const descriptions = {
      failed: docker ? 'pages.index.dockerUpdateFailed' : 'pages.index.panelUpdateFailedDesc',
      rolledBack: 'pages.index.dockerUpdateRolledBack',
      recoveryFailed: 'pages.index.dockerUpdateRecoveryFailed',
      timeout: 'pages.index.panelUpdateUnknownDesc',
    };
    modal[outcome === 'timeout' ? 'warning' : 'error']({
      title: t(
        outcome === 'timeout'
          ? 'pages.index.panelUpdateUnknownTitle'
          : 'pages.index.panelUpdateFailedTitle',
      ),
      content: t(descriptions[outcome]),
      okText: t('refresh'),
      onOk: () => window.location.reload(),
    });
  }

  function updatePanel() {
    modal.confirm({
      title: t('pages.index.panelUpdateDialog'),
      content: docker
        ? t('pages.index.dockerUpdateConfirm')
        : t('pages.index.panelUpdateDialogDesc').replace('#version#', latest),
      okText: t('confirm'),
      cancelText: t('cancel'),
      onOk: () => {
        void runPanelUpdate();
      },
    });
  }

  return (
    <>
      {contextHolder}
      <Modal open={open} title={t('pages.index.updatePanel')} footer={null} onCancel={onClose}>
        {docker && !canUpdate && (
          <Alert
            type="info"
            className="mb-12"
            title={t('pages.index.dockerUpdateDisabled')}
            showIcon
          />
        )}
        {!docker && info.updateAvailable && (
          <Alert
            type="warning"
            className="mb-12"
            title={t('pages.index.panelUpdateDesc')}
            showIcon
          />
        )}

        {!docker && (
          <div className="version-list">
            <div className="version-list-item">
              <span>{t('pages.index.devChannel')}</span>
              <Switch
                aria-label={t('pages.index.devChannel')}
                checked={!!devChannelEnable}
                loading={channelBusy}
                onChange={handleChannel}
              />
            </div>
          </div>
        )}

        {!docker && devChannelEnable && (
          <Alert
            type="info"
            className="mb-12"
            title={t('pages.index.devChannelWarning')}
            showIcon
          />
        )}

        <div className="version-list">
          <div className="version-list-item">
            <span>{t('pages.index.currentPanelVersion')}</span>
            <Tag
              color="green"
              title={
                info.currentCommit && `${t('pages.index.currentCommit')}: ${info.currentCommit}`
              }
            >
              {current || '—'}
            </Tag>
          </div>
          {!docker && (
            <div className="version-list-item">
              <span>{t('pages.index.latestPanelVersion')}</span>
              <Tag
                color={info.updateAvailable ? 'purple' : 'green'}
                title={
                  info.latestCommit && `${t('pages.index.latestCommit')}: ${info.latestCommit}`
                }
              >
                {latest || '—'}
              </Tag>
            </div>
          )}
        </div>

        <div className="actions-row">
          <Button
            type="primary"
            disabled={!canUpdate}
            onClick={updatePanel}
            icon={<CloudDownloadOutlined aria-hidden />}
          >
            {t(
              docker
                ? 'pages.index.dockerUpdateCheck'
                : info.updateAvailable || !latest
                  ? 'pages.index.updatePanel'
                  : 'pages.index.panelUpToDate',
            )}
          </Button>
        </div>
      </Modal>
    </>
  );
}
