import { MigrationInterface, QueryRunner } from 'typeorm';

/**
 * Mashinasiz kuryer tezliklari (2026-12-15).
 *
 * Prod OSRM'da faqat `car` profili bor, ya'ni piyoda/velosiped/moto kuryerga
 * mashina ETA'si berilardi (matching reytingi ham, mijozga ko'rsatiladigan
 * "N daqiqada yetib keladi" ham). Endi ularning vaqti masofadan chiqariladi:
 * masofa ÷ transport tezligi (`modules/drivers/courier-eta.ts`).
 *
 * `platform_settings`: transport bo'yicha o'rtacha tezlik, km/soat. Standart
 * qiymatlar — piyoda 4.5, velosiped 14, moped/moto 28. Admin
 * `PATCH /settings/couriers` orqali o'zgartiradi. Mashina — o'zgarishsiz (OSRM).
 */
export class CourierSpeeds1700000006100 implements MigrationInterface {
  name = 'CourierSpeeds1700000006100';

  public async up(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`
      ALTER TABLE "platform_settings"
        ADD COLUMN IF NOT EXISTS "courier_foot_speed_kmh" numeric(4,1) NOT NULL DEFAULT 4.5,
        ADD COLUMN IF NOT EXISTS "courier_bicycle_speed_kmh" numeric(4,1) NOT NULL DEFAULT 14,
        ADD COLUMN IF NOT EXISTS "courier_moto_speed_kmh" numeric(4,1) NOT NULL DEFAULT 28
    `);
  }

  public async down(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`
      ALTER TABLE "platform_settings"
        DROP COLUMN IF EXISTS "courier_moto_speed_kmh",
        DROP COLUMN IF EXISTS "courier_bicycle_speed_kmh",
        DROP COLUMN IF EXISTS "courier_foot_speed_kmh"
    `);
  }
}
