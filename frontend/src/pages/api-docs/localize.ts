export interface ApiDocTranslations {
  infoTitle?: string;
  infoDescription?: string;
  tagNames?: Record<string, string>;
  tagDescriptions?: Record<string, string>;
  operationSummaries?: Record<string, string>;
  descriptions?: Record<string, string>;
  commonDescriptions?: Record<string, string>;
  websocketEventSummaries?: Record<string, string>;
}

export interface OpenApiDocument extends Record<string, unknown> {
  info?: Record<string, unknown>;
  tags?: Array<Record<string, unknown>>;
  paths?: Record<string, unknown>;
}

const methods = ['get', 'put', 'post', 'delete', 'options', 'head', 'patch', 'trace'];

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value);
}

function localizeDescriptions(value: unknown, descriptions: Record<string, string>): void {
  if (Array.isArray(value)) {
    value.forEach((item) => localizeDescriptions(item, descriptions));
    return;
  }
  if (!isRecord(value)) return;

  for (const [key, child] of Object.entries(value)) {
    if (key === 'description' && typeof child === 'string' && descriptions[child]) {
      value[key] = descriptions[child];
    } else {
      localizeDescriptions(child, descriptions);
    }
  }
}

export function localizeApiSpec<T extends OpenApiDocument>(
  source: T,
  translations: ApiDocTranslations,
): T {
  const localized = structuredClone(source);
  const normalizeRouteTranslations = (entries: Record<string, string>) =>
    new Map(
      Object.entries(entries).map(([key, value]) => {
        const separator = key.indexOf(' ');
        const method = key.slice(0, separator).toUpperCase();
        const path = key.slice(separator + 1).replace(/:([A-Za-z_][A-Za-z0-9_]*)/g, '{$1}');
        return [`${method} ${path}`, value];
      }),
    );
  const summaryTranslations = normalizeRouteTranslations(translations.operationSummaries ?? {});
  const descriptionTranslations = normalizeRouteTranslations(translations.descriptions ?? {});

  if (isRecord(localized.info)) {
    if (translations.infoTitle) localized.info.title = translations.infoTitle;
    if (translations.infoDescription) localized.info.description = translations.infoDescription;
  }

  for (const tag of localized.tags ?? []) {
    if (typeof tag.name === 'string') {
      const originalName = tag.name;
      if (translations.tagNames?.[originalName]) tag.name = translations.tagNames[originalName];
      if (translations.tagDescriptions?.[originalName]) {
        tag.description = translations.tagDescriptions[originalName];
      }
    }
  }

  for (const [path, pathItem] of Object.entries(localized.paths ?? {})) {
    if (!isRecord(pathItem)) continue;
    for (const method of methods) {
      const operation = pathItem[method];
      if (!isRecord(operation)) continue;
      const summaryKey = `${method.toUpperCase()} ${path}`;
      const translatedSummary = summaryTranslations.get(summaryKey);
      if (translatedSummary) operation.summary = translatedSummary;
      const translatedDescription = descriptionTranslations.get(summaryKey);
      if (translatedDescription && typeof operation.description === 'string') {
        operation.description = translatedDescription;
      }
      if (Array.isArray(operation.tags)) {
        operation.tags = operation.tags.map((tag) =>
          typeof tag === 'string' ? (translations.tagNames?.[tag] ?? tag) : tag,
        );
      }
      const events = operation['x-websocket-events'];
      if (Array.isArray(events)) {
        for (const event of events) {
          if (isRecord(event) && typeof event.type === 'string') {
            const summary = translations.websocketEventSummaries?.[event.type];
            if (summary) event.summary = summary;
          }
        }
      }
    }
  }

  localizeDescriptions(localized, translations.commonDescriptions ?? {});
  return localized;
}
