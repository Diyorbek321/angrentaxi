import { haversineDistance } from '../orders/orders.distance.util';
import { TripSafetyCheckKind } from '../../database/entities/trip-safety-check.entity';
import type { TripSafetySettings } from '../settings/trip-safety-settings';

/** Haydovchi shu radiusda qolsa — "joyida turibdi" (GPS tebranishi ~10–30 m). */
export const STOP_RADIUS_M = 60;
/** Manzilga shundan yaqin bo'lsa to'xtash normal (yo'lovchi tushmoqda). */
export const STOP_NEAR_DROPOFF_M = 300;

export interface LatLng {
  lat: number;
  lng: number;
}

/**
 * Bitta safar uchun yengil holat (Redis'da JSON, `trip-safety.monitor.ts`).
 * Vaqtlar — ms (epoch).
 */
export interface TripSafetyState {
  /** Monitor safarni birinchi ko'rgan lahza — joylashuv hech kelmagan bo'lsa signal hisobi shundan. */
  firstSeenAt: number;
  /** To'xtash "langari": haydovchi shu nuqtadan 60 m ichida qolsa vaqt sanaladi. */
  anchor: LatLng | null;
  anchorAt: number | null;
  /** Safar davomida ko'rilgan eng kichik manzilgacha masofa, m. */
  minDropoffM: number | null;
  /** Shu safarda allaqachon so'ralgan turlar (bazadagi unikal indeksning keshi). */
  fired: TripSafetyCheckKind[];
}

export interface TripSafetyObservation {
  now: number;
  /** Haydovchining oxirgi joyi; hech yubormagan bo'lsa `null`. */
  driver: LatLng | null;
  /** `drivers.location_updated_at` yoshi, soniya; `null` — hech yangilanmagan. */
  locationAgeSeconds: number | null;
  dropoff: LatLng;
}

export type TripSafetyThresholds = Pick<
  TripSafetySettings,
  'tripSafetyStopMinutes' | 'tripSafetyDeviationM' | 'tripSafetySignalMinutes'
>;

export interface TripSafetyEvaluation {
  state: TripSafetyState;
  detections: TripSafetyCheckKind[];
}

export function distanceM(a: LatLng, b: LatLng): number {
  return haversineDistance(a.lat, a.lng, b.lat, b.lng) * 1000;
}

export function initialTripSafetyState(now: number): TripSafetyState {
  return { firstSeenAt: now, anchor: null, anchorAt: null, minDropoffM: null, fired: [] };
}

/**
 * Sof funksiya: oldingi holat + yangi kuzatuv → yangi holat va sezilgan turlar.
 *
 *  · `signal_lost` — joylashuv `tripSafetySignalMinutes` dan eski. Bunda
 *    to'xtash/chetlashish TEKSHIRILMAYDI: eski nuqta "turib qolgan"ga
 *    o'xshaydi, ikkinchi (yolg'on) so'rov chiqmasin.
 *  · `long_stop` — 60 m doirada `tripSafetyStopMinutes` va manzildan > 300 m.
 *  · `route_deviation` — manzilgacha masofa safardagi minimumdan
 *    `tripSafetyDeviationM` ga oshdi (to'g'ri chiziq; aylanma yo'l kichik
 *    tebranish beradi, shuning uchun chegara katta).
 *
 * Har tur bir marta (`state.fired`). Yangi sezilganlar `fired` ga QO'SHILMAYDI —
 * chaqiruvchi bazaga yozilgandan keyin qo'shadi.
 */
export function evaluateTripSafety(
  previous: TripSafetyState | null,
  obs: TripSafetyObservation,
  thresholds: TripSafetyThresholds,
): TripSafetyEvaluation {
  const state: TripSafetyState = previous
    ? { ...previous, fired: [...previous.fired] }
    : initialTripSafetyState(obs.now);
  const detections: TripSafetyCheckKind[] = [];
  const canFire = (kind: TripSafetyCheckKind) => !state.fired.includes(kind);

  const signalAgeS = obs.locationAgeSeconds ?? (obs.now - state.firstSeenAt) / 1000;
  if (obs.driver === null || signalAgeS >= thresholds.tripSafetySignalMinutes * 60) {
    if (signalAgeS >= thresholds.tripSafetySignalMinutes * 60 && canFire(TripSafetyCheckKind.SIGNAL_LOST)) {
      detections.push(TripSafetyCheckKind.SIGNAL_LOST);
    }
    return { state, detections };
  }

  const toDropoff = distanceM(obs.driver, obs.dropoff);

  // To'xtash: langardan chiqdi — yangi langar.
  if (!state.anchor || state.anchorAt === null || distanceM(obs.driver, state.anchor) > STOP_RADIUS_M) {
    state.anchor = { lat: obs.driver.lat, lng: obs.driver.lng };
    state.anchorAt = obs.now;
  } else if (
    obs.now - state.anchorAt >= thresholds.tripSafetyStopMinutes * 60_000 &&
    toDropoff > STOP_NEAR_DROPOFF_M &&
    canFire(TripSafetyCheckKind.LONG_STOP)
  ) {
    detections.push(TripSafetyCheckKind.LONG_STOP);
  }

  if (
    state.minDropoffM !== null &&
    toDropoff - state.minDropoffM >= thresholds.tripSafetyDeviationM &&
    canFire(TripSafetyCheckKind.ROUTE_DEVIATION)
  ) {
    detections.push(TripSafetyCheckKind.ROUTE_DEVIATION);
  }
  state.minDropoffM = state.minDropoffM === null ? toDropoff : Math.min(state.minDropoffM, toDropoff);

  return { state, detections };
}
