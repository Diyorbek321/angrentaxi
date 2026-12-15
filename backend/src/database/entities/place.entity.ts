import {
  Column,
  CreateDateColumn,
  Entity,
  Index,
  PrimaryGeneratedColumn,
  UpdateDateColumn,
} from 'typeorm';

const decimalTransformer = {
  to: (value: number) => value,
  from: (value: string) => parseFloat(value),
};

/**
 * Admin qo'shgan joy — yo'lovchi manzil qidiruvi uchun (migratsiya 060).
 *
 * OSM'dan olingan statik ro'yxatda (`modules/routing/places`) yo'q joylarni
 * ("Dehqon bozori" va h.k.) menejer panelidan qo'shadi. Qidiruvda statik
 * ro'yxat bilan birlashtiriladi va teng moslikda OLDINGA chiqadi.
 *
 * `isActive = false` — qidiruvdan yashirilgan, lekin panelda qoladi.
 */
@Index('idx_places_is_active_name', ['isActive', 'name'])
@Entity('places')
export class Place {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ type: 'varchar', length: 160 })
  name: string;

  /** Boshqa nomlar: ruscha, xalq tilidagi, eski nom. */
  @Column({ name: 'alt_names', type: 'text', array: true, default: () => "'{}'" })
  altNames: string[];

  /** Tur kodi — `PLACE_KINDS` (places.types.ts) dan biri. */
  @Column({ type: 'varchar', length: 24 })
  kind: string;

  /** Ko'cha va uy raqami — qidiruv natijasida izoh sifatida ko'rinadi. */
  @Column({ type: 'varchar', length: 200, nullable: true })
  street: string | null;

  // `decimal`, PostGIS emas: qidiruv xotiradagi keshda haversine bilan ishlaydi.
  @Column({ type: 'decimal', precision: 10, scale: 7, transformer: decimalTransformer })
  lat: number;

  @Column({ type: 'decimal', precision: 10, scale: 7, transformer: decimalTransformer })
  lng: number;

  @Column({ name: 'is_active', type: 'boolean', default: true })
  isActive: boolean;

  @CreateDateColumn({ name: 'created_at', type: 'timestamptz' })
  createdAt: Date;

  @UpdateDateColumn({ name: 'updated_at', type: 'timestamptz' })
  updatedAt: Date;
}
