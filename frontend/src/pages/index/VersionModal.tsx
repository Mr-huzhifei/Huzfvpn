import { useEffect, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { Alert, Button, Collapse, Modal, Radio, Spin, Tag, Tooltip } from 'antd';
import { ReloadOutlined } from '@ant-design/icons';

import { HttpUtil } from '@/utils';
import { activateOnKey } from '@/utils/a11y';
import type { Status } from '@/models/status';
import GeodataSection from './GeodataSection';
import './VersionModal.css';

interface BusyEvent {
  busy: boolean;
  tip?: string;
}

interface VersionModalProps {
  open: boolean;
  status: Status;
  onClose: () => void;
  onBusy: (e: BusyEvent) => void;
}

const GEOFILES = [
  'geosite.dat',
  'geoip.dat',
  'geosite_IR.dat',
  'geoip_IR.dat',
  'geosite_RU.dat',
  'geoip_RU.dat',
];

export default function VersionModal({ open, status, onClose, onBusy }: VersionModalProps) {
  const { t } = useTranslation();
  const [modal, modalContextHolder] = Modal.useModal();
  const [activeKey, setActiveKey] = useState<string | string[]>('1');
  const [versions, setVersions] = useState<string[]>([]);
  const [loading, setLoading] = useState(false);

  const [attempt, setAttempt] = useState(0);
  const [failed, setFailed] = useState(false);
  const [wasOpen, setWasOpen] = useState(false);
  if (open !== wasOpen) {
    setWasOpen(open);
    if (open) {
      setLoading(true);
      setFailed(false);
      setVersions([]);
    }
  }

  useEffect(() => {
    if (!open) return;
    let closed = false;
    void (async () => {
      try {
        const msg = await HttpUtil.get<string[]>('/panel/api/server/getXrayVersion', undefined, {
          silent: true,
          timeout: 15000,
        });
        if (closed) return;
        const list =
          msg?.success && Array.isArray(msg.obj)
            ? msg.obj.filter(
                (version) => typeof version === 'string' && /^v?\d+\.\d+\.\d+$/.test(version),
              )
            : [];
        setVersions(list);
        setFailed(!list.length);
      } catch {
        if (!closed) setFailed(true);
      } finally {
        if (!closed) setLoading(false);
      }
    })();
    return () => {
      closed = true;
    };
  }, [open, attempt]);

  function switchXrayVersion(version: string) {
    modal.confirm({
      title: t('pages.index.xraySwitchVersionDialog'),
      content: t('pages.index.xraySwitchVersionDialogDesc').replace('#version#', version),
      okText: t('confirm'),
      cancelText: t('cancel'),
      onOk: async () => {
        onClose();
        onBusy({ busy: true, tip: t('pages.index.dontRefresh') });
        try {
          await HttpUtil.post(`/panel/api/server/installXray/${version}`);
        } finally {
          onBusy({ busy: false });
        }
      },
    });
  }

  function updateGeofile(fileName: string) {
    const isSingle = !!fileName;
    modal.confirm({
      title: t('pages.index.geofileUpdateDialog'),
      content: isSingle
        ? t('pages.index.geofileUpdateDialogDesc').replace('#filename#', fileName)
        : t('pages.index.geofilesUpdateDialogDesc'),
      okText: t('confirm'),
      cancelText: t('cancel'),
      onOk: async () => {
        onClose();
        onBusy({ busy: true, tip: t('pages.index.dontRefresh') });
        const url = isSingle
          ? `/panel/api/server/updateGeofile/${fileName}`
          : '/panel/api/server/updateGeofile';
        try {
          await HttpUtil.post(url);
        } finally {
          onBusy({ busy: false });
        }
      },
    });
  }

  const activeKeyStr = Array.isArray(activeKey) ? activeKey[0] : activeKey;

  return (
    <Modal open={open} title={t('pages.index.xrayUpdates')} footer={null} onCancel={onClose}>
      {modalContextHolder}
      <Collapse
        accordion
        activeKey={activeKey}
        onChange={setActiveKey}
        items={[
          {
            key: '1',
            label: 'Xray',
            children: (
              <Spin aria-live="off" spinning={loading}>
                {failed ? (
                  <Alert
                    type="error"
                    showIcon
                    title={t('pages.index.xrayVersionsFailed')}
                    action={
                      <Button
                        size="small"
                        onClick={() => {
                          setFailed(false);
                          setLoading(true);
                          setAttempt((n) => n + 1);
                        }}
                      >
                        {t('refresh')}
                      </Button>
                    }
                  />
                ) : (
                  <>
                    <Alert
                      type="warning"
                      className="mb-12"
                      title={t('pages.index.xraySwitchClickDesk')}
                      showIcon
                    />
                    <div className="version-list">
                      {versions.map((version, index) => (
                        <div key={version} className="version-list-item">
                          <Tag color={index % 2 === 0 ? 'purple' : 'green'}>{version}</Tag>
                          <Radio
                            aria-label={version}
                            checked={version === `v${status?.xray?.version}`}
                            onClick={() => switchXrayVersion(version)}
                          />
                        </div>
                      ))}
                    </div>
                  </>
                )}
              </Spin>
            ),
          },
          {
            key: '2',
            label: 'Geofiles',
            children: (
              <>
                <div className="version-list">
                  {GEOFILES.map((file, index) => (
                    <div key={file} className="version-list-item">
                      <Tag color={index % 2 === 0 ? 'purple' : 'green'}>{file}</Tag>
                      <Tooltip title={t('update')}>
                        <ReloadOutlined
                          className="geofile-reload-icon"
                          role="button"
                          tabIndex={0}
                          aria-label={`${t('update')} ${file}`}
                          onClick={() => updateGeofile(file)}
                          onKeyDown={activateOnKey(() => updateGeofile(file))}
                        />
                      </Tooltip>
                    </div>
                  ))}
                </div>
                <div className="actions-row">
                  <Button onClick={() => updateGeofile('')}>
                    {t('pages.index.geofilesUpdateAll')}
                  </Button>
                </div>
              </>
            ),
          },
          {
            key: '3',
            label: t('pages.index.geodataTitle'),
            children: (
              <GeodataSection
                active={open && activeKeyStr === '3'}
                onBusy={onBusy}
                onClose={onClose}
              />
            ),
          },
        ]}
      />
    </Modal>
  );
}
