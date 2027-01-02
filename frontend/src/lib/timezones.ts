export interface TimeZoneOption {
  value: string;
  label: string;
}

export const COMMON_TIMEZONES: readonly TimeZoneOption[] = [
  { value: 'Asia/Shanghai', label: 'Asia/Shanghai (UTC+8)' },
  { value: 'Local', label: 'Local' },
  { value: 'UTC', label: 'UTC' },
  { value: 'Asia/Hong_Kong', label: 'Asia/Hong_Kong (UTC+8)' },
  { value: 'Asia/Taipei', label: 'Asia/Taipei (UTC+8)' },
  { value: 'Asia/Singapore', label: 'Asia/Singapore (UTC+8)' },
  { value: 'Asia/Tokyo', label: 'Asia/Tokyo (UTC+9)' },
  { value: 'Asia/Seoul', label: 'Asia/Seoul (UTC+9)' },
  { value: 'Europe/London', label: 'Europe/London' },
  { value: 'Europe/Berlin', label: 'Europe/Berlin' },
  { value: 'Europe/Moscow', label: 'Europe/Moscow' },
  { value: 'America/New_York', label: 'America/New_York' },
  { value: 'America/Los_Angeles', label: 'America/Los_Angeles' },
  { value: 'Australia/Sydney', label: 'Australia/Sydney' },
];

type IntlWithSupportedValues = typeof Intl & {
  supportedValuesOf?: (key: 'timeZone') => string[];
};

export function getTimeZoneOptions(supported?: readonly string[]): TimeZoneOption[] {
  const options: TimeZoneOption[] = [...COMMON_TIMEZONES];
  const seen = new Set(options.map((option) => option.value));
  let all = supported;
  if (!all) {
    try {
      const intl = Intl as IntlWithSupportedValues;
      all = intl.supportedValuesOf ? intl.supportedValuesOf('timeZone') : [];
    } catch {
      all = [];
    }
  }
  for (const tz of all) {
    if (!seen.has(tz)) {
      seen.add(tz);
      options.push({ value: tz, label: tz });
    }
  }
  return options;
}

export function filterTimeZoneOption(
  input: string,
  option?: { value?: string | number | null; label?: unknown },
  knownValues?: ReadonlySet<string>,
): boolean {
  const trimmed = input.trim();
  if (!trimmed || knownValues?.has(trimmed)) return true;
  const query = trimmed.toLowerCase();
  const value = String(option?.value ?? '').toLowerCase();
  const label = typeof option?.label === 'string' ? option.label.toLowerCase() : '';
  return value.includes(query) || label.includes(query);
}
