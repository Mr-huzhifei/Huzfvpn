import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it, vi } from 'vitest';

import GeodataSection from '@/pages/index/GeodataSection';
import { HttpUtil, Msg } from '@/utils';

const STANDARD_SOURCES = [
  {
    url: 'https://github.com/Mr-huzhifei/Huzfvpn-new/releases/download/geodata-latest/geoip.dat',
    file: 'geoip.dat',
  },
  {
    url: 'https://github.com/Mr-huzhifei/Huzfvpn-new/releases/download/geodata-latest/geosite.dat',
    file: 'geosite.dat',
  },
  {
    url: 'https://github.com/Mr-huzhifei/Huzfvpn-new/releases/download/geodata-latest/geoip_IR.dat',
    file: 'geoip_IR.dat',
  },
  {
    url: 'https://github.com/Mr-huzhifei/Huzfvpn-new/releases/download/geodata-latest/geosite_IR.dat',
    file: 'geosite_IR.dat',
  },
  {
    url: 'https://github.com/Mr-huzhifei/Huzfvpn-new/releases/download/geodata-latest/geoip_RU.dat',
    file: 'geoip_RU.dat',
  },
  {
    url: 'https://github.com/Mr-huzhifei/Huzfvpn-new/releases/download/geodata-latest/geosite_RU.dat',
    file: 'geosite_RU.dat',
  },
];

const CUSTOM_SOURCE = {
  url: 'https://example.com/geosite_custom.dat',
  file: 'geosite_custom.dat',
};

afterEach(() => {
  vi.restoreAllMocks();
});

describe('GeodataSection', () => {
  it('adds the standard sources without removing custom sources', async () => {
    vi.spyOn(HttpUtil, 'post').mockResolvedValue(
      new Msg(
        true,
        '',
        JSON.stringify({
          xraySetting: { outbounds: [], geodata: { assets: [CUSTOM_SOURCE] } },
          geodataSources: STANDARD_SOURCES,
        }),
      ),
    );
    const user = userEvent.setup();

    render(<GeodataSection active onBusy={vi.fn()} onClose={vi.fn()} />);

    await screen.findByRole('button', {
      name: 'Use standard sources',
    });
    await waitFor(() =>
      expect(
        (screen.getByRole('button', { name: 'Use standard sources' }) as HTMLButtonElement)
          .disabled,
      ).toBe(false),
    );
    await user.click(screen.getByRole('button', { name: 'Use standard sources' }));

    await waitFor(() => {
      expect(screen.getByDisplayValue(CUSTOM_SOURCE.url)).toBeTruthy();
      for (const source of STANDARD_SOURCES) {
        expect(screen.getByDisplayValue(source.url)).toBeTruthy();
        expect(screen.getByDisplayValue(source.file)).toBeTruthy();
      }
    });
  });

  // xray-core 26.10.29 refuses a scheduled asset whose file is not .dat when it starts.
  it('refuses to save a scheduled asset whose file is not .dat', async () => {
    const post = vi.spyOn(HttpUtil, 'post').mockResolvedValue(
      new Msg(
        true,
        '',
        JSON.stringify({
          xraySetting: {
            outbounds: [],
            geodata: { cron: '0 4 * * *', assets: [CUSTOM_SOURCE] },
          },
          geodataSources: [],
        }),
      ),
    );
    const user = userEvent.setup();

    render(<GeodataSection active onBusy={vi.fn()} onClose={vi.fn()} />);

    const file = await screen.findByDisplayValue(CUSTOM_SOURCE.file);
    await user.clear(file);
    await user.type(file, 'geosite_custom.mmdb');
    await user.click(screen.getByRole('button', { name: 'Save & Restart Xray' }));

    expect(await screen.findByText(/File names must be/)).toBeTruthy();
    expect(screen.queryByText('Save geodata settings?')).toBeNull();
    expect(post).toHaveBeenCalledTimes(1);
  });
});

it('keeps presets available with unrelated routing extensions and supports adding just one', async () => {
  vi.spyOn(HttpUtil, 'post').mockResolvedValue(
    new Msg(
      true,
      '',
      JSON.stringify({
        xraySetting: { routing: { rules: [{ type: 'field', port: 443 }], balancers: null } },
        geodataSources: STANDARD_SOURCES,
      }),
    ),
  );
  const user = userEvent.setup();
  render(<GeodataSection active onBusy={vi.fn()} onClose={vi.fn()} />);
  const input = await screen.findByRole('combobox', { name: 'Add file' });
  await user.click(input);
  await user.click(
    await screen.findByText('geosite_IR.dat', { selector: '.ant-select-item-option-content' }),
  );
  expect(await screen.findByDisplayValue(STANDARD_SOURCES[3]!.url)).toBeTruthy();
  expect(screen.queryByDisplayValue(STANDARD_SOURCES[0]!.url)).toBeNull();
  await user.click(screen.getByRole('button', { name: 'Use standard sources' }));
  expect(screen.getAllByDisplayValue(STANDARD_SOURCES[3]!.url)).toHaveLength(1);
});

it('shows a recoverable error instead of an empty editable template on read failure', async () => {
  vi.spyOn(HttpUtil, 'post')
    .mockResolvedValueOnce(new Msg(true, '', '{'))
    .mockResolvedValueOnce(
      new Msg(true, '', { xraySetting: {}, geodataSources: STANDARD_SOURCES }),
    );
  const user = userEvent.setup();
  render(<GeodataSection active onBusy={vi.fn()} onClose={vi.fn()} />);
  await user.click(await screen.findByRole('button', { name: 'Refresh' }));
  await user.click(await screen.findByRole('button', { name: 'Use standard sources' }));
  expect(await screen.findByDisplayValue(STANDARD_SOURCES[0]!.url)).toBeTruthy();
});

it('saves the schedule without dropping an unfamiliar routing rule or stored options', async () => {
  const routing = { rules: [{ type: 'field', port: 443 }], balancers: null };
  const post = vi
    .spyOn(HttpUtil, 'post')
    .mockResolvedValueOnce(
      new Msg(
        true,
        '',
        JSON.stringify({
          xraySetting: {
            routing,
            geodata: { assets: [CUSTOM_SOURCE], cron: '0 6 * * *', extra: true },
          },
          geodataSources: STANDARD_SOURCES,
        }),
      ),
    )
    .mockResolvedValue(new Msg(true, '', null));
  const user = userEvent.setup();
  render(<GeodataSection active onBusy={vi.fn()} onClose={vi.fn()} />);
  await screen.findByDisplayValue(CUSTOM_SOURCE.url);
  await user.click(screen.getByRole('button', { name: 'Save & Restart Xray' }));
  await user.click(await screen.findByRole('button', { name: 'Confirm' }));
  await waitFor(() => expect(post).toHaveBeenCalledWith('/panel/api/server/restartXrayService'));
  const submitted = post.mock.calls.find(([url]) => url === '/panel/api/xray/update')?.[1] as {
    xraySetting: string;
  };
  expect(JSON.parse(submitted.xraySetting)).toEqual({
    routing,
    geodata: { assets: [CUSTOM_SOURCE], cron: '0 6 * * *', extra: true },
  });
});

it.each([undefined, null, ''])(
  'keeps an existing list unscheduled when cron is %s',
  async (cron) => {
    const source = { ...CUSTOM_SOURCE, extra: 'preserved' };
    const post = vi
      .spyOn(HttpUtil, 'post')
      .mockResolvedValueOnce(
        new Msg(true, '', {
          xraySetting: { geodata: { assets: [source], cron } },
          geodataSources: STANDARD_SOURCES,
        }),
      )
      .mockResolvedValue(new Msg(true, '', null));
    const user = userEvent.setup();
    render(<GeodataSection active onBusy={vi.fn()} onClose={vi.fn()} />);
    await screen.findByDisplayValue(source.url);
    expect((screen.getByPlaceholderText('0 4 * * *') as HTMLInputElement).value).toBe('');
    await user.click(screen.getByRole('button', { name: 'Save & Restart Xray' }));
    await user.click(await screen.findByRole('button', { name: 'Confirm' }));
    await waitFor(() => expect(post).toHaveBeenCalledWith('/panel/api/server/restartXrayService'));
    const submitted = post.mock.calls.find(([url]) => url === '/panel/api/xray/update')?.[1] as {
      xraySetting: string;
    };
    expect(JSON.parse(submitted.xraySetting).geodata).toEqual({ assets: [source] });
  },
);
