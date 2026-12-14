import { useEffect, useMemo, useRef, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { Alert, Card, Col, ConfigProvider, Layout, Row, Spin, Tabs, Typography } from 'antd';
import SwaggerUI from 'swagger-ui-react';
import 'swagger-ui-react/swagger-ui.css';

import AppSidebar from '@/layouts/AppSidebar';
import { useTheme } from '@/hooks/useTheme';
import { LanguageManager } from '@/utils';
import { EXAMPLES } from '@/generated/examples';
import { localizeApiSpec, type OpenApiDocument } from './localize';
import { zhCNApiDocTranslations, zhCNWebSocketDocs } from './zh-CN';
import { buildWebSocketEvents } from './websocket-events';
import { localizeSwaggerUiToChinese } from './swagger-zh';
import './ApiDocsPage.css';

const basePath = window.X_UI_BASE_PATH || '';
const openApiUrl = `${basePath}panel/api/openapi.json`;
const websocketEvents = buildWebSocketEvents(EXAMPLES);

interface TaggedOperations {
  keySeq: () => { first: () => string | undefined };
  filter: (keep: (operations: unknown, tag: string) => boolean) => TaggedOperations;
}

interface LayoutSelectors {
  currentFilter: () => string | false;
}

interface SectionTabsProps {
  specSelectors: { tags: () => { toJS: () => { name: string }[] } };
  layoutSelectors: LayoutSelectors;
  layoutActions: { updateFilter: (tag: string) => void };
}

function SectionTabs({ specSelectors, layoutSelectors, layoutActions }: SectionTabsProps) {
  const tags = specSelectors
    .tags()
    .toJS()
    .map((tag) => tag.name);
  return (
    <div className="wrapper section-tabs">
      <Tabs
        size="small"
        activeKey={layoutSelectors.currentFilter() || tags[0]}
        onChange={layoutActions.updateFilter}
        items={tags.map((tag) => ({ key: tag, label: tag }))}
      />
    </div>
  );
}

// Shows one tag at a time, the first until a tab is picked. Swagger's own filter is a
// substring match ("Settings" would also show "Xray Settings") and no-op while unset.
const sectionTabsPlugin = {
  statePlugins: {
    spec: {
      wrapSelectors: {
        taggedOperations:
          (
            select: (...args: unknown[]) => TaggedOperations,
            system: { getSystem: () => { layoutSelectors: LayoutSelectors } },
          ) =>
          (...args: unknown[]) => {
            const operations = select(...args);
            const active =
              system.getSystem().layoutSelectors.currentFilter() || operations.keySeq().first();
            return operations.filter((_, tag) => tag === active);
          },
      },
    },
  },
  components: { FilterContainer: SectionTabs },
};

export default function ApiDocsPage() {
  const { isDark, isUltra, antdThemeConfig } = useTheme();
  const { t, i18n } = useTranslation();
  const language = LanguageManager.normalizeLanguage(i18n.resolvedLanguage || i18n.language);
  const isChinese = language === 'zh-CN';
  const events = useMemo(
    () =>
      isChinese
        ? websocketEvents.map((event) => ({
            ...event,
            summary:
              zhCNWebSocketDocs.eventSummaries[
                event.type as keyof typeof zhCNWebSocketDocs.eventSummaries
              ] ?? event.summary,
          }))
        : websocketEvents,
    [isChinese],
  );
  const swaggerRootRef = useRef<HTMLDivElement>(null);
  const [specState, setSpecState] = useState<
    { language: string; spec: OpenApiDocument } | { language: string; error: true } | null
  >(null);
  const localizedSpec =
    specState?.language === language && 'spec' in specState ? specState.spec : null;
  const specError = specState?.language === language && 'error' in specState;

  useEffect(() => {
    if (!isChinese || !swaggerRootRef.current) return;
    const observer = localizeSwaggerUiToChinese(swaggerRootRef.current);
    return () => observer.disconnect();
  }, [isChinese, localizedSpec]);

  useEffect(() => {
    if (!isChinese) return;

    const controller = new AbortController();
    fetch(openApiUrl, { signal: controller.signal })
      .then((response) => {
        if (!response.ok) throw new Error(`OpenAPI request failed: ${response.status}`);
        return response.json();
      })
      .then((spec: OpenApiDocument) => {
        if (!controller.signal.aborted) {
          setSpecState({
            language,
            spec: localizeApiSpec(spec, {
              ...zhCNApiDocTranslations,
              websocketEventSummaries: zhCNWebSocketDocs.eventSummaries,
            }),
          });
        }
      })
      .catch(() => {
        if (!controller.signal.aborted) setSpecState({ language, error: true });
      });
    return () => controller.abort();
  }, [isChinese, language]);

  const pageClass = useMemo(() => {
    const classes = ['api-docs-page'];
    if (isDark) classes.push('is-dark');
    if (isUltra) classes.push('is-ultra');
    return classes.join(' ');
  }, [isDark, isUltra]);

  return (
    <ConfigProvider theme={antdThemeConfig}>
      <Layout className={pageClass}>
        <AppSidebar />

        <Layout className="content-shell">
          <Layout.Content className="content-area">
            <Tabs
              items={[
                {
                  key: 'panel-api',
                  label: isChinese ? 'huzf 面板 API' : 'huzf Panel API',
                  children: (
                    <div
                      ref={swaggerRootRef}
                      className="docs-wrapper"
                      role="region"
                      aria-label={t('menu.apiDocs')}
                    >
                      {specError ? (
                        <Alert
                          type="error"
                          showIcon
                          message={
                            isChinese ? '无法加载 API 文档' : 'Unable to load API documentation'
                          }
                          description={
                            isChinese
                              ? '请检查面板连接后重试。'
                              : 'Check the panel connection and try again.'
                          }
                        />
                      ) : isChinese && !localizedSpec ? (
                        <Spin description="正在加载 API 文档…" />
                      ) : (
                        <SwaggerUI
                          key={isChinese ? 'zh-CN' : 'default'}
                          {...(isChinese ? { spec: localizedSpec! } : { url: openApiUrl })}
                          docExpansion="list"
                          deepLinking={false}
                          plugins={[sectionTabsPlugin]}
                          tryItOutEnabled
                          persistAuthorization
                        />
                      )}
                    </div>
                  ),
                },
                {
                  key: 'websocket-events',
                  label: isChinese ? zhCNWebSocketDocs.tabTitle : 'WebSocket events',
                  children: (
                    <section className="websocket-events">
                      <Typography.Paragraph>
                        {isChinese ? (
                          <>
                            通过已登录的 Cookie 认证并将{' '}
                            <Typography.Text code>GET /ws</Typography.Text> 连接升级为 WebSocket
                            后，服务器会持续推送消息。每条消息格式为{' '}
                            <Typography.Text code>{'{ type, payload, time }'}</Typography.Text>
                            。time 字段为 Unix 毫秒时间戳。
                          </>
                        ) : (
                          <>
                            After the cookie-authenticated{' '}
                            <Typography.Text code>GET /ws</Typography.Text> upgrade, every server
                            message uses{' '}
                            <Typography.Text code>{'{ type, payload, time }'}</Typography.Text>. The
                            time value is Unix milliseconds.
                          </>
                        )}
                      </Typography.Paragraph>
                      <Row gutter={[12, 12]}>
                        {events.map((event) => (
                          <Col key={event.type} xs={24} sm={12} xl={8}>
                            <Card
                              size="small"
                              title={<Typography.Text code>{event.type}</Typography.Text>}
                            >
                              <Typography.Paragraph>{event.summary}</Typography.Paragraph>
                              <pre>{JSON.stringify(event.example, null, 2)}</pre>
                            </Card>
                          </Col>
                        ))}
                      </Row>
                    </section>
                  ),
                },
              ]}
            />
          </Layout.Content>
        </Layout>
      </Layout>
    </ConfigProvider>
  );
}
