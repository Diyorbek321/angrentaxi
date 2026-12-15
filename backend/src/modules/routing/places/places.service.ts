import { Injectable } from '@nestjs/common';
import { ANGREN_PLACES } from './angren-places.data';
import { PlaceSuggestion, RawPlace } from './places.types';

/**
 * Angren ichidagi manzil qidiruvi.
 *
 * Telefon geokoderi (Apple/Google) Angrendagi bozor, maktab, kasalxonani
 * deyarli bilmaydi — "bozor" so'rovi bo'sh qaytardi. Bu xizmat OSM'dan
 * olingan ro'yxat (`scripts/build-places.py`) bo'yicha xotirada qidiradi:
 * lotin/kirill, o'/o‘/oʻ, x/h, q/k farqlari bir xil deb olinadi va "bozor",
 * "kasalxona", "maktab" kabi so'zlar joy turiga ham mos keladi.
 */

const CYRILLIC: Record<string, string> = {
  а: 'a', б: 'b', в: 'v', г: 'g', д: 'd', е: 'e', ё: 'yo', ж: 'j', з: 'z', и: 'i',
  й: 'y', к: 'k', л: 'l', м: 'm', н: 'n', о: 'o', п: 'p', р: 'r', с: 's', т: 't',
  у: 'u', ф: 'f', х: 'h', ц: 's', ч: 'ch', ш: 'sh', щ: 'sh', ъ: '', ы: 'i', ь: '',
  э: 'e', ю: 'yu', я: 'ya', ў: 'o', қ: 'k', ғ: 'g', ҳ: 'h',
};

/** Qidiruv uchun yagona ko'rinish: kichik lotin harflar, belgilarsiz. */
export function normalizeForSearch(text: string): string {
  let out = '';
  for (const ch of text.toLowerCase()) {
    out += CYRILLIC[ch] ?? ch;
  }
  return out
    .replace(/['‘’ʻʼ`´"«»]/g, '')
    .replace(/x/g, 'h')
    .replace(/q/g, 'k')
    .replace(/dj/g, 'j')
    .replace(/ts/g, 's')
    .replace(/ye/g, 'e')
    .replace(/[^a-z0-9/№]+/g, ' ')
    .trim();
}

/** So'rovdagi so'z → joy turlari. Kalitlar allaqachon normallashtirilgan. */
const KIND_WORDS: Array<[string[], string[]]> = [
  [['bozor', 'rinok', 'bazar', 'barahol'], ['market']],
  [['kasalhona', 'shifohona', 'bolnis', 'bolnitsa', 'poliklinik', 'klinik', 'stomatolog', 'doktor', 'vrach', 'tibbiyot'], ['health']],
  [['dorihona', 'apteka'], ['pharmacy']],
  [['maktab', 'shkola', 'shkol'], ['school']],
  [['bogcha', 'detskiy', 'detsad', 'sad'], ['kindergarten']],
  [['kollej', 'kolledj', 'lisey', 'litsey', 'tehnikum', 'institut', 'universitet'], ['college']],
  [['bank', 'bankomat'], ['bank']],
  [['zapravka', 'yokilgi', 'azs', 'metan', 'propan', 'benzin'], ['fuel']],
  [['vokzal', 'avtovokzal', 'avtostansiya', 'stansiya', 'stansiy'], ['station']],
  [['militsiya', 'milisiya', 'politsiya', 'polisiya', 'iib', 'gai', 'yhhb'], ['police']],
  [['masjid', 'mechet', 'serkov', 'tserkov'], ['worship']],
  [['kafe', 'restoran', 'oshhona', 'choyhona', 'stolovaya', 'fastfud'], ['food']],
  [['mehmonhona', 'gostinisa', 'otel', 'hotel'], ['hotel']],
  [['pochta'], ['post']],
  [['dokon', 'magazin', 'supermarket', 'market'], ['shop', 'store']],
  [['mahalla', 'mavze', 'kvartal', 'kishlok', 'posyolok'], ['area']],
  [['kocha', 'ulisa', 'prospekt'], ['street']],
  [['kabriston', 'kladbishe'], ['cemetery']],
  [['hokimiyat', 'hokimlik'], ['government']],
];

const KIND_LABELS: Record<string, { uz: string; ru: string }> = {
  market: { uz: 'Bozor', ru: 'Рынок' },
  health: { uz: 'Tibbiyot', ru: 'Медицина' },
  pharmacy: { uz: 'Dorixona', ru: 'Аптека' },
  school: { uz: 'Maktab', ru: 'Школа' },
  kindergarten: { uz: "Bog'cha", ru: 'Детский сад' },
  college: { uz: "Ta'lim muassasasi", ru: 'Учебное заведение' },
  bank: { uz: 'Bank', ru: 'Банк' },
  fuel: { uz: "Yoqilg'i quyish shoxobchasi", ru: 'Заправка' },
  station: { uz: 'Vokzal', ru: 'Вокзал' },
  police: { uz: 'IIB', ru: 'Полиция' },
  worship: { uz: 'Masjid', ru: 'Мечеть' },
  food: { uz: 'Kafe, restoran', ru: 'Кафе, ресторан' },
  post: { uz: 'Pochta', ru: 'Почта' },
  hotel: { uz: 'Mehmonxona', ru: 'Гостиница' },
  shop: { uz: "Do'kon", ru: 'Магазин' },
  store: { uz: "Do'kon", ru: 'Магазин' },
  area: { uz: 'Hudud', ru: 'Район' },
  street: { uz: "Ko'cha", ru: 'Улица' },
  cemetery: { uz: 'Qabriston', ru: 'Кладбище' },
  government: { uz: 'Davlat idorasi', ru: 'Госучреждение' },
  leisure: { uz: 'Dam olish joyi', ru: 'Отдых' },
  place: { uz: 'Joy', ru: 'Место' },
};

interface IndexedPlace {
  raw: RawPlace;
  /** Barcha nomlar normallashtirilgan, bitta qatorda. */
  text: string;
  words: string[];
}

export interface PlaceSearchOptions {
  limit?: number;
  lat?: number;
  lng?: number;
  lang?: 'uz' | 'ru';
}

@Injectable()
export class PlacesService {
  private readonly index: IndexedPlace[];

  constructor() {
    this.index = ANGREN_PLACES.map((raw) => {
      const text = [raw.n, ...raw.a].map(normalizeForSearch).join(' | ');
      return { raw, text, words: text.split(/[ |]+/).filter(Boolean) };
    });
  }

  search(query: string, options: PlaceSearchOptions = {}): PlaceSuggestion[] {
    const q = normalizeForSearch(query);
    const tokens = q.split(' ').filter(Boolean);
    if (tokens.length === 0) return [];
    const limit = Math.min(Math.max(options.limit ?? 8, 1), 20);

    const scored: Array<{ place: IndexedPlace; score: number }> = [];
    for (const place of this.index) {
      const score = this.score(place, q, tokens);
      if (score <= 0) continue;
      const distanceKm =
        options.lat != null && options.lng != null
          ? haversineKm(options.lat, options.lng, place.raw.lat, place.raw.lng)
          : 0;
      // Masofa faqat teng mosliklar orasida tartib beradi.
      scored.push({ place, score: score - Math.min(distanceKm, 15) });
    }
    scored.sort((a, b) => b.score - a.score);
    return scored.slice(0, limit).map(({ place }) => this.toSuggestion(place.raw, options.lang ?? 'uz'));
  }

  /**
   * 0 — mos emas. Har bir so'z nomda (so'z boshi yoki ichida) yoki joy
   * turida topilishi shart.
   */
  private score(place: IndexedPlace, q: string, tokens: string[]): number {
    let total = 0;
    for (const token of tokens) {
      let best = 0;
      if (place.words.some((w) => w === token)) best = 30;
      else if (place.words.some((w) => w.startsWith(token))) best = 22;
      else if (token.length >= 3 && place.text.includes(token)) best = 12;
      if (best < 15 && kindsForWord(token).includes(place.raw.k)) best = 15;
      if (best === 0) return 0;
      total += best;
    }
    if (place.text.split(' | ').some((name) => name === q)) total += 40;
    else if (place.text.startsWith(q)) total += 20;
    return total;
  }

  private toSuggestion(raw: RawPlace, lang: 'uz' | 'ru'): PlaceSuggestion {
    const label = KIND_LABELS[raw.k]?.[lang] ?? '';
    return {
      name: raw.n,
      subtitle: [label, raw.s].filter(Boolean).join(' · '),
      kind: raw.k,
      lat: raw.lat,
      lng: raw.lng,
    };
  }
}

function kindsForWord(token: string): string[] {
  if (token.length < 3) return [];
  const kinds: string[] = [];
  for (const [words, k] of KIND_WORDS) {
    if (words.some((w) => w.startsWith(token) || token.startsWith(w))) kinds.push(...k);
  }
  return kinds;
}

function haversineKm(lat1: number, lng1: number, lat2: number, lng2: number): number {
  const rad = Math.PI / 180;
  const dLat = (lat2 - lat1) * rad;
  const dLng = (lng2 - lng1) * rad;
  const a = Math.sin(dLat / 2) ** 2 + Math.cos(lat1 * rad) * Math.cos(lat2 * rad) * Math.sin(dLng / 2) ** 2;
  return 6371 * 2 * Math.asin(Math.sqrt(a));
}
