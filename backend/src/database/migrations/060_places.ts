import { MigrationInterface, QueryRunner } from 'typeorm';

/**
 * Admin qo'shadigan joylar — manzil qidiruvi uchun (2026-12-15).
 *
 * Yo'lovchi qidiruvi (`GET /routing/places`) OSM'dan yig'ilgan statik
 * ro'yxat bo'yicha ishlaydi, lekin OSM'da "Dehqon bozori" kabi joylar yo'q.
 * Bu jadvaldagi FAOL joylar statik ro'yxat bilan birga qidiriladi
 * (`PlacesService`).
 *
 * Migratsiya HECH QANDAY qator qo'ymaydi: jadval bo'sh bo'lsa qidiruv
 * avvalgidek faqat OSM ro'yxati bilan ishlaydi.
 *
 * `kind` uchun CHECK yo'q ATAYLAB: tur kodlari ro'yxati kodda
 * (`places.types.ts`) va u kengayadi — har yangi tur uchun migratsiya
 * yozish shart bo'lmasin. Tekshiruv DTO'da.
 */
export class Places1700000006000 implements MigrationInterface {
  name = 'Places1700000006000';

  public async up(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`
      CREATE TABLE IF NOT EXISTS "places" (
        "id" uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
        "name" varchar(160) NOT NULL,
        "alt_names" text[] NOT NULL DEFAULT '{}',
        "kind" varchar(24) NOT NULL,
        "street" varchar(200) NULL,
        "lat" decimal(10,7) NOT NULL,
        "lng" decimal(10,7) NOT NULL,
        "is_active" boolean NOT NULL DEFAULT true,
        "created_at" timestamptz NOT NULL DEFAULT now(),
        "updated_at" timestamptz NOT NULL DEFAULT now()
      )
    `);
    // Qidiruv keshi faqat faollarni o'qiydi; boshqaruv ro'yxati nom bo'yicha tartiblanadi.
    await queryRunner.query(
      `CREATE INDEX IF NOT EXISTS "idx_places_is_active_name" ON "places" ("is_active", "name")`,
    );
  }

  public async down(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`DROP INDEX IF EXISTS "idx_places_is_active_name"`);
    await queryRunner.query(`DROP TABLE IF EXISTS "places"`);
  }
}
