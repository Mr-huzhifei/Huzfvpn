export type InstallMethod = 'script' | 'docker';

export interface InstallOptions {
  method: InstallMethod;
  version: string;
  enableFail2ban: boolean;
  panelPort: string;
  webBasePath: string;
}

const REPO_RAW = 'https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install.sh';
const IMAGE = 'ghcr.io/mr-huzhifei/huzfvpn-new';
const RELEASE_TAG = /^v?\d+\.\d+\.\d+$/;

function normalizedVersion(version: string): string {
  return version.trim();
}

function imageForVersion(version: string): string {
  const tag = normalizedVersion(version);
  if (!tag || tag.toLowerCase() === 'latest') return `${IMAGE}:latest`;
  if (!RELEASE_TAG.test(tag)) {
    return '# Docker images require a stable release tag such as 2.0.0; dev-latest is available only with script installs.';
  }
  return `${IMAGE}:${tag}`;
}

function shellQuote(value: string): string {
  return `'${value.replaceAll("'", "'\\''")}'`;
}

function validPort(port: string): boolean {
  if (!/^\d+$/.test(port)) return false;
  const value = Number(port);
  return value >= 1 && value <= 65535;
}

function panelPort(options: InstallOptions): string {
  return options.panelPort.trim() || '2053';
}

function fail2banCapabilities(options: InstallOptions): string[] {
  return options.enableFail2ban ? ['  --cap-add=NET_ADMIN', '  --cap-add=NET_RAW'] : [];
}

export function buildScriptCommand(options: InstallOptions): string {
  const version = normalizedVersion(options.version);
  if (!version || version.toLowerCase() === 'latest') {
    return `bash <(curl -Ls ${REPO_RAW})`;
  }
  if (version !== 'dev-latest' && !RELEASE_TAG.test(version)) {
    return '# Use a release tag such as v2.0.0, or dev-latest.';
  }
  return `bash <(curl -Ls ${REPO_RAW}) ${version}`;
}

export function buildDockerRun(options: InstallOptions): string {
  const port = panelPort(options);
  const image = imageForVersion(options.version);
  if (image.startsWith('#')) return image;
  if (!validPort(port)) return '# Panel port must be a number between 1 and 65535.';

  const lines = [
    'docker run -d',
    ...fail2banCapabilities(options),
    `  -e HUZF_ENABLE_FAIL2BAN=${options.enableFail2ban ? 'true' : 'false'}`,
  ];
  if (options.panelPort.trim()) lines.push(`  -e HUZF_PORT=${shellQuote(port)}`);
  if (options.webBasePath.trim())
    lines.push(`  -e HUZF_INIT_WEB_BASE_PATH=${shellQuote(options.webBasePath.trim())}`);
  lines.push(
    `  -v "$PWD/db:/etc/huzf"`,
    `  -v "$PWD/cert:/root/cert"`,
    `  -v "$PWD/acme:/root/.acme.sh"`,
    `  -p 127.0.0.1:${port}:${port}`,
    `  --restart=unless-stopped`,
    `  --name huzf`,
    `  ${image}`,
  );
  return lines.join(' \\\n');
}

export function buildDockerCompose(options: InstallOptions): string {
  const port = panelPort(options);
  const image = imageForVersion(options.version);
  if (image.startsWith('#')) return image;
  if (!validPort(port)) return '# Panel port must be a number between 1 and 65535.';

  const lines = [
    'services:',
    '  huzf:',
    `    image: ${image}`,
    '    container_name: huzf',
    '    restart: unless-stopped',
  ];
  if (options.enableFail2ban) {
    lines.push('    cap_add:', '      - NET_ADMIN', '      - NET_RAW');
  }
  lines.push(
    '    volumes:',
    '      - ./db/:/etc/huzf/',
    '      - ./cert/:/root/cert/',
    '      - ./acme/:/root/.acme.sh/',
    '    ports:',
    `      - '127.0.0.1:${port}:${port}'`,
    '    environment:',
    `      HUZF_ENABLE_FAIL2BAN: '${options.enableFail2ban ? 'true' : 'false'}'`,
  );
  if (options.panelPort.trim()) lines.push(`      HUZF_PORT: '${port}'`);
  if (options.webBasePath.trim())
    lines.push(`      HUZF_INIT_WEB_BASE_PATH: ${JSON.stringify(options.webBasePath.trim())}`);
  return lines.join('\n');
}
