import { Inject, Injectable, Logger } from '@nestjs/common';
import { Interval } from '@nestjs/schedule';
import { InjectDataSource } from '@nestjs/typeorm';
import { DataSource } from 'typeorm';
import Redis from 'ioredis';
import { REDIS_CLIENT } from '../../config/redis.config';
import { SettingsService } from '../settings/settings.service';
import type { TripSafetySettings } from '../settings/trip-safety-settings';
import { TripSafetyService } from './trip-safety.service';
import { TripSafetyState, evaluateTripSafety } from './trip-safety-detector';

/** Tik oralig'i. */
export const TRIP_SAFETY_TICK_MS = 30_000;
/** Bir tikda ko'riladigan safarlar — runaway himoyasi (shahar miqyosida o'nlab). */
export const TRIP_SAFETY_SCAN_LIMIT = 1000;

/** Kuzatilayotgan buyurtmalar to'plami (holatni tozalash uchun). */
export const TRIP_SAFETY_ORDERS_KEY = 'trip-safety:orders';
export const tripSafetyStateKey = (orderId: string): string => `trip-safety:state:${orderId}`;
/** Holat TTL — unutilgan kalit abadiy qolmasin (eng uzun shahar safari ham bundan qisqa). */
const STATE_TTL_SECONDS = 6 * 60 * 60;

/**
 * Faqat oddiy shahar taksisi: yo'lovchi mashinada. Yetkazish (ovqat, market,
 * posilka), yuk, shaharlararo va manzilsiz taksometr safarlari — tashqarida
 * (taksometrda `dropoff_location` = olish nuqtasi, chetlashish ma'nosiz).
 */
const ACTIVE_TRIPS_SQL = `
  SELECT o."id", o."passenger_id", o."driver_id",
         ST_Y(o."dropoff_location"::geometry) AS "dropoff_lat",
         ST_X(o."dropoff_location"::geometry) AS "dropoff_lng",
         ST_Y(d."current_location"::geometry) AS "lat",
         ST_X(d."current_location"::geometry) AS "lng",
         EXTRACT(EPOCH FROM (now() - d."location_updated_at")) AS "location_age_s",
         EXISTS (SELECT 1 FROM "trip_safety_checks" c
                  WHERE c."order_id" = o."id" AND c."status" = 'pending') AS "has_pending"
    FROM "orders" o
    JOIN "drivers" d ON d."user_id" = o."driver_id"
   WHERE o."status" = 'in_progress'
     AND o."service_type" = 'taxi'
     AND o."intercity_trip_id" IS NULL
     AND o."is_metered" = false
     AND o."driver_id" IS NOT NULL
   LIMIT ${TRIP_SAFETY_SCAN_LIMIT}`;

export interface ActiveTripRow {
  id: string;
  passenger_id: string;
  driver_id: string;
  dropoff_lat: number | string;
  dropoff_lng: number | string;
  lat: number | string | null;
  lng: number | string | null;
  location_age_s: number | string | null;
  has_pending: boolean;
}

function num(value: number | string | null | undefined): number | null {
  if (value === null || value === undefined) return null;
  const n = Number(value);
  return Number.isFinite(n) ? n : null;
}

/**
 * Safar xavfsizligi monitori ("RideCheck-lite"): har 30 s da faol taksi
 * safarlarini ko'rib, uzoq to'xtash / yo'nalishdan chetlashish / signal
 * uzilishini sezadi va yo'lovchidan "Hammasi joyidami?" deb so'raydi
 * (`TripSafetyService.createCheck`). Javobsiz so'rov — avtomatik SOS.
 *
 * Har safar holati Redis'da (restart'da yo'qolmaydi). Bir nechta instans:
 * so'rovning yagonaligini bazadagi unikal indeks, eskalatsiyani shartli
 * UPDATE kafolatlaydi; Redis holatini ikki instans yozsa eng yomoni — to'xtash
 * vaqti bir tikka kech sanaladi.
 */
@Injectable()
export class TripSafetyMonitor {
  private readonly logger = new Logger(TripSafetyMonitor.name);
  // Re-entrancy guard: @Interval oldingi tik tugashini kutmaydi.
  private running = false;

  constructor(
    @InjectDataSource() private readonly dataSource: DataSource,
    @Inject(REDIS_CLIENT) private readonly redis: Redis,
    private readonly settingsService: SettingsService,
    private readonly tripSafety: TripSafetyService,
  ) {}

  @Interval(TRIP_SAFETY_TICK_MS)
  async handleTick(): Promise<void> {
    if (this.running) return;
    this.running = true;
    try {
      await this.tick();
    } catch (err) {
      this.logger.error(`Safar xavfsizligi tiki yiqildi: ${(err as Error).message}`);
    } finally {
      this.running = false;
    }
  }

  /** Bitta tik (spec'lar to'g'ridan-to'g'ri chaqiradi). */
  async tick(now: Date = new Date()): Promise<void> {
    const settings = await this.settingsService.getTripSafetySettings();
    if (!settings.tripSafetyMonitorEnabled) return;

    // Ishlar ALOHIDA himoyalangan: biri yiqilsa qolganlari baribir ishlasin.
    try {
      await this.tripSafety.closeFinishedTrips();
    } catch (err) {
      this.logger.error(`Tugagan safar so'rovlarini yopish yiqildi: ${(err as Error).message}`);
    }
    try {
      await this.tripSafety.escalateOverdue();
    } catch (err) {
      this.logger.error(`Javobsiz so'rovlarni ko'tarish yiqildi: ${(err as Error).message}`);
    }
    try {
      await this.scan(settings, now);
    } catch (err) {
      this.logger.error(`Faol safarlarni ko'rish yiqildi: ${(err as Error).message}`);
    }
  }

  private async scan(settings: TripSafetySettings, now: Date): Promise<void> {
    const rows = (await this.dataSource.query(ACTIVE_TRIPS_SQL)) as ActiveTripRow[];
    const activeIds = new Set(rows.map((row) => row.id));

    for (const row of rows) {
      try {
        await this.evaluateTrip(row, settings, now);
      } catch (err) {
        this.logger.error(`Safar ${row.id} ni baholash yiqildi: ${(err as Error).message}`);
      }
    }

    await this.forgetFinished(activeIds, rows.length >= TRIP_SAFETY_SCAN_LIMIT);
  }

  private async evaluateTrip(row: ActiveTripRow, settings: TripSafetySettings, now: Date): Promise<void> {
    const key = tripSafetyStateKey(row.id);
    const raw = await this.redis.get(key);
    const previous = raw ? (JSON.parse(raw) as TripSafetyState) : null;

    const lat = num(row.lat);
    const lng = num(row.lng);
    const { state, detections } = evaluateTripSafety(
      previous,
      {
        now: now.getTime(),
        driver: lat !== null && lng !== null ? { lat, lng } : null,
        locationAgeSeconds: num(row.location_age_s),
        dropoff: { lat: num(row.dropoff_lat) ?? 0, lng: num(row.dropoff_lng) ?? 0 },
      },
      settings,
    );

    // Bitta so'rov javobsiz turganda ikkinchisini yubormaymiz — yo'lovchi
    // ketma-ket oynalar bilan ko'milmasin. Holat (langar, minimum) baribir
    // yangilanadi; shart saqlansa keyingi tikda so'raladi.
    const toFire = row.has_pending ? [] : detections.slice(0, 1);
    for (const kind of toFire) {
      await this.tripSafety.createCheck({
        orderId: row.id,
        passengerId: row.passenger_id,
        driverId: row.driver_id,
        kind,
        lat,
        lng,
        detectedAt: now,
        responseSeconds: settings.tripSafetyResponseSeconds,
      });
      // `null` (allaqachon bor) ham "bajarildi" — qayta urinmaymiz.
      state.fired.push(kind);
    }

    await this.redis.set(key, JSON.stringify(state), 'EX', STATE_TTL_SECONDS);
    await this.redis.sadd(TRIP_SAFETY_ORDERS_KEY, row.id);
  }

  /** IN_PROGRESS dan chiqqan buyurtmalar holatini Redis'dan o'chiradi. */
  private async forgetFinished(activeIds: Set<string>, truncated: boolean): Promise<void> {
    const tracked = await this.redis.smembers(TRIP_SAFETY_ORDERS_KEY);
    let stale = tracked.filter((id) => !activeIds.has(id));
    if (stale.length === 0) return;
    if (truncated) {
      // Ro'yxat kesilgan — ko'rilmagan, lekin hali faol safarni o'chirib yubormaylik.
      const stillActive = (await this.dataSource.query(
        `SELECT "id" FROM "orders" WHERE "id" = ANY($1::uuid[]) AND "status" = 'in_progress'`,
        [stale],
      )) as Array<{ id: string }>;
      const keep = new Set(stillActive.map((r) => r.id));
      stale = stale.filter((id) => !keep.has(id));
      if (stale.length === 0) return;
    }
    await this.redis.del(...stale.map(tripSafetyStateKey));
    await this.redis.srem(TRIP_SAFETY_ORDERS_KEY, ...stale);
  }
}
