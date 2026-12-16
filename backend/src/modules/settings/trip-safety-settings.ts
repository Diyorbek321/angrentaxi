/**
 * Safar xavfsizligi monitori ("RideCheck-lite", migratsiya 063). Hammasi
 * `platform_settings` da — admin `PATCH /settings/global` bilan o'zgartiradi
 * yoki `tripSafetyMonitorEnabled: false` bilan butunlay o'chiradi
 * (`modules/safety/trip-safety.monitor.ts`).
 */
export interface TripSafetySettings {
  /** Monitor yoqiqmi. O'chiq — har 30 s lik tik hech narsa qilmaydi. */
  tripSafetyMonitorEnabled: boolean;
  /** Haydovchi 60 m doirada shuncha daqiqa tursa — `long_stop`. */
  tripSafetyStopMinutes: number;
  /** Manzilgacha masofa safardagi eng kichigidan shuncha metr oshsa — `route_deviation`. */
  tripSafetyDeviationM: number;
  /** Haydovchi joylashuvi shuncha daqiqa yangilanmasa — `signal_lost`. */
  tripSafetySignalMinutes: number;
  /** Yo'lovchi shuncha soniyada javob bermasa — avtomatik SOS. */
  tripSafetyResponseSeconds: number;
}

/** Standart qiymatlar — migratsiya 063 bilan bir xil (ustuni yo'q eski qator uchun ham). */
export const DEFAULT_TRIP_SAFETY_SETTINGS: TripSafetySettings = {
  tripSafetyMonitorEnabled: true,
  tripSafetyStopMinutes: 6,
  tripSafetyDeviationM: 1500,
  tripSafetySignalMinutes: 3,
  tripSafetyResponseSeconds: 120,
};

type NumericTripSafetyKey = Exclude<keyof TripSafetySettings, 'tripSafetyMonitorEnabled'>;

/** PATCH chegaralari — DTO shu yerdan oladi. */
export const TRIP_SAFETY_LIMITS: Record<NumericTripSafetyKey, { min: number; max: number }> = {
  // Pastki chegaralar: svetofor/tirbandlik har safarda signal bermasin.
  tripSafetyStopMinutes: { min: 2, max: 60 },
  tripSafetyDeviationM: { min: 300, max: 20_000 },
  tripSafetySignalMinutes: { min: 1, max: 60 },
  tripSafetyResponseSeconds: { min: 30, max: 900 },
};

export const TRIP_SAFETY_FIELDS = Object.keys(DEFAULT_TRIP_SAFETY_SETTINGS) as ReadonlyArray<
  keyof TripSafetySettings
>;

const NUMERIC_FIELDS = Object.keys(TRIP_SAFETY_LIMITS) as ReadonlyArray<NumericTripSafetyKey>;

/** Qatordan o'qish; ustun yo'q (eski qator / qo'lda yig'ilgan spec) — standart. */
export function toTripSafetySettings(
  row: Partial<Record<keyof TripSafetySettings, number | string | boolean | null>>,
): TripSafetySettings {
  const enabled = row.tripSafetyMonitorEnabled;
  const numeric = NUMERIC_FIELDS.map((key) => {
    const value = Number(row[key] ?? DEFAULT_TRIP_SAFETY_SETTINGS[key]);
    return [key, Number.isFinite(value) && value > 0 ? value : DEFAULT_TRIP_SAFETY_SETTINGS[key]] as const;
  });
  return {
    tripSafetyMonitorEnabled:
      typeof enabled === 'boolean' ? enabled : DEFAULT_TRIP_SAFETY_SETTINGS.tripSafetyMonitorEnabled,
    ...(Object.fromEntries(numeric) as Record<NumericTripSafetyKey, number>),
  };
}
