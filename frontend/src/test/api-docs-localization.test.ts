import { expect, test } from 'vitest';

import { EXAMPLES } from '@/generated/examples';
import { SCHEMAS } from '@/generated/schemas';
import { sections } from '@/pages/api-docs/endpoints';
import { localizeApiSpec } from '@/pages/api-docs/localize';
import { zhCNApiDocTranslations, zhCNWebSocketDocs } from '@/pages/api-docs/zh-CN';
import { translateSwaggerText } from '@/pages/api-docs/swagger-zh';
import { buildWebSocketEvents } from '@/pages/api-docs/websocket-events';
import { LanguageManager } from '@/utils';

test('normalizes common Chinese locale forms', () => {
  expect(LanguageManager.normalizeLanguage('zh')).toBe('zh-CN');
  expect(LanguageManager.normalizeLanguage('zh_cn')).toBe('zh-CN');
  expect(LanguageManager.normalizeLanguage('zh-CN')).toBe('zh-CN');
  expect(LanguageManager.normalizeLanguage('zh-Hans-CN')).toBe('zh-CN');
  expect(LanguageManager.normalizeLanguage('zh-TW')).toBe('zh-TW');
  expect(LanguageManager.normalizeLanguage('zh-Hant-HK')).toBe('zh-TW');
  expect(LanguageManager.normalizeLanguage('en-US')).toBe('en-US');
});

test('translates common Swagger UI controls to Chinese', () => {
  expect(translateSwaggerText('Try it out')).toBe('试一下');
  expect(translateSwaggerText('Authorize')).toBe('授权');
  expect(translateSwaggerText('Responses')).toBe('响应');
  expect(translateSwaggerText('untouched')).toBe('untouched');
});

test('provides Chinese labels and descriptions for every API section', () => {
  const missing = sections
    .map((section) => section.title)
    .filter(
      (title) =>
        !zhCNApiDocTranslations.tagNames?.[title] ||
        !zhCNApiDocTranslations.tagDescriptions?.[title],
    );
  expect(missing).toEqual([]);
});

test('provides Chinese summaries for every WebSocket event', () => {
  const missing = buildWebSocketEvents(EXAMPLES)
    .map((event) => event.type)
    .filter(
      (type) =>
        !zhCNWebSocketDocs.eventSummaries[type as keyof typeof zhCNWebSocketDocs.eventSummaries],
    );
  expect(missing).toEqual([]);
});

test('provides Chinese summaries for every API operation', () => {
  const missing = sections.flatMap((section) =>
    section.endpoints
      .map((endpoint) => `${endpoint.method} ${endpoint.path}`)
      .filter((key) => !zhCNApiDocTranslations.operationSummaries?.[key]),
  );
  expect(missing).toEqual([]);
});

test('translates every description embedded in the API endpoint registry', () => {
  const sourceDescriptions = new Set<string>();
  const collect = (value: unknown): void => {
    if (Array.isArray(value)) {
      value.forEach(collect);
      return;
    }
    if (typeof value !== 'object' || value === null) return;
    for (const [key, child] of Object.entries(value)) {
      if ((key === 'desc' || key === 'description') && typeof child === 'string' && child) {
        sourceDescriptions.add(child);
      }
      collect(child);
    }
  };
  for (const section of sections) {
    for (const endpoint of section.endpoints) {
      collect(endpoint.params);
      collect(endpoint.responses);
    }
  }

  const missing = [...sourceDescriptions].filter(
    (description) => !zhCNApiDocTranslations.commonDescriptions?.[description],
  );
  expect(missing).toEqual([]);
});

test('translates every long description attached to an API operation', () => {
  const missing = sections.flatMap((section) =>
    section.endpoints
      .filter((endpoint) => endpoint.description)
      .filter(
        (endpoint) =>
          !zhCNApiDocTranslations.descriptions?.[`${endpoint.method} ${endpoint.path}`] &&
          !zhCNApiDocTranslations.commonDescriptions?.[endpoint.description ?? ''],
      )
      .map((endpoint) => `${endpoint.method} ${endpoint.path}`),
  );
  expect(missing).toEqual([]);
});

test('translates every description embedded in generated API schemas', () => {
  const sourceDescriptions = new Set<string>();
  const collect = (value: unknown): void => {
    if (Array.isArray(value)) {
      value.forEach(collect);
      return;
    }
    if (typeof value !== 'object' || value === null) return;
    for (const [key, child] of Object.entries(value)) {
      if (key === 'description' && typeof child === 'string' && child) {
        sourceDescriptions.add(child);
      }
      collect(child);
    }
  };
  collect(SCHEMAS);

  const missing = [...sourceDescriptions].filter(
    (description) => !zhCNApiDocTranslations.commonDescriptions?.[description],
  );
  expect(missing).toEqual([]);
});

test('localizes API documentation labels without changing routes or schemas', () => {
  const source = {
    openapi: '3.0.3',
    info: { title: 'Huzf Panel API', description: 'Panel API description.' },
    tags: [{ name: 'Authentication', description: 'Authentication routes.' }],
    paths: {
      '/login': {
        post: {
          tags: ['Authentication'],
          summary: 'Log in',
          operationId: 'post_login',
          requestBody: { content: { 'application/json': { schema: { type: 'object' } } } },
          responses: { '200': { description: 'Successful response' } },
          'x-websocket-events': [{ type: 'status', summary: 'Server status.' }],
        },
      },
      '/clients/{email}': {
        patch: {
          tags: ['Clients'],
          summary: 'Update client',
          operationId: 'patch_clients_email',
          responses: { '200': { description: 'Successful response' } },
        },
      },
    },
  };

  const localized = localizeApiSpec(source, {
    infoDescription: '面板 API 描述。',
    tagNames: { Authentication: '身份验证', Clients: '客户端' },
    tagDescriptions: { Authentication: '认证接口。', Clients: '客户端接口。' },
    operationSummaries: {
      'POST /login': '登录',
      'PATCH /clients/:email': '更新客户端',
    },
    commonDescriptions: { 'Successful response': '成功响应' },
    websocketEventSummaries: { status: '服务器状态。' },
  });

  expect(localized.info?.description).toBe('面板 API 描述。');
  expect(localized.tags?.[0]?.name).toBe('身份验证');
  expect(localized.tags?.[0]?.description).toBe('认证接口。');
  const loginPath = localized.paths?.['/login'];
  if (!loginPath) throw new Error('localized login path is missing');
  const operation = loginPath.post as Record<string, unknown>;
  expect(operation.summary).toBe('登录');
  expect(operation.tags).toEqual(['身份验证']);
  expect(operation.operationId).toBe('post_login');
  expect(operation.requestBody).toEqual(source.paths?.['/login']?.post.requestBody);
  expect(operation.responses).toEqual({ '200': { description: '成功响应' } });
  expect(operation['x-websocket-events']).toEqual([{ type: 'status', summary: '服务器状态。' }]);
  const clientPath = localized.paths?.['/clients/{email}'];
  if (!clientPath) throw new Error('localized client path is missing');
  const clientOperation = clientPath.patch as Record<string, unknown>;
  expect(clientOperation.summary).toBe('更新客户端');
  expect(source.paths?.['/login']?.post.summary).toBe('Log in');
});
