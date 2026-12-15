import { CourierTransport, effectiveTransport } from './courier-transport';

/**
 * KURYER ETA — transport bo'yicha (migratsiya 061), sof funksiyalar.
 *
 * Prod OSRM'da faqat `car` profili bor (osrm/Dockerfile). Piyoda yoki
 * velosipedchiga mashina vaqtini berish uni 3–6 marta "tezroq" ko'rsatardi:
 * matching 1 km narida turgan piyodani 3 km'dagi mashinadan oldin qo'yardi,
 * mijoz esa "2 daqiqada" deb kutib, 13 daqiqa turardi.
 *
 * Shuning uchun mashinasiz kuryerda vaqt MASOFADAN chiqariladi:
 *   masofa (OSRM yo'l masofasi; bo'lmasa to'g'ri chiziq × [COURIER_DETOUR_FACTOR])
 *   ÷ transport tezligi (admin sozlaydi, `platform_settings.courier_*_speed_kmh`).
 * Mashina — o'zgarishsiz: OSRM `duration`.
 *
 * Mobil `PickupEtaTracker` AYNAN shu formulani ishlatadi (tezlik serverdan
 * `driver.courierSpeedKmh` bilan keladi) — ikki joyda ikki xil raqam chiqmasin.
 */

/** Transport bo'yicha o'rtacha tezlik, km/soat. Mashina — OSRM. */
export interface CourierTransportSpeeds {
  footSpeedKmh: number;
  bicycleSpeedKmh: number;
  motoSpeedKmh: number;
}

export const DEFAULT_COURIER_SPEEDS: CourierTransportSpeeds = {
  footSpeedKmh: 4.5,
  bicycleSpeedKmh: 14,
  motoSpeedKmh: 28,
};

/**
 * Yo'l to'g'ri chiziqdan qancha uzun. Mobil `PickupEtaTracker.roadFactor`
 * bilan bir xil (1.3) — o'zgartirilsa ikkalasi birga.
 */
export const COURIER_DETOUR_FACTOR = 1.3;

/**
 * Mashinasiz transport tezligi, km/soat; mashina (yoki noma'lum) — `null`,
 * ya'ni "OSRM vaqtidan foydalan". Noto'g'ri sozlama (0, NaN) standartga qaytadi:
 * nolga bo'lish ETA'ni cheksiz qilib, kuryerni matching'dan butunlay chiqarardi.
 */
export function courierSpeedKmh(
  transport: string | null | undefined,
  speeds: CourierTransportSpeeds = DEFAULT_COURIER_SPEEDS,
): number | null {
  const pick = (value: number, fallback: number): number =>
    Number.isFinite(value) && value > 0 ? value : fallback;
  switch (effectiveTransport(transport)) {
    case CourierTransport.FOOT:
      return pick(speeds.footSpeedKmh, DEFAULT_COURIER_SPEEDS.footSpeedKmh);
    case CourierTransport.BICYCLE:
      return pick(speeds.bicycleSpeedKmh, DEFAULT_COURIER_SPEEDS.bicycleSpeedKmh);
    case CourierTransport.MOTO:
      return pick(speeds.motoSpeedKmh, DEFAULT_COURIER_SPEEDS.motoSpeedKmh);
    default:
      return null;
  }
}

export interface CourierEtaInput {
  transport: string | null | undefined;
  /** To'g'ri chiziq masofasi, km — har doim ma'lum. */
  straightKm: number;
  /** OSRM yo'l masofasi, metr; `null` — noma'lum (OSRM javob bermadi). */
  roadMeters?: number | null;
  /** OSRM mashina vaqti, soniya; `null` — noma'lum. */
  carSeconds?: number | null;
}

/** Mashina uchun OSRM bo'lmaganda ishlatiladigan shahar o'rtachasi (matching'dagi eski qiymat). */
export const CAR_FALLBACK_SPEED_KMH = 25;

/**
 * Kuryer/haydovchining shu masofaga ketadigan vaqti, soniya.
 *
 * - Mashina: OSRM vaqti; yo'q bo'lsa — to'g'ri chiziq ÷ 25 km/soat
 *   (matching'ning mavjud zaxira bahosi, o'zgarmagan).
 * - Piyoda/velosiped/moto: masofa ÷ transport tezligi.
 */
export function courierEtaSeconds(
  input: CourierEtaInput,
  speeds: CourierTransportSpeeds = DEFAULT_COURIER_SPEEDS,
): number {
  const speed = courierSpeedKmh(input.transport, speeds);
  const straightKm = Math.max(0, Number(input.straightKm) || 0);
  if (speed === null) {
    if (input.carSeconds != null && Number.isFinite(input.carSeconds)) return input.carSeconds;
    return (straightKm / CAR_FALLBACK_SPEED_KMH) * 3600;
  }
  return (courierTravelKm(straightKm, input.roadMeters) / speed) * 3600;
}

/** Mashinasiz kuryer bosadigan masofa, km: yo'l masofasi yoki to'g'ri chiziq × aylanma koeffitsienti. */
export function courierTravelKm(straightKm: number, roadMeters?: number | null): number {
  if (roadMeters != null && Number.isFinite(roadMeters) && roadMeters >= 0) return roadMeters / 1000;
  return Math.max(0, straightKm) * COURIER_DETOUR_FACTOR;
}
