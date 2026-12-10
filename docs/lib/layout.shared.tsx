import type { BaseLayoutProps } from 'fumadocs-ui/layouts/shared';
import { Logo } from '@/components/logo';
import { DocsThemeSwitch } from '@/components/theme-switch';
import { i18n } from './i18n';
import { localePath } from './locale-path';
import { appName, productRepoUrl } from './shared';
import { getSiteMessages } from './site-i18n';

// Build locale-aware shared layout options. With `hideLocale: 'default-locale'`,
// English URLs have no prefix while other locales are prefixed (`/fa`, `/ru`, `/zh`).
export function baseOptions(lang: string): BaseLayoutProps {
  const docsHome = localePath(lang, i18n.defaultLanguage, '/docs');
  const homePath = localePath(lang, i18n.defaultLanguage, '/');
  const m = getSiteMessages(lang);

  return {
    slots: {
      themeSwitch: DocsThemeSwitch,
    },
    nav: {
      title: (
        <span className="inline-flex items-center gap-2 font-semibold">
          <Logo className="h-6" />
          {appName}
        </span>
      ),
      url: homePath,
    },
    githubUrl: productRepoUrl,
    links: [
      {
        text: m.documentation,
        url: docsHome,
        active: 'nested-url',
      },
    ],
  };
}
