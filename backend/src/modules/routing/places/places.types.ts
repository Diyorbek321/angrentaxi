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
