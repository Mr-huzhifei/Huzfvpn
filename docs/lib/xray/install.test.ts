import { describe, it, expect } from 'vitest';
import {
  buildScriptCommand,
  buildDockerRun,
  buildDockerCompose,
  type InstallOptions,
} from './install';

const base: InstallOptions = {
  method: 'script',
  version: '',
  enableFail2ban: true,
  panelPort: '',
  webBasePath: '',
};

describe('buildScriptCommand', () => {
  const installer = 'https://raw.githubusercontent.com/Mr-huzhifei/Huzfvpn-new/main/install.sh';

  it('generates the Huzf installer command for the latest stable release', () => {
    expect(buildScriptCommand(base)).toBe(`bash <(curl -Ls ${installer})`);
  });

  it('pins a Huzf release by passing its tag to the installer', () => {
    expect(buildScriptCommand({ ...base, version: 'v2.0.0' })).toBe(
      `bash <(curl -Ls ${installer}) v2.0.0`,
    );
  });

  it('selects Huzf dev-latest when requested', () => {
    expect(buildScriptCommand({ ...base, version: 'dev-latest' })).toBe(
      `bash <(curl -Ls ${installer}) dev-latest`,
    );
  });

  it('rejects shell syntax instead of embedding it in the install command', () => {
    expect(buildScriptCommand({ ...base, version: 'v2.0.0; touch /tmp/pwned' })).toBe(
      '# Use a release tag such as v2.0.0, or dev-latest.',
    );
  });
});

describe('buildDockerRun', () => {
  it('generates a Huzf container command with the selected port and data paths', () => {
    const cmd = buildDockerRun({ ...base, panelPort: '8443', webBasePath: '/panel' });
    expect(cmd).toContain('ghcr.io/mr-huzhifei/huzfvpn-new:latest');
    expect(cmd).toContain('-e HUZF_ENABLE_FAIL2BAN=true');
    expect(cmd).toContain("-e HUZF_PORT='8443'");
    expect(cmd).toContain("-e HUZF_INIT_WEB_BASE_PATH='/panel'");
    expect(cmd).toContain('-v "$PWD/db:/etc/huzf"');
    expect(cmd).toContain('-v "$PWD/acme:/root/.acme.sh"');
    expect(cmd).toContain('-p 127.0.0.1:8443:8443');
    expect(cmd).toContain('--cap-add=NET_ADMIN');
    expect(cmd).toContain('--cap-add=NET_RAW');
    expect(cmd).not.toContain('--network=host');
  });

  it('selects the requested release image for a pinned Docker version', () => {
    const cmd = buildDockerRun({ ...base, version: 'v2.0.0' });
    expect(cmd).toContain('ghcr.io/mr-huzhifei/huzfvpn-new:v2.0.0');
  });

  it('rejects a nonnumeric or out-of-range published port', () => {
    expect(buildDockerRun({ ...base, panelPort: '8080;touch /tmp/pwned' })).toBe(
      '# Panel port must be a number between 1 and 65535.',
    );
    expect(buildDockerCompose({ ...base, panelPort: '65536' })).toBe(
      '# Panel port must be a number between 1 and 65535.',
    );
  });

  it('rejects dev-latest for Docker because no rolling Docker image is published', () => {
    const cmd = buildDockerRun({ ...base, version: 'dev-latest' });
    expect(cmd).toBe(
      '# Docker images require a stable release tag such as 2.0.0; dev-latest is available only with script installs.',
    );
  });

  it('uses the default panel port and omits unnecessary capabilities when Fail2ban is off', () => {
    const cmd = buildDockerRun({ ...base, enableFail2ban: false });
    expect(cmd).toContain('-p 127.0.0.1:2053:2053');
    expect(cmd).toContain('-e HUZF_ENABLE_FAIL2BAN=false');
    expect(cmd).not.toContain('--cap-add');
    expect(cmd).not.toContain('HUZF_PORT');
    expect(cmd).not.toContain('HUZF_INIT_WEB_BASE_PATH');
  });
});

describe('buildDockerCompose', () => {
  it('generates a Huzf Compose service with published ports and persistent paths', () => {
    const yaml = buildDockerCompose({ ...base, panelPort: '2096', webBasePath: '/panel' });
    expect(yaml).toContain('image: ghcr.io/mr-huzhifei/huzfvpn-new:latest');
    expect(yaml).toContain("- '127.0.0.1:2096:2096'");
    expect(yaml).toContain("HUZF_PORT: '2096'");
    expect(yaml).toContain('HUZF_INIT_WEB_BASE_PATH: "/panel"');
    expect(yaml).toContain('- ./db/:/etc/huzf/');
    expect(yaml).toContain('- ./acme/:/root/.acme.sh/');
    expect(yaml).toContain('- NET_ADMIN');
    expect(yaml).toContain('- NET_RAW');
    expect(yaml).not.toContain('network_mode: host');
  });

  it('does not grant network capabilities when Fail2ban is disabled', () => {
    const yaml = buildDockerCompose({ ...base, enableFail2ban: false });
    expect(yaml).not.toContain('cap_add:');
    expect(yaml).toContain("HUZF_ENABLE_FAIL2BAN: 'false'");
    expect(yaml).not.toContain('NET_ADMIN');
    expect(yaml).not.toContain('NET_RAW');
  });
});
