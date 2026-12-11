import { useMemo } from 'react';
import { useTranslation } from 'react-i18next';

import { useGeodataCategories } from '@/api/queries/useGeodata';
import type { GeoCategory, GeoKind } from '@/generated/types';
import { countryFlag, countryName } from '@/lib/country';

export interface GeoCountryOption {
  label: string;
  value: string;
}

export function countryOptionsFromCategories(
  categories: readonly GeoCategory[],
  kind: GeoKind,
  locale: string,
): GeoCountryOption[] {
  const prefix = kind === 'ip' ? 'geoip' : 'geosite';
  const uniqueCodes = new Set(
    categories
      .map((category) => category.code)
      .filter((code) => /^[a-z]{2}$/i.test(code))
      .map((code) => code.toLowerCase()),
  );
  return [...uniqueCodes]
    .map((code) => ({
      label: `${countryFlag(code)} ${countryName(code, locale) || code.toUpperCase()}`,
      value: `${prefix}:${code}`,
    }))
    .sort((left, right) => left.label.localeCompare(right.label, locale));
}

export function mergeCountryOptions(
  curated: readonly GeoCountryOption[],
  dynamic: readonly GeoCountryOption[],
): GeoCountryOption[] {
  const known = new Set(curated.map(({ value }) => value));
  return [...curated, ...dynamic.filter(({ value }) => !known.has(value))];
}

export function useGeoCountryOptions(kind: GeoKind, curated: readonly GeoCountryOption[]) {
  const { i18n } = useTranslation();
  const file = kind === 'ip' ? 'geoip.dat' : 'geosite.dat';
  const categories = useGeodataCategories(file, '', true);
  const locale = i18n.resolvedLanguage || i18n.language;
  const dynamic = useMemo(
    () => countryOptionsFromCategories(categories.data?.items ?? [], kind, locale),
    [categories.data?.items, kind, locale],
  );
  return useMemo(() => mergeCountryOptions(curated, dynamic), [curated, dynamic]);
}
