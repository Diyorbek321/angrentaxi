import { Injectable, Logger, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Place } from '../../../database/entities/place.entity';
import { CreatePlaceDto, ManagePlacesQueryDto, UpdatePlaceDto } from '../dto/place.dto';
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
 *
 * OSM'da yo'q joylarni ("Dehqon bozori") menejer panelidan qo'shadi
 * (`places` jadvali, migratsiya 060) — ular statik ro'yxat bilan birga
 * qidiriladi va teng moslikda oldinga chiqadi.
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
  /** Admin qo'shgan joy (`places` jadvali) — OSM ro'yxatidan emas. */
  curated: boolean;
}

export interface PlaceSearchOptions {
  limit?: number;
  lat?: number;
  lng?: number;
  lang?: 'uz' | 'ru';
}

export interface ManagedPlacePage {
  items: Place[];
  total: number;
  page: number;
  limit: number;
}

/**
 * Admin qo'shgan joyga teng moslikda beriladigan ustunlik. Kichik ATAYLAB:
 * so'zma-so'z mos kelgan OSM joyini (30 ball) yarim mos admin joyi (22)
 * bosib o'tmasin — faqat tenglikni va ~10 km gacha masofa farqini hal qiladi.
 */
const CURATED_BONUS = 10;

/**
 * Bir xil nomli admin joyi shu masofadan yaqin bo'lsa, OSM nusxasi
 * natijadan tushiriladi — admin aniqroq nuqtani qo'ygan, ikkita bir xil
 * qator yo'lovchini chalg'itadi.
 */
const DUPLICATE_RADIUS_KM = 0.3;

function indexPlace(raw: RawPlace, curated: boolean): IndexedPlace {
  const text = [raw.n, ...raw.a].map(normalizeForSearch).join(' | ');
  return { raw, text, words: text.split(/[ |]+/).filter(Boolean), curated };
}

function toRaw(place: Place): RawPlace {
  return {
    n: place.name,
    a: place.altNames ?? [],
    k: place.kind,
    s: place.street ?? '',
    lat: place.lat,
    lng: place.lng,
  };
}

/** ILIKE uchun: foydalanuvchi yozgan `%` va `_` oddiy belgi bo'lib qolsin. */
function likePattern(q: string): string {
  return `%${q.replace(/[\\%_]/g, (c) => `\\${c}`)}%`;
}

@Injectable()
export class PlacesService {
  private readonly logger = new Logger(PlacesService.name);
  private readonly staticIndex: IndexedPlace[];

  /**
   * Admin qo'shgan faol joylar keshi.
   *
   * ⚠️ NEGA KESH: qidiruv har harf terilganda chaqiriladi, jadval esa
   * o'nlab qatordan iborat va kamdan-kam o'zgaradi — har so'rovda bazaga
   * borish isrof (`CitiesService` dagi bilan bir xil sabab). TTL bor, chunki
   * backend bir nechta nusxada ishlashi mumkin: bir nusxadagi yozuv
   * boshqasining keshini bekor qila olmaydi. `invalidate()` esa yozuvni
   * qilgan nusxada darhol ta'sir qiladi.
   */
  private cache: { places: IndexedPlace[]; expiresAt: number } | null = null;
  /** Bir vaqtda kelgan so'rovlar bitta o'qishni kutadi — har biri bazaga bormaydi. */
  private loading: Promise<IndexedPlace[]> | null = null;

  private static readonly CACHE_TTL_MS = 60_000;
  /** Baza xato bersa — qisqa muddat qayta urinmaymiz (har harfda xato logi bo'lmasin). */
  private static readonly ERROR_TTL_MS = 10_000;

  constructor(
    @InjectRepository(Place)
    private readonly placeRepository: Repository<Place>,
  ) {
    this.staticIndex = ANGREN_PLACES.map((raw) => indexPlace(raw, false));
  }

  async search(query: string, options: PlaceSearchOptions = {}): Promise<PlaceSuggestion[]> {
    const q = normalizeForSearch(query);
    const tokens = q.split(' ').filter(Boolean);
    if (tokens.length === 0) return [];
    const limit = Math.min(Math.max(options.limit ?? 8, 1), 20);
    const curated = await this.curatedPlaces();

    const scored: Array<{ place: IndexedPlace; score: number }> = [];
    for (const place of [...curated, ...this.staticIndex]) {
      const score = this.score(place, q, tokens);
      if (score <= 0) continue;
      const distanceKm =
        options.lat != null && options.lng != null
          ? haversineKm(options.lat, options.lng, place.raw.lat, place.raw.lng)
          : 0;
      // Masofa faqat teng mosliklar orasida tartib beradi.
      scored.push({
        place,
        score: score - Math.min(distanceKm, 15) + (place.curated ? CURATED_BONUS : 0),
      });
    }
    scored.sort((a, b) => b.score - a.score);

    const picked: IndexedPlace[] = [];
    for (const { place } of scored) {
      if (picked.length >= limit) break;
      if (!place.curated && curated.some((c) => isDuplicateOf(place, c))) continue;
      picked.push(place);
    }
    return picked.map((place) => this.toSuggestion(place.raw, options.lang ?? 'uz'));
  }

  // ─── Boshqaruv (menejer/admin) ─────────────────────────────────────

  /** Panel ro'yxati — yashirilganlari bilan, nom bo'yicha. */
  async findAll(query: ManagePlacesQueryDto): Promise<ManagedPlacePage> {
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const qb = this.placeRepository.createQueryBuilder('place');
    if (query.q) {
      qb.andWhere(
        `(place.name ILIKE :q OR array_to_string(place.alt_names, ' ') ILIKE :q OR place.street ILIKE :q)`,
        { q: likePattern(query.q) },
      );
    }
    if (query.status) {
      qb.andWhere('place.is_active = :active', { active: query.status === 'active' });
    }
    const [items, total] = await qb
      .orderBy('place.name', 'ASC')
      .addOrderBy('place.created_at', 'DESC')
      .skip((page - 1) * limit)
      .take(limit)
      .getManyAndCount();
    return { items, total, page, limit };
  }

  async create(dto: CreatePlaceDto): Promise<Place> {
    const place = await this.placeRepository.save(
      this.placeRepository.create({
        name: dto.name,
        altNames: dto.altNames ?? [],
        kind: dto.kind,
        street: dto.street ?? null,
        lat: dto.lat,
        lng: dto.lng,
        isActive: dto.isActive ?? true,
      }),
    );
    this.invalidate();
    return place;
  }

  async update(id: string, dto: UpdatePlaceDto): Promise<Place> {
    const place = await this.findByIdOrThrow(id);
    const updated = await this.placeRepository.save({
      ...place,
      ...(dto.name !== undefined && { name: dto.name }),
      ...(dto.altNames !== undefined && { altNames: dto.altNames }),
      ...(dto.kind !== undefined && { kind: dto.kind }),
      ...(dto.street !== undefined && { street: dto.street }),
      ...(dto.lat !== undefined && { lat: dto.lat }),
      ...(dto.lng !== undefined && { lng: dto.lng }),
      ...(dto.isActive !== undefined && { isActive: dto.isActive }),
    });
    this.invalidate();
    return updated;
  }

  /**
   * Butunlay o'chirish. Yashirish uchun `isActive: false` (PATCH) bor —
   * bu esa xato kiritilgan yoki takror qatorni yo'qotish uchun. Qatorga
   * hech narsa bog'lanmagan: buyurtma manzilni matn va koordinata sifatida
   * saqlaydi, joy ID sini emas — ya'ni tarix hech narsa yo'qotmaydi.
   */
  async remove(id: string): Promise<void> {
    const place = await this.findByIdOrThrow(id);
    await this.placeRepository.remove(place);
    this.invalidate();
  }

  private async findByIdOrThrow(id: string): Promise<Place> {
    const place = await this.placeRepository.findOne({ where: { id } });
    if (!place) throw new NotFoundException(`Joy topilmadi: ${id}`);
    return place;
  }

  /** Keshni bo'shatadi — har bir yozuvdan keyin. */
  private invalidate(): void {
    this.cache = null;
  }

  /**
   * Faol admin joylari, kesh orqali. Baza javob bermasa — bo'sh ro'yxat:
   * qidiruv OSM ro'yxati bilan ishlashda davom etadi, xato yuqoriga
   * otilmaydi.
   */
  private async curatedPlaces(): Promise<IndexedPlace[]> {
    if (this.cache && this.cache.expiresAt > Date.now()) return this.cache.places;
    if (!this.loading) {
      this.loading = this.loadCurated().finally(() => {
        this.loading = null;
      });
    }
    return this.loading;
  }

  private async loadCurated(): Promise<IndexedPlace[]> {
    try {
      const rows = await this.placeRepository.find({ where: { isActive: true } });
      const places = rows.map((row) => indexPlace(toRaw(row), true));
      this.cache = { places, expiresAt: Date.now() + PlacesService.CACHE_TTL_MS };
      return places;
    } catch (error) {
      this.logger.error(
        `Admin joylarini o'qib bo'lmadi — qidiruv faqat OSM ro'yxati bilan: ${String(error)}`,
      );
      this.cache = { places: [], expiresAt: Date.now() + PlacesService.ERROR_TTL_MS };
      return [];
    }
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

function isDuplicateOf(place: IndexedPlace, curated: IndexedPlace): boolean {
  const name = place.text.split(' | ')[0];
  const curatedNames = curated.text.split(' | ');
  return (
    curatedNames.includes(name) &&
    haversineKm(place.raw.lat, place.raw.lng, curated.raw.lat, curated.raw.lng) <= DUPLICATE_RADIUS_KM
  );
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
