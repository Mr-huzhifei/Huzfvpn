import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { useQuery } from '@tanstack/react-query';
import { Alert, App, AutoComplete, Button, Modal, Switch, Tag } from 'antd';
import { CloudDownloadOutlined } from '@ant-design/icons';

import { HttpUtil, PromiseUtil } from '@/utils';
import { formatUpdateVersion } from '@/lib/panel-version';
import type { PanelUpdateStatus } from '@/generated/types';
import './PanelUpdateModal.css';

type UpdateOutcome = 'success' | 'failed' | 'timeout' | 'rolledBack' | 'recoveryFailed';

const stableVersion = /^v?\d{1,9}\.\d{1,9}\.\d{1,9}$/;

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
  const [selection, setSelection] = useState('');
  const docker = info.channel === 'docker';
  const canSelect = docker
    ? !!info.dockerUpdateEnabled
    : !devChannelEnable && info.channel !== 'dev';
  const selected = canSelect ? selection : '';
  const invalid = !!selected && !stableVersion.test(selected);
  const canUpdate =
    !channelBusy &&
    !invalid &&
    (docker ? !!info.dockerUpdateEnabled : !!selected || info.updateAvailable);
  const { data: versions = [] } = useQuery({
    queryKey: ['server', 'panelVersions'],
    enabled: open && canSelect,
    staleTime: 5 * 60 * 1000,
    queryFn: async () => {
      const result = await HttpUtil.get<string[]>(
        '/panel/api/server/getPanelUpdateInfo',
        { target: 'versions' },
        { silent: true },
      );
      return result?.success && Array.isArray(result.obj)
        ? result.obj.filter((tag) => typeof tag === 'string' && stableVersion.test(tag))
        : [];
    },
  });

  const current = formatUpdateVersion(
    window.X_UI_CUR_VER || info.currentVersion,
    info.currentBaseVersion || info.currentVersion,
  );
  const latest = formatUpdateVersion(info.latestVersion, info.latestBaseVersion);
  const target = selected ? formatUpdateVersion(selected) : latest;
  const choices = new Set(versions);
  if (!docker && stableVersion.test(latest)) choices.add(latest);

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
    setSelection('');
    setChannelBusy(true);
    try {
      await onChannelChange(checked);
    } finally {
      setChannelBusy(false);
    }
  }

  async function runPanelUpdate() {
    const baseTip = t('pages.index.dontRefresh');
    const tip = target ? `${baseTip} (${target})` : baseTip;
    onClose();
    onBusy({ busy: true, tip });
    let outcome: UpdateOutcome;
    try {
      const url = '/panel/api/server/updatePanel';
      const result = selected
        ? await HttpUtil.post<{ runId: string }>(url, { version: target })
        : await HttpUtil.post<{ runId: string }>(url);
      if (!result?.success) return;
      outcome = result.obj?.runId ? await pollUpdateStatus(result.obj.runId) : 'timeout';
    } catch {
      outcome = 'timeout';
    } finally {
      onBusy({ busy: false });
    }
    if (outcome === 'success') {
      if (docker && !selected) messageApi.success(t('pages.index.panelUpToDate'));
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
      content: selected
        ? t('pages.index.panelVersionConfirm').replace('#version#', target)
        : docker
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
      <Modal
        open={open}
        title={t('pages.index.updatePanel')}
        footer={null}
        onCancel={onClose}
        afterClose={() => setSelection('')}
      >
        {docker && !info.dockerUpdateEnabled && (
          <Alert
            type="info"
            className="mb-12"
            title={t('pages.index.dockerUpdateDisabled')}
            showIcon
          />
        )}
        {!docker && !selected && info.updateAvailable && (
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
          {canSelect && (
            <div className="version-list-item panel-version-picker">
              <span>{t('pages.index.targetPanelVersion')}</span>
              <AutoComplete
                allowClear
                aria-label={t('pages.index.targetPanelVersion')}
                aria-invalid={invalid}
                disabled={channelBusy}
                placeholder={docker ? 'latest' : latest || 'latest'}
                value={selection}
                status={invalid ? 'error' : undefined}
                options={Array.from(choices, (value) => ({ value }))}
                onChange={(value) => setSelection(value ?? '')}
                style={{ width: 172, maxWidth: '100%' }}
              />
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
              selected
                ? 'pages.index.updatePanel'
                : docker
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
