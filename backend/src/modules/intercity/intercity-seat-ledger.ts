import { EntityManager } from 'typeorm';
import { SeatRelease } from './intercity-booking-policy';

/**
 * `intercity_trips` dagi o'rindiq hisobining YAGONA yozish nuqtasi.
 *
 * ⚠️ HAR BIR AMAL — BITTA SHARTLI UPDATE. "O'qib, tekshirib, yozish" ikki
 * parallel bandga oxirgi joyni ikki marta berardi. Shart UPDATE'ning
 * `WHERE` ida: Postgres qatorni qulflaydi, ikkinchi so'rov birinchisi
 * commit bo'lishini kutadi va SHARTNI YANGI qiymatga qarab qayta tekshiradi
 * (READ COMMITTED'da UPDATE shunday ishlaydi) — 0 qator qaytadi va
 * chaqiruvchi 409 beradi. CHECK (`seats_taken <= seats_total`) — oxirgi
 * himoya qatlami.
 *
 * Funksiyalar `EntityManager` oladi: chaqiruvchining tranzaksiyasida
 * buyurtma qatori bilan BIRGA yoziladi — joy olinib, buyurtma yozilmay
 * qolishi (yoki aksincha) mumkin emas.
 */

export interface ClaimedTrip {
  id: string;
  seats_taken: number;
  seats_total: number;
  status: string;
}

/**
 * `manager.query` natijasidagi qatorlar.
 *
 * ⚠️ TypeORM (0.3, Postgres) UPDATE/DELETE ... RETURNING uchun `[rows, count]`
 * qaytaradi, SELECT/INSERT uchun esa faqat `rows`. `result.length === 0`
 * deb tekshirish UPDATE'da HECH QACHON ishlamaydi — massiv doim 2 elementli.
 */
export function returnedRows<T>(result: unknown): T[] {
  const rows = Array.isArray(result) && Array.isArray(result[0]) ? result[0] : result;
  return Array.isArray(rows) ? (rows as T[]) : [];
}

function firstRow(result: unknown): ClaimedTrip | null {
  return returnedRows<ClaimedTrip>(result)[0] ?? null;
}

/** [seats] ta o'rindiq oladi. Joy yetmasa / qatnov ochiq emas — `null`. */
export async function claimSeats(
  manager: EntityManager,
  tripId: string,
  seats: number,
  now: Date,
): Promise<ClaimedTrip | null> {
  return firstRow(
    await manager.query(
      `UPDATE "intercity_trips"
          SET "seats_taken" = "seats_taken" + $2,
              "status" = CASE WHEN "seats_taken" + $2 = "seats_total" THEN 'full' ELSE "status" END,
              "updated_at" = now()
        WHERE "id" = $1
          AND "status" = 'open'
          AND NOT "whole_car_booked"
          AND "seats_taken" + $2 <= "seats_total"
          AND "departure_at" > $3
        RETURNING "id", "seats_taken", "seats_total", "status"`,
      [tripId, seats, now],
    ),
  );
}

/** Butun mashinani oladi — faqat hech kim o'rindiq olmagan bo'lsa. */
export async function claimWholeCar(
  manager: EntityManager,
  tripId: string,
  now: Date,
): Promise<ClaimedTrip | null> {
  return firstRow(
    await manager.query(
      `UPDATE "intercity_trips"
          SET "whole_car_booked" = true,
              "seats_taken" = "seats_total",
              "status" = 'full',
              "updated_at" = now()
        WHERE "id" = $1
          AND "status" = 'open'
          AND "seats_taken" = 0
          AND NOT "whole_car_booked"
          AND "departure_at" > $2
        RETURNING "id", "seats_taken", "seats_total", "status"`,
      [tripId, now],
    ),
  );
}

/**
 * Bekor qilingan bandning joylarini qaytaradi. To'lgan qatnov jo'nash
 * vaqti hali kelmagan bo'lsa yana `open` bo'ladi — boshqa yo'lovchi band
 * qila olsin. Faqat `open`/`full` qatnovda: yo'lga chiqqan qatnovga joy
 * qaytarishning ma'nosi yo'q.
 */
export async function releaseSeats(
  manager: EntityManager,
  tripId: string,
  release: SeatRelease,
  now: Date,
): Promise<ClaimedTrip | null> {
  return firstRow(
    await manager.query(
      `UPDATE "intercity_trips"
          SET "seats_taken" = GREATEST("seats_taken" - $2, 0),
              "whole_car_booked" = CASE WHEN $3 THEN false ELSE "whole_car_booked" END,
              "status" = CASE WHEN "status" = 'full' AND "departure_at" > $4 THEN 'open' ELSE "status" END,
              "updated_at" = now()
        WHERE "id" = $1 AND "status" IN ('open', 'full')
        RETURNING "id", "seats_taken", "seats_total", "status"`,
      [tripId, release.seats, release.clearsWholeCar, now],
    ),
  );
}

/**
 * Yo'ldagi qatnovning oxirgi bandi yakunlangan bo'lsa qatnovni ham
 * yakunlaydi. `OrdersCompletionService` buni buyurtma qatori COMPLETED
 * bo'lgan O'SHA tranzaksiyada chaqiradi, shuning uchun `NOT EXISTS` shu
 * buyurtmani allaqachon yakunlangan deb ko'radi. Ikki band bir vaqtda
 * yakunlansa — har biri o'z tranzaksiyasida qolganini ko'radi; oxirgi commit
 * bo'lgani qatnovni yopadi (UPDATE qatorni qulflaydi va shartni qayta
 * tekshiradi).
 */
/**
 * Qatnov qatorini tranzaksiya oxirigacha qulflaydi. Bandni yakunlash
 * tranzaksiyasining BIRINCHI buyrug'i bo'lishi shart.
 *
 * NEGA: ikki band bir vaqtda yakunlansa, READ COMMITTED da har bir
 * tranzaksiya ikkinchisining bandini hali `in_progress` deb ko'radi —
 * `completeTripIfDone` ikkalasida ham 0 qator yangilaydi va qatnov abadiy
 * `in_progress` da qoladi. Qulf yakunlashlarni navbatga qo'yadi: ikkinchisi
 * birinchisining COMMIT'ini kutadi va uning bandini allaqachon `completed`
 * deb ko'radi.
 */
export async function lockTripForCompletion(manager: EntityManager, tripId: string): Promise<void> {
  await manager.query(`SELECT 1 FROM "intercity_trips" WHERE "id" = $1 FOR UPDATE`, [tripId]);
}

export async function completeTripIfDone(
  manager: EntityManager,
  tripId: string,
  now: Date,
): Promise<boolean> {
  const row = firstRow(
    await manager.query(
      `UPDATE "intercity_trips" t
          SET "status" = 'completed', "completed_at" = $2, "updated_at" = now()
        WHERE t."id" = $1
          AND t."status" = 'in_progress'
          AND NOT EXISTS (
            SELECT 1 FROM "orders" o
             WHERE o."intercity_trip_id" = t."id"
               AND o."status" NOT IN ('completed', 'cancelled')
          )
        RETURNING t."id", t."seats_taken", t."seats_total", t."status"`,
      [tripId, now],
    ),
  );
  return row !== null;
}

// ────────────────────────────────────────────────────────────────────────
// ANIQ O'RINDIQLAR (migr 058) — `intercity_seat_claims`.
//
// Hisoblagich (`seats_taken`) yuqoridagi shartli UPDATE bilan olinadi va
// qatnov qatorini tranzaksiya oxirigacha QULFLAYDI. Shu sababli shu
// tranzaksiyada keyin o'qilgan band joylar ro'yxati izchil: parallel band
// qulfni kutadi. PRIMARY KEY (trip_id, seat_code) — oxirgi himoya.
// ────────────────────────────────────────────────────────────────────────

/** Qatnovda band qilingan joy kodlari. */
export async function takenSeatCodes(manager: EntityManager, tripId: string): Promise<string[]> {
  return returnedRows<{ seat_code: string }>(
    await manager.query(`SELECT "seat_code" FROM "intercity_seat_claims" WHERE "trip_id" = $1`, [tripId]),
  ).map((row) => row.seat_code);
}

/**
 * [codes] joylarini [orderId] ga yozadi. Birortasi allaqachon band bo'lsa
 * HECH NARSA yozilmaydi va `false` — chaqiruvchi xato tashlab butun
 * tranzaksiyani (hisoblagich bilan birga) qaytaradi.
 */
export async function claimSeatCodes(
  manager: EntityManager,
  tripId: string,
  orderId: string,
  codes: readonly string[],
): Promise<boolean> {
  if (codes.length === 0) return true;
  const inserted = returnedRows<{ seat_code: string }>(
    await manager.query(
      `INSERT INTO "intercity_seat_claims" ("trip_id", "seat_code", "order_id")
       SELECT $1, code, $2 FROM unnest($3::varchar[]) AS code
       ON CONFLICT ("trip_id", "seat_code") DO NOTHING
       RETURNING "seat_code"`,
      [tripId, orderId, codes],
    ),
  );
  return inserted.length === codes.length;
}

/** Bekor qilingan bandning joylarini bo'shatadi (hisoblagich alohida — `releaseSeats`). */
export async function releaseSeatCodes(manager: EntityManager, orderId: string): Promise<void> {
  await manager.query(`DELETE FROM "intercity_seat_claims" WHERE "order_id" = $1`, [orderId]);
}

/** Har band uchun joy kodlari (ko'rinishlar uchun). */
export async function seatCodesByOrder(
  manager: Pick<EntityManager, 'query'>,
  orderIds: readonly string[],
): Promise<Map<string, string[]>> {
  const map = new Map<string, string[]>();
  if (orderIds.length === 0) return map;
  const rows = returnedRows<{ order_id: string; seat_code: string }>(
    await manager.query(
      `SELECT "order_id", "seat_code" FROM "intercity_seat_claims" WHERE "order_id" = ANY($1::uuid[])`,
      [orderIds],
    ),
  );
  for (const row of rows) {
    map.set(row.order_id, [...(map.get(row.order_id) ?? []), row.seat_code]);
  }
  return map;
}

/** Har qatnov uchun band joy kodlari (qidiruv/ro'yxat ko'rinishlari). */
export async function takenSeatsByTrip(
  manager: Pick<EntityManager, 'query'>,
  tripIds: readonly string[],
): Promise<Map<string, string[]>> {
  const map = new Map<string, string[]>();
  if (tripIds.length === 0) return map;
  const rows = returnedRows<{ trip_id: string; seat_code: string }>(
    await manager.query(
      `SELECT "trip_id", "seat_code" FROM "intercity_seat_claims" WHERE "trip_id" = ANY($1::uuid[])`,
      [tripIds],
    ),
  );
  for (const row of rows) {
    map.set(row.trip_id, [...(map.get(row.trip_id) ?? []), row.seat_code]);
  }
  return map;
}
