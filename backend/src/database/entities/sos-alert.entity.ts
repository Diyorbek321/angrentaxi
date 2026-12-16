import {
  Column,
  CreateDateColumn,
  Entity,
  Index,
  JoinColumn,
  ManyToOne,
  PrimaryGeneratedColumn,
} from 'typeorm';
import { User } from './user.entity';
import { Order } from './order.entity';

export enum SosReporterRole {
  PASSENGER = 'passenger',
  DRIVER = 'driver',
  /**
   * Safar xavfsizligi monitori: yo'lovchi "Hammasi joyidami?" so'roviga
   * muddatda javob bermadi (`modules/safety/trip-safety.service.ts`).
   * `reported_by_user_id` — shu safarning yo'lovchisi.
   */
  SYSTEM = 'system',
}

export enum SosAlertStatus {
  ACTIVE = 'active',
  RESOLVED = 'resolved',
}

// Emergency/SOS alert raised by a passenger or driver mid-trip (Yandex-Go-style
// panic button). Persisted so dispatchers have a durable record beyond the
// realtime 'sos:alert' socket event (see SafetyService.reportSos), and so the
// active list survives a manager reconnecting/refreshing the dashboard.
// Read-path indexes.
// - status + created_at: SafetyService.listActive (active alerts,
//   newest-first) and the still-open count, both polled by the dispatcher
//   dashboard.
// - status + resolved_at: the shift report's "resolved today" count, which
//   filters resolved alerts on resolved_at rather than created_at.
@Index('idx_sos_alerts_status_created_at', ['status', 'createdAt'])
@Index('idx_sos_alerts_status_resolved_at', ['status', 'resolvedAt'])
// Saqlash muddati cron'i (migratsiya 053, INCIDENT-POLICY §6).
@Index('idx_sos_alerts_created_at', ['createdAt'])
@Entity('sos_alerts')
export class SosAlert {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @ManyToOne(() => Order, { eager: false })
  @JoinColumn({ name: 'order_id' })
  order: Order;

  @Column({ name: 'order_id', type: 'uuid' })
  orderId: string;

  // User.id of whoever triggered the alert (either the order's passenger or
  // its driver — see SafetyService.reportSos for the membership check).
  // `system` alertida — safar yo'lovchisi (kim uchun xavotir ko'tarilgan).
  @ManyToOne(() => User, { eager: false })
  @JoinColumn({ name: 'reported_by_user_id' })
  reportedByUser: User;

  @Column({ name: 'reported_by_user_id', type: 'uuid' })
  reportedByUserId: string;

  @Column({ name: 'reported_by_role', type: 'varchar' })
  reportedByRole: SosReporterRole;

  @Column({
    type: 'decimal',
    precision: 10,
    scale: 7,
    transformer: {
      to: (value: number) => value,
      from: (value: string) => parseFloat(value),
    },
  })
  lat: number;

  @Column({
    type: 'decimal',
    precision: 10,
    scale: 7,
    transformer: {
      to: (value: number) => value,
      from: (value: string) => parseFloat(value),
    },
  })
  lng: number;

  @Column({ type: 'varchar', default: SosAlertStatus.ACTIVE })
  status: SosAlertStatus;

  // timestamptz (migratsiya 062): vaqt Node/Postgres mintaqasiga bog'liq emas.
  @CreateDateColumn({ name: 'created_at', type: 'timestamptz' })
  createdAt: Date;

  @Column({ name: 'resolved_at', type: 'timestamptz', nullable: true })
  resolvedAt: Date | null;

  /** Kim yopdi (migratsiya 051) — eski yopilganlarida `null`. */
  @Column({ name: 'resolved_by', type: 'uuid', nullable: true })
  resolvedBy: string | null;

  /** Yopish izohi — majburiy (INCIDENT-POLICY §4). */
  @Column({ name: 'resolution_note', type: 'varchar', length: 500, nullable: true })
  resolutionNote: string | null;
}
