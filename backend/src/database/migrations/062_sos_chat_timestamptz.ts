import { MigrationInterface, QueryRunner } from 'typeorm';

/**
 * SOS va safar chati vaqtlari `timestamptz` ga (todo: "SOS/chat `created_at`
 * timezone'siz — vaqt 5 soat siljiydi").
 *
 * Ustunlar: `sos_alerts.created_at`, `sos_alerts.resolved_at`,
 * `trip_messages.created_at` — baseline'dan beri `timestamp` (mintaqasiz).
 * Bunday ustundagi qiymat qaysi soatda yozilganiga bog'liq:
 *
 *  · `created_at` — `DEFAULT now()`, ya'ni Postgres SESSIYASI vaqti.
 *    7f04ce8 gacha prod sessiyasi UTC edi, Node esa Asia/Tashkent: qator UTC
 *    devor-soatida yozilib, Toshkent deb o'qilardi — panel va ilovada 5 soat
 *    erta. 7f04ce8 sessiyani Node bilan tengladi (`db-session-timezone.ts`),
 *    shundan beri yoziladigan qiymat — TOSHKENT devor-soati.
 *  · `resolved_at` — Node'dan JS `Date` (pg drayveri mahalliy vaqtni
 *    yuboradi, `timestamp` ofsetni tashlaydi) — har doim TOSHKENT devor-soati.
 *
 * Shuning uchun eski qiymatlar ANIQ `Asia/Tashkent` deb talqin qilinadi
 * (`USING col AT TIME ZONE 'Asia/Tashkent'`). Sessiya mintaqasiga
 * tayanilmaydi: migratsiya CLI'dan boshqa `TZ` bilan ishga tushsa ham
 * natija bir xil. `timestamptz` dan keyin vaqt Node/Postgres mintaqasiga
 * bog'liq emas.
 *
 * ⚠️ 7f04ce8 prod'ga chiqqunga qadar yozilgan `created_at` lar aslida UTC edi:
 * ular avvalgidek 5 soat erta qoladi (todo "Eski yozuvlar vaqti" — faqat
 * ko'rinish). Deploy vaqti bazada qayd etilmagan, shuning uchun migratsiya
 * ularni taxmin qilmaydi. Kerak bo'lsa, deploy vaqti aniq ma'lum bo'lganda
 * qo'lda (har jadval uchun):
 *   UPDATE sos_alerts SET created_at = created_at + interval '5 hours'
 *    WHERE created_at < '<7f04ce8 deploy vaqti>'::timestamptz;
 * Bu qatorlar `evidence_retention_days` (180 kun) o'tgach o'zi o'chadi.
 *
 * Takroran ishlatilsa xavfsiz: ustun allaqachon `timestamptz` bo'lsa tegilmaydi
 * (aks holda ikkinchi `AT TIME ZONE` vaqtni yana 5 soat surardi).
 */
const COLUMNS: ReadonlyArray<readonly [table: string, column: string]> = [
  ['sos_alerts', 'created_at'],
  ['sos_alerts', 'resolved_at'],
  ['trip_messages', 'created_at'],
];

const ZONE = 'Asia/Tashkent';

function convert(table: string, column: string, to: 'timestamptz' | 'timestamp', from: string): string {
  return `
    DO $$
    BEGIN
      IF EXISTS (
        SELECT 1 FROM information_schema.columns
         WHERE table_schema = current_schema() AND table_name = '${table}'
           AND column_name = '${column}' AND data_type = '${from}'
      ) THEN
        ALTER TABLE "${table}"
          ALTER COLUMN "${column}" TYPE ${to} USING "${column}" AT TIME ZONE '${ZONE}';
      END IF;
    END $$`;
}

export class SosChatTimestamptz1700000006200 implements MigrationInterface {
  name = 'SosChatTimestamptz1700000006200';

  public async up(queryRunner: QueryRunner): Promise<void> {
    // `timestamp AT TIME ZONE z` → timestamptz: qiymat z devor-soati deb olinadi.
    // DEFAULT now() o'zgarishsiz qoladi (endi u mutlaq lahza yozadi).
    for (const [table, column] of COLUMNS) {
      await queryRunner.query(convert(table, column, 'timestamptz', 'timestamp without time zone'));
    }
  }

  public async down(queryRunner: QueryRunner): Promise<void> {
    // `timestamptz AT TIME ZONE z` → timestamp: lahza yana Toshkent devor-soatiga.
    for (const [table, column] of COLUMNS) {
      await queryRunner.query(convert(table, column, 'timestamp', 'timestamp with time zone'));
    }
  }
}
