/** `scripts/build-places.py` yozgan bitta joy (qisqa kalitlar — fayl kichik bo'lsin). */
export interface RawPlace {
  /** Asosiy nom (OSM `name:uz`, bo'lmasa `name`). */
  n: string;
  /** Boshqa nomlar: ruscha, eski, rasmiy. */
  a: string[];
  /** Tur kodi: market, health, school, street, area, ... */
  k: string;
  /** Ko'cha va uy raqami (bo'lsa). */
  s: string;
  lat: number;
  lng: number;
}

export interface PlaceSuggestion {
  name: string;
  /** Tur va ko'cha: "Maktab · Navoiy ko'chasi 12". */
  subtitle: string;
  kind: string;
  lat: number;
  lng: number;
}

/**
 * Joy turlari kodlari — `build-places.py` yozadiganlari bilan bir xil.
 * Admin qo'shgan joy ham shulardan birini oladi (DTO tekshiradi), aks holda
 * qidiruvda "bozor" so'zi uni turi bo'yicha topa olmasdi.
 */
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

/**
 * Angren atrofi (taxminan): admin kiritgan koordinata shu to'rtburchakdan
 * chiqsa — rad etiladi. Ko'pincha lat/lng almashib ketgan yoki boshqa
 * shahar nuqtasi yopishtirilgan bo'ladi.
 */
export const ANGREN_BOUNDS = {
  minLat: 40.8,
  maxLat: 41.2,
  minLng: 69.8,
  maxLng: 70.5,
} as const;
