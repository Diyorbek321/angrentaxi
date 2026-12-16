import { Column, Entity, Index, PrimaryGeneratedColumn } from 'typeorm';

/** Monitor nimani sezdi (`modules/safety/trip-safety-detector.ts`). */
export enum TripSafetyCheckKind {
  LONG_STOP = 'long_stop',
  ROUTE_DEVIATION = 'route_deviation',
  SIGNAL_LOST = 'signal_lost',
}

/**
 * pending   — yo'lovchidan javob kutilmoqda (`respond_by` gacha);
 * ok        — yo'lovchi "hammasi joyida" dedi;
 * help      — yo'lovchi yordam so'radi → SOS (yo'lovchi nomidan);
 * escalated — muddatda javob yo'q → avtomatik SOS (`system`);
 * closed    — safar tugadi/bekor bo'ldi, javob endi kerak emas.
 */
export enum TripSafetyCheckStatus {
  PENDING = 'pending',
  OK = 'ok',
  HELP = 'help',
  ESCALATED = 'escalated',
  CLOSED = 'closed',
}

/**
 * Safar xavfsizligi so'rovi ("Hammasi joyidami?", migratsiya 063).
 *
 * Har buyurtmada har tur ko'pi bilan BIR marta — `uq_trip_safety_checks_order_kind`
 * (bir nechta instans bir vaqtda sezsa ham ikkinchi so'rov paydo bo'lmaydi).
 */
@Index('idx_trip_safety_checks_status_respond_by', ['status', 'respondBy'])
@Index('idx_trip_safety_checks_order', ['orderId'])
@Index('uq_trip_safety_checks_order_kind', ['orderId', 'kind'], { unique: true })
@Entity('trip_safety_checks')
export class TripSafetyCheck {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ name: 'order_id', type: 'uuid' })
  orderId: string;

  @Column({ name: 'passenger_id', type: 'uuid' })
  passengerId: string;

  /** Haydovchining `users.id` si (`orders.driver_id` bilan bir xil). */
  @Column({ name: 'driver_id', type: 'uuid' })
  driverId: string;

  @Column({ type: 'varchar', length: 30 })
  kind: TripSafetyCheckKind;

  @Column({ type: 'varchar', length: 20, default: TripSafetyCheckStatus.PENDING })
  status: TripSafetyCheckStatus;

  /** Sezilgan paytdagi haydovchi joyi (joylashuv hech kelmagan bo'lsa `null`). */
  @Column({
    type: 'decimal',
    precision: 10,
    scale: 7,
    nullable: true,
    transformer: {
      to: (value: number | null) => value,
      from: (value: string | null) => (value === null ? null : parseFloat(value)),
    },
  })
  lat: number | null;

  @Column({
    type: 'decimal',
    precision: 10,
    scale: 7,
    nullable: true,
    transformer: {
      to: (value: number | null) => value,
      from: (value: string | null) => (value === null ? null : parseFloat(value)),
    },
  })
  lng: number | null;

  @Column({ name: 'detected_at', type: 'timestamptz' })
  detectedAt: Date;

  @Column({ name: 'respond_by', type: 'timestamptz' })
  respondBy: Date;

  @Column({ name: 'responded_at', type: 'timestamptz', nullable: true })
  respondedAt: Date | null;

  @Column({ name: 'sos_alert_id', type: 'uuid', nullable: true })
  sosAlertId: string | null;
}
