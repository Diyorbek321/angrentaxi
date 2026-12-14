import { MigrationInterface, QueryRunner } from 'typeorm';

/**
 * Shaharlararo: ANIQ O'RINDIQ tanlash, old o'rindiq ustamasi, yopiq sinov
 * ro'yxati va "band qilib kelmaydigan" yo'lovchini cheklash (2026-12-14).
 *
 * O'rindiq kodlari (sedan, 4 o'rin; haydovchi old-chapda):
 *   F  — old (haydovchi yonida)   BL — orqa chap
 *   BM — orqa o'rta               BR — orqa o'ng
 *
 * `intercity_seat_claims` — har bir band qilingan o'rindiq BITTA qator.
 * PRIMARY KEY (trip_id, seat_code) bir joyni ikki marta berishning OXIRGI
 * himoyasi: ikki parallel band bir o'rindiqni olsa, ikkinchisi unique xato
 * oladi va uning tranzaksiyasi (hisoblagich bilan birga) qaytariladi.
 *
 * `seats_taken` hisoblagichi SAQLANADI — qidiruv, "to'ldi" holati va
 * butun-mashina qoidasi unga tayanadi; claims esa "qaysi joy".
 *
 * Hammasi qo'shimcha: eski ustunlar o'zgarmaydi, qaytarish xavfsiz.
 */
export class IntercitySeatMap1700000005800 implements MigrationInterface {
  name = 'IntercitySeatMap1700000005800';

  public async up(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(
      `ALTER TABLE "intercity_routes"
         ADD COLUMN IF NOT EXISTS "front_seat_surcharge" numeric(12,2) NOT NULL DEFAULT 0`,
    );
    await queryRunner.query(
      `ALTER TABLE "intercity_routes" DROP CONSTRAINT IF EXISTS "chk_intercity_routes_front_surcharge"`,
    );
    await queryRunner.query(
      `ALTER TABLE "intercity_routes"
         ADD CONSTRAINT "chk_intercity_routes_front_surcharge" CHECK ("front_seat_surcharge" >= 0)`,
    );

    await queryRunner.query(
      `ALTER TABLE "intercity_trips"
         ADD COLUMN IF NOT EXISTS "front_seat_surcharge" numeric(12,2) NOT NULL DEFAULT 0`,
    );
    await queryRunner.query(
      `ALTER TABLE "intercity_trips"
         ADD COLUMN IF NOT EXISTS "offered_seats" varchar(2)[] NOT NULL DEFAULT '{F,BL,BM,BR}'`,
    );
    // Mavjud qatnovlar: taklif qilingan joylar soni `seats_total` ga mos
    // bo'lsin (o'rta joy eng oxirgi beriladi — eng noqulayi).
    await queryRunner.query(
      `UPDATE "intercity_trips"
          SET "offered_seats" = (ARRAY['F','BL','BR','BM']::varchar(2)[])[1:LEAST("seats_total", 4)]
        WHERE cardinality("offered_seats") <> "seats_total"`,
    );

    await queryRunner.query(`
      CREATE TABLE IF NOT EXISTS "intercity_seat_claims" (
        "trip_id" uuid NOT NULL,
        "seat_code" varchar(2) NOT NULL,
        "order_id" uuid NOT NULL,
        "created_at" timestamptz NOT NULL DEFAULT now(),
        CONSTRAINT "pk_intercity_seat_claims" PRIMARY KEY ("trip_id", "seat_code"),
        CONSTRAINT "fk_intercity_seat_claims_trip" FOREIGN KEY ("trip_id")
          REFERENCES "intercity_trips"("id") ON DELETE CASCADE,
        CONSTRAINT "fk_intercity_seat_claims_order" FOREIGN KEY ("order_id")
          REFERENCES "orders"("id") ON DELETE CASCADE,
        CONSTRAINT "chk_intercity_seat_claims_code" CHECK ("seat_code" IN ('F','BL','BM','BR'))
      )`);
    await queryRunner.query(
      `CREATE INDEX IF NOT EXISTS "idx_intercity_seat_claims_order" ON "intercity_seat_claims" ("order_id")`,
    );

    await queryRunner.query(
      `ALTER TABLE "platform_settings"
         ADD COLUMN IF NOT EXISTS "intercity_beta_phones" text[] NOT NULL DEFAULT '{}'`,
    );
    await queryRunner.query(
      `ALTER TABLE "platform_settings"
         ADD COLUMN IF NOT EXISTS "intercity_abuse_limit" int NOT NULL DEFAULT 2`,
    );
    await queryRunner.query(
      `ALTER TABLE "platform_settings"
         ADD COLUMN IF NOT EXISTS "intercity_abuse_window_days" int NOT NULL DEFAULT 30`,
    );
  }

  public async down(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`ALTER TABLE "platform_settings" DROP COLUMN IF EXISTS "intercity_abuse_window_days"`);
    await queryRunner.query(`ALTER TABLE "platform_settings" DROP COLUMN IF EXISTS "intercity_abuse_limit"`);
    await queryRunner.query(`ALTER TABLE "platform_settings" DROP COLUMN IF EXISTS "intercity_beta_phones"`);
    await queryRunner.query(`DROP TABLE IF EXISTS "intercity_seat_claims"`);
    await queryRunner.query(`ALTER TABLE "intercity_trips" DROP COLUMN IF EXISTS "offered_seats"`);
    await queryRunner.query(`ALTER TABLE "intercity_trips" DROP COLUMN IF EXISTS "front_seat_surcharge"`);
    await queryRunner.query(
      `ALTER TABLE "intercity_routes" DROP CONSTRAINT IF EXISTS "chk_intercity_routes_front_surcharge"`,
    );
    await queryRunner.query(`ALTER TABLE "intercity_routes" DROP COLUMN IF EXISTS "front_seat_surcharge"`);
  }
}
