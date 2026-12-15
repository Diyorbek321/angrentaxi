/**
 * Manzil qidiruvi uchun admin qo'shadigan joylar (backend
 * modules/routing, `places` jadvali) — turlar, forma tekshiruvi.
 *
 * Tekshiruv backend DTO (`routing/dto/place.dto.ts`) qoidalarining nusxasi:
 * admin xatoni maydonning o'zida ko'rsin. Server baribir o'zi tekshiradi.
 */

import { t } from '@/locales';

/** Backend `PLACE_KINDS` bilan bir xil tartibda. */
export const PLACE_KINDS = [
  'market',
  'health',
  'pharmacy',
  'school',
  'kindergarten',
  'college',
  'bank',
  'fuel',
  'station',
  'police',
  'worship',
  'food',
  'post',
  'hotel',
  'shop',
  'store',
  'area',
  'street',
  'cemetery',
  'government',
  'leisure',
  'place',
] as const;

export type PlaceKind = (typeof PLACE_KINDS)[number];

/** Backend `ANGREN_BOUNDS` — undan tashqaridagi nuqta rad etiladi. */
export const ANGREN_BOUNDS = { minLat: 40.8, maxLat: 41.2, minLng: 69.8, maxLng: 70.5 } as const;

export const PLACE_NAME_MAX = 160;
export const PLACE_STREET_MAX = 200;
export const PLACE_ALT_NAMES_MAX = 20;

export interface ManagedPlace {
  id: string;
  name: string;
  altNames: string[];
  kind: string;
  street: string | null;
  lat: number;
  lng: number;
  isActive: boolean;
  createdAt: string;
  updatedAt: string;
}

export interface ManagedPlacePage {
  items: ManagedPlace[];
  total: number;
  page: number;
  limit: number;
}

export interface PlaceForm {
  name: string;
  altNames: string[];
  kind: string;
  street: string | null;
  lat: number;
  lng: number;
  isActive: boolean;
}

export type PlaceFormErrors = Partial<Record<keyof PlaceForm, string>>;

/** Joy turi yorlig'i joriy tilda; noma'lum kod o'zicha ko'rinadi. */
export function placeKindLabel(kind: string): string {
  return (t().places.kinds as Record<string, string>)[kind] ?? kind;
}

/** "a, b ,, b" → ["a", "b"]: bo'shlari tashlanadi, takrorlar bitta qoladi. */
export function parseAltNames(raw: string): string[] {
  const names = raw
    .split(/[,\n;]+/)
    .map((name) => name.trim())
    .filter((name) => name.length > 0);
  return names.filter((name, i) => names.indexOf(name) === i);
}

/**
 * Xaritadan nusxalangan juftlik: "41.0105, 70.0795", "41.0105 70.0795",
 * "41,0105; 70,0795" (vergulli o'nlik). Juftlik bo'lmasa — `null`.
 */
export function parseCoordinatePair(raw: string): { lat: number; lng: number } | null {
  const text = raw.trim();
  // Avval aniq ajratuvchi (vergul+bo'shliq, nuqta-vergul, bo'shliq), keyin oddiy vergul.
  // "41,0105" — bitta vergulli o'nlik son, juftlik emas: bo'shliqsiz vergul
  // faqat ikkala qism nuqtali bo'lsa ajratuvchi hisoblanadi.
  const parts = /[;\s]/.test(text)
    ? text.split(/\s*;\s*|,\s+|\s+/).filter(Boolean)
    : text.split(',');
  if (parts.length !== 2) return null;
  if (!/[;\s]/.test(text) && !parts.every((part) => part.includes('.'))) return null;
  const [lat, lng] = parts.map((part) => Number(part.replace(',', '.')));
  if (!Number.isFinite(lat) || !Number.isFinite(lng)) return null;
  return { lat, lng };
}

/** Matn maydonidan son: "41,0105" ham qabul qilinadi; bo'sh — NaN. */
export function parseCoordinate(raw: string): number {
  const text = raw.trim().replace(',', '.');
  return text === '' ? Number.NaN : Number(text);
}

export function isInAngren(lat: number, lng: number): boolean {
  return (
    lat >= ANGREN_BOUNDS.minLat &&
    lat <= ANGREN_BOUNDS.maxLat &&
    lng >= ANGREN_BOUNDS.minLng &&
    lng <= ANGREN_BOUNDS.maxLng
  );
}

/** Bo'sh obyekt — forma to'g'ri. */
export function validatePlaceForm(form: PlaceForm): PlaceFormErrors {
  const v = t().places.validation;
  const errors: PlaceFormErrors = {};
  const name = form.name.trim();
  if (name.length < 2) errors.name = v.nameShort;
  else if (name.length > PLACE_NAME_MAX) errors.name = v.nameLong(PLACE_NAME_MAX);

  if (form.altNames.length > PLACE_ALT_NAMES_MAX) errors.altNames = v.altNamesMax(PLACE_ALT_NAMES_MAX);
  else if (form.altNames.some((n) => n.length > PLACE_NAME_MAX)) errors.altNames = v.nameLong(PLACE_NAME_MAX);

  if (!(PLACE_KINDS as readonly string[]).includes(form.kind)) errors.kind = v.kindRequired;
  if (form.street && form.street.length > PLACE_STREET_MAX) errors.street = v.streetLong(PLACE_STREET_MAX);

  const swapped = isInAngren(form.lng, form.lat);
  if (!Number.isFinite(form.lat)) errors.lat = v.latRequired;
  else if (form.lat < ANGREN_BOUNDS.minLat || form.lat > ANGREN_BOUNDS.maxLat)
    errors.lat = swapped ? v.swapped : v.latRange(ANGREN_BOUNDS.minLat, ANGREN_BOUNDS.maxLat);
  if (!Number.isFinite(form.lng)) errors.lng = v.lngRequired;
  else if (form.lng < ANGREN_BOUNDS.minLng || form.lng > ANGREN_BOUNDS.maxLng)
    errors.lng = swapped ? v.swapped : v.lngRange(ANGREN_BOUNDS.minLng, ANGREN_BOUNDS.maxLng);
  return errors;
}

/** Joyni xaritada tekshirish havolasi (OSM — tashqi kalitsiz). */
export function mapUrl(lat: number, lng: number): string {
  return `https://www.openstreetmap.org/?mlat=${lat}&mlon=${lng}#map=18/${lat}/${lng}`;
}
