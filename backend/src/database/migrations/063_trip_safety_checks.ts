import { MigrationInterface, QueryRunner } from 'typeorm';

/**
 * Safar xavfsizligi monitori ("RideCheck-lite").
 *
 *  · `trip_safety_checks` — yo'lovchiga "Hammasi joyidami?" so'rovi: uzoq
 *    to'xtash, yo'nalishdan chetlashish yoki haydovchi signali uzilishi
 *    sezilganda. Javob bo'lmasa `respond_by` dan keyin avtomatik SOS
 *    (`sos_alerts.reported_by_role = 'system'`; ustun varchar — o'zgarish
 *    kerak emas). Har buyurtmada har tur bir marta (unikal indeks).
 *  · `platform_settings.trip_safety_*` — chegaralar; admin
 *    `PATCH /settings/global` bilan sozlaydi yoki o'chiradi.
 */
export class TripSafetyChecks1700000006300 implements MigrationInterface {
  name = 'TripSafetyChecks1700000006300';

  public async up(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`
      CREATE TABLE IF NOT EXISTS "trip_safety_checks" (
        "id" uuid NOT NULL DEFAULT uuid_generate_v4(),
        "order_id" uuid NOT NULL,
        "passenger_id" uuid NOT NULL,
        "driver_id" uuid NOT NULL,
        "kind" varchar(30) NOT NULL,
        "status" varchar(20) NOT NULL DEFAULT 'pending',
        "lat" numeric(10,7) NULL,
        "lng" numeric(10,7) NULL,
        "detected_at" timestamptz NOT NULL,
        "respond_by" timestamptz NOT NULL,
        "responded_at" timestamptz NULL,
        "sos_alert_id" uuid NULL,
        CONSTRAINT "PK_trip_safety_checks" PRIMARY KEY ("id"),
        CONSTRAINT "FK_trip_safety_checks_order" FOREIGN KEY ("order_id") REFERENCES "orders"("id") ON DELETE CASCADE
      )
    `);
    await queryRunner.query(
      `CREATE INDEX IF NOT EXISTS "idx_trip_safety_checks_status_respond_by" ON "trip_safety_checks" ("status", "respond_by")`,
    );
    await queryRunner.query(
      `CREATE INDEX IF NOT EXISTS "idx_trip_safety_checks_order" ON "trip_safety_checks" ("order_id")`,
    );
    await queryRunner.query(
      `CREATE UNIQUE INDEX IF NOT EXISTS "uq_trip_safety_checks_order_kind" ON "trip_safety_checks" ("order_id", "kind")`,
    );

    await queryRunner.query(`
      ALTER TABLE "platform_settings"
        ADD COLUMN IF NOT EXISTS "trip_safety_monitor_enabled" boolean NOT NULL DEFAULT true,
        ADD COLUMN IF NOT EXISTS "trip_safety_stop_minutes" int NOT NULL DEFAULT 6,
        ADD COLUMN IF NOT EXISTS "trip_safety_deviation_m" int NOT NULL DEFAULT 1500,
        ADD COLUMN IF NOT EXISTS "trip_safety_signal_minutes" int NOT NULL DEFAULT 3,
        ADD COLUMN IF NOT EXISTS "trip_safety_response_seconds" int NOT NULL DEFAULT 120
    `);
  }

  public async down(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`
      ALTER TABLE "platform_settings"
        DROP COLUMN IF EXISTS "trip_safety_response_seconds",
        DROP COLUMN IF EXISTS "trip_safety_signal_minutes",
        DROP COLUMN IF EXISTS "trip_safety_deviation_m",
        DROP COLUMN IF EXISTS "trip_safety_stop_minutes",
        DROP COLUMN IF EXISTS "trip_safety_monitor_enabled"
    `);
    await queryRunner.query(`DROP TABLE IF EXISTS "trip_safety_checks"`);
  }
}
