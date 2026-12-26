export const appName = 'Huzf';
export const appTagline = 'Self-hosted panel for managing proxy services and clients';

export const docsRoute = '/docs';
export const docsImageRoute = '/og/docs';
export const docsContentRoute = '/llms.mdx/docs';

export const productRepo = {
  user: 'Mr-huzhifei',
  repo: 'Huzfvpn-new',
  branch: 'main',
};

export const gitConfig = {
  user: productRepo.user,
  repo: productRepo.repo,
  branch: productRepo.branch,
  docsDir: 'docs/content/docs',
};

export const productRepoUrl = `https://github.com/${productRepo.user}/${productRepo.repo}`;

export const siteUrl = process.env.NEXT_PUBLIC_SITE_URL || 'https://mr-huzhifei.github.io';
