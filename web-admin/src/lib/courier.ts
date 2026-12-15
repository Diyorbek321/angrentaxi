import type { CourierTransport } from './api';
import { t } from '@/locales';

/** Mashinasiz kuryerlar (backend `courier-transport.ts`, migr 059; tezliklar — `courier-eta.ts`, migr 061). */
export interface CourierSettings {
  courierFootMaxKm: number;
  courierBicycleMaxKm: number;
  courierMotoMaxKm: number;
  courierMinAge: number;
  /** O'rtacha tezlik, km/soat — mashinasiz kuryer ETA'si (masofa ÷ tezlik). */
  courierFootSpeedKmh: number;
  courierBicycleSpeedKmh: number;
  courierMotoSpeedKmh: number;
}

export const COURIER_LIMITS: Record<keyof CourierSettings, { min: number; max: number; step: number }> = {
  courierFootMaxKm: { min: 0.5, max: 10, step: 0.5 },
  courierBicycleMaxKm: { min: 1, max: 30, step: 0.5 },
  courierMotoMaxKm: { min: 1, max: 100, step: 1 },
  courierMinAge: { min: 16, max: 30, step: 1 },
  // Backend DTO bilan bir xil chegaralar (`update-courier-settings.dto.ts`).
  courierFootSpeedKmh: { min: 2, max: 8, step: 0.5 },
  courierBicycleSpeedKmh: { min: 5, max: 30, step: 0.5 },
  courierMotoSpeedKmh: { min: 10, max: 60, step: 1 },
};

export function validateCourierSettings(
  form: CourierSettings,
): Partial<Record<keyof CourierSettings, string>> {
  const errors: Partial<Record<keyof CourierSettings, string>> = {};
  for (const key of Object.keys(COURIER_LIMITS) as (keyof CourierSettings)[]) {
    const { min, max } = COURIER_LIMITS[key];
    const value = form[key];
    if (!Number.isFinite(value) || value < min || value > max) {
      errors[key] = t().drivers.courier.range(min, max);
    }
  }
  if (isOrderBroken(form)) {
    errors.courierBicycleMaxKm = t().drivers.courier.orderError;
  }
  if (isSpeedOrderBroken(form)) {
    errors.courierBicycleSpeedKmh = t().drivers.courier.speedOrderError;
  }
  return errors;
}

/** Piyoda ≤ velosiped ≤ moto — aks holda sozlama mantiqsiz. */
function isOrderBroken(form: CourierSettings): boolean {
  return form.courierFootMaxKm > form.courierBicycleMaxKm || form.courierBicycleMaxKm > form.courierMotoMaxKm;
}

/** Piyoda < velosiped < moto tezligi — aks holda ETA reytingi teskari bo'ladi. */
function isSpeedOrderBroken(form: CourierSettings): boolean {
  return form.courierFootSpeedKmh >= form.courierBicycleSpeedKmh || form.courierBicycleSpeedKmh >= form.courierMotoSpeedKmh;
}

/** Jadval/kartochka uchun: `null` — taksi haydovchi. */
export function courierTransportLabel(value: CourierTransport | null | undefined): string | null {
  if (!value) return null;
  return t().drivers.courier.transports[value] ?? value;
}
