import { describe, expect, it } from 'vitest';

import { COMMON_TIMEZONES, filterTimeZoneOption, getTimeZoneOptions } from '@/lib/timezones';

describe('timezones helpers', () => {
  it('places Asia/Shanghai first and appends deduplicated supported timezones', () => {
    const options = getTimeZoneOptions(['Asia/Shanghai', 'Asia/Chongqing', 'Pacific/Auckland']);

    expect(options[0]).toEqual({ value: 'Asia/Shanghai', label: 'Asia/Shanghai (UTC+8)' });
    expect(options.some((o) => o.value === 'Local')).toBe(true);
    expect(options.some((o) => o.value === 'UTC')).toBe(true);
    expect(options.filter((o) => o.value === 'Asia/Shanghai')).toHaveLength(1);
    expect(options.slice(-2)).toEqual([
      { value: 'Asia/Chongqing', label: 'Asia/Chongqing' },
      { value: 'Pacific/Auckland', label: 'Pacific/Auckland' },
    ]);
  });

  it('keeps all presets open for empty or exact matches and filters partial queries', () => {
    const known = new Set(COMMON_TIMEZONES.map((o) => o.value));
    const shanghai = COMMON_TIMEZONES[0];
    const tokyo = COMMON_TIMEZONES.find((o) => o.value === 'Asia/Tokyo');

    expect(filterTimeZoneOption('', shanghai, known)).toBe(true);
    expect(filterTimeZoneOption('Local', shanghai, known)).toBe(true);
    expect(filterTimeZoneOption('Asia/Shanghai', tokyo, known)).toBe(true);
    expect(filterTimeZoneOption('shanghai', shanghai, known)).toBe(true);
    expect(filterTimeZoneOption('utc+8', shanghai, known)).toBe(true);
    expect(filterTimeZoneOption('shanghai', tokyo, known)).toBe(false);
  });
});
