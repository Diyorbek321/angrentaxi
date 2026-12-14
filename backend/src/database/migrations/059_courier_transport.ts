import { MigrationInterface, QueryRunner } from 'typeorm';

/**
 * Mashinasiz kuryerlar: piyoda, velosiped, moped/mototsikl (2026-12-14).
 *
 * 1. `drivers.courier_transport` — foot | bicycle | moto | car. NULL —
 *    mashina: migratsiyadan oldingi butun park mashinada, hech kim
 *    o'zgarmaydi (`modules/drivers/courier-transport.ts`).
 *
 * 2. `driver_verification_requirements.transports` — talab qaysi
 *    transportlarga tegishli. NULL — hammaga (eski ma'no saqlanadi).
 *    Mashina rasmlari va guvohnoma/texpasport faqat transportli
 *    kuryerlarga; piyoda va velosipedchidan pasport + selfi (+ velosiped
 *    rasmi). Aks holda 7 ta mashina rasmi velosipedchini hech qachon
 *    liniyaga chiqarmasdi.
 *
 * 3. Yangi talablar: velosiped rasmi (90 kunda), moto old va yon rasmlari
 *    (30 kunda). Muhlat 5 kun — yangi qoida hech kimni darhol bloklamaydi.
 *
 * 4. `platform_settings`: transport bo'yicha masofa chegaralari va kuryer
 *    minimal yoshi (18).
 */
export class CourierTransport1700000005900 implements MigrationInterface {
  name = 'CourierTransport1700000005900';

  public async up(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`ALTER TABLE "drivers" ADD COLUMN IF NOT EXISTS "courier_transport" varchar(16)`);
    await queryRunner.query(`ALTER TABLE "drivers" DROP CONSTRAINT IF EXISTS "chk_drivers_courier_transport"`);
    await queryRunner.query(
      `ALTER TABLE "drivers" ADD CONSTRAINT "chk_drivers_courier_transport"
         CHECK ("courier_transport" IS NULL OR "courier_transport" IN ('foot','bicycle','moto','car'))`,
    );

    await queryRunner.query(
      `ALTER TABLE "driver_verification_requirements" ADD COLUMN IF NOT EXISTS "transports" varchar(16)[]`,
    );
    // Mashina rasmlari — faqat mashina.
    await queryRunner.query(
      `UPDATE "driver_verification_requirements" SET "transports" = '{car}'
        WHERE "code" IN ('vehicle_photo_front','vehicle_photo_back','vehicle_photo_left','vehicle_photo_right',
                         'vehicle_photo_front_seats','vehicle_photo_rear_seats','vehicle_photo_trunk',
                         'vehicle_photo_cargo_bay')
          AND "transports" IS NULL`,
    );
    // Guvohnoma va texpasport — mashina va moto.
    await queryRunner.query(
      `UPDATE "driver_verification_requirements" SET "transports" = '{car,moto}'
        WHERE "code" IN ('license_front','license_back','vehicle_registration') AND "transports" IS NULL`,
    );

    await queryRunner.query(`
      INSERT INTO "driver_verification_requirements"
        ("code", "label", "hint", "kind", "service_type", "vehicle_type", "transports",
         "cadence_days", "grace_days", "is_required", "is_active", "sort_order")
      VALUES
        ('bicycle_photo', 'Velosiped', 'Velosiped to''liq tushsin, yoningizda turgan holda', 'vehicle_photo',
         NULL, NULL, '{bicycle}', 90, 5, true, true, 52),
        ('moto_photo_front', 'Moped/mototsikl old tomondan', 'Davlat raqami ko''rinsin', 'vehicle_photo',
         NULL, NULL, '{moto}', 30, 5, true, true, 54),
        ('moto_photo_side', 'Moped/mototsikl yon tomondan', 'Transport to''liq tushsin', 'vehicle_photo',
         NULL, NULL, '{moto}', 30, 5, true, true, 56)
      ON CONFLICT ("code") DO NOTHING
    `);

    await queryRunner.query(`
      ALTER TABLE "platform_settings"
        ADD COLUMN IF NOT EXISTS "courier_foot_max_km" numeric(5,1) NOT NULL DEFAULT 2,
        ADD COLUMN IF NOT EXISTS "courier_bicycle_max_km" numeric(5,1) NOT NULL DEFAULT 5,
        ADD COLUMN IF NOT EXISTS "courier_moto_max_km" numeric(5,1) NOT NULL DEFAULT 12,
        ADD COLUMN IF NOT EXISTS "courier_min_age" int NOT NULL DEFAULT 18
    `);
  }

  public async down(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`
      ALTER TABLE "platform_settings"
        DROP COLUMN IF EXISTS "courier_min_age",
        DROP COLUMN IF EXISTS "courier_moto_max_km",
        DROP COLUMN IF EXISTS "courier_bicycle_max_km",
        DROP COLUMN IF EXISTS "courier_foot_max_km"
    `);
    await queryRunner.query(
      `DELETE FROM "driver_verification_requirements" WHERE "code" IN ('bicycle_photo','moto_photo_front','moto_photo_side')`,
    );
    await queryRunner.query(`ALTER TABLE "driver_verification_requirements" DROP COLUMN IF EXISTS "transports"`);
    await queryRunner.query(`ALTER TABLE "drivers" DROP CONSTRAINT IF EXISTS "chk_drivers_courier_transport"`);
    await queryRunner.query(`ALTER TABLE "drivers" DROP COLUMN IF EXISTS "courier_transport"`);
  }
}
