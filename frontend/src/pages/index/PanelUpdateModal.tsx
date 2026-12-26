import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { Alert, Button, Modal, Switch, Tag } from 'antd';
import { CloudDownloadOutlined } from '@ant-design/icons';

import { HttpUtil, PromiseUtil } from '@/utils';
import { formatUpdateVersion } from '@/lib/panel-version';
import type { PanelUpdateStatus } from '@/generated/types';
import './PanelUpdateModal.css';

type UpdateOutcome = 'success' | 'failed' | 'timeout';

export interface PanelUpdateInfo {
  channel?: string;
  currentVersion: string;
  latestVersion: string;
  currentBaseVersion?: string;
  latestBaseVersion?: string;
  currentCommit?: string;
  latestCommit?: string;
  updateAvailable: boolean;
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
  const [channelBusy, setChannelBusy] = useState(false);

  const current = formatUpdateVersion(
    window.X_UI_CUR_VER || info.currentVersion,
    info.currentBaseVersion || info.currentVersion,
  );
  const latest = formatUpdateVersion(info.latestVersion, info.latestBaseVersion);

  async function pollUpdateStatus(expectedRunId: string): Promise<UpdateOutcome> {
    await PromiseUtil.sleep(5000);
    // A slow release archive may take several minutes before the restart.
    const deadline = Date.now() + 10 * 60_000;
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
          if (status.state === 'failed') return 'failed';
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
      await PromiseUtil.sleep(800);
      window.location.reload();
      return;
    }
    modal[outcome === 'failed' ? 'error' : 'warning']({
      title: t(
        outcome === 'failed'
          ? 'pages.index.panelUpdateFailedTitle'
          : 'pages.index.panelUpdateUnknownTitle',
      ),
      content: t(
        outcome === 'failed'
          ? 'pages.index.panelUpdateFailedDesc'
          : 'pages.index.panelUpdateUnknownDesc',
      ),
      okText: t('refresh'),
      onOk: () => window.location.reload(),
    });
  }

  function updatePanel() {
    modal.confirm({
      title: t('pages.index.panelUpdateDialog'),
      content: t('pages.index.panelUpdateDialogDesc').replace('#version#', latest),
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
        {info.updateAvailable && (
          <Alert
            type="warning"
            className="mb-12"
            title={t('pages.index.panelUpdateDesc')}
            showIcon
          />
        )}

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

        {devChannelEnable && (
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
          <div className="version-list-item">
            <span>{t('pages.index.latestPanelVersion')}</span>
            <Tag
              color={info.updateAvailable ? 'purple' : 'green'}
              title={info.latestCommit && `${t('pages.index.latestCommit')}: ${info.latestCommit}`}
            >
              {latest || '—'}
            </Tag>
          </div>
        </div>

        <div className="actions-row">
          <Button
            type="primary"
            disabled={!info.updateAvailable}
            onClick={updatePanel}
            icon={<CloudDownloadOutlined aria-hidden />}
          >
            {t(
              info.updateAvailable || !latest
                ? 'pages.index.updatePanel'
                : 'pages.index.panelUpToDate',
            )}
          </Button>
        </div>
      </Modal>
    </>
  );
}
