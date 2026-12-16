import {
  ConflictException,
  ForbiddenException,
  Injectable,
  Logger,
  NotFoundException,
  Optional,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import {
  TripSafetyCheck,
  TripSafetyCheckKind,
  TripSafetyCheckStatus,
} from '../../database/entities/trip-safety-check.entity';
import { SosReporterRole } from '../../database/entities/sos-alert.entity';
import { RealtimeGateway } from '../realtime/realtime.gateway';
import { NotificationsService } from '../notifications/notifications.service';
import { DriversService } from '../drivers/drivers.service';
import { returnedRows } from '../intercity/intercity-seat-ledger';
import { SafetyService } from './safety.service';
import { tripSafetyCheckText } from './trip-safety-texts';
import type { SafetyCheckResponse } from './dto/respond-safety-check.dto';

/** Socket/push shartnomasi (yo'lovchi ilovasi shunga tayanadi). */
export interface SafetyCheckPayload {
  checkId: string;
  orderId: string;
  kind: TripSafetyCheckKind;
  detectedAt: string;
  respondBy: string;
}

export interface SafetyCheckRespondResult {
  checkId: string;
  status: TripSafetyCheckStatus;
  sosAlertId?: string;
}

export interface NewSafetyCheck {
  orderId: string;
  passengerId: string;
  driverId: string;
  kind: TripSafetyCheckKind;
  lat: number | null;
  lng: number | null;
  detectedAt: Date;
  responseSeconds: number;
}

/** Bir tikda ko'riladigan muddati o'tgan so'rovlar — uzoq o'chib turgandan keyin ham yuk cheklangan. */
const ESCALATION_BATCH = 50;

/** Avtomatik SOS sababi (`sos:alert` payload'ida). */
export const SAFETY_CHECK_TIMEOUT_REASON = 'safety_check_timeout';

interface CheckRow {
  id: string;
  order_id: string;
  passenger_id: string;
  driver_id: string;
  kind: TripSafetyCheckKind;
  lat: string | null;
  lng: string | null;
}

export function safetyCheckPayload(
  check: Pick<TripSafetyCheck, 'id' | 'orderId' | 'kind' | 'detectedAt' | 'respondBy'>,
): SafetyCheckPayload {
  return {
    checkId: check.id,
    orderId: check.orderId,
    kind: check.kind,
    detectedAt: new Date(check.detectedAt).toISOString(),
    respondBy: new Date(check.respondBy).toISOString(),
  };
}

function toNumber(value: string | number | null | undefined): number | null {
  if (value === null || value === undefined) return null;
  const n = Number(value);
  return Number.isFinite(n) ? n : null;
}

/**
 * Safar xavfsizligi so'rovlari ("Hammasi joyidami?"): yaratish, yo'lovchi
 * javobi, javobsiz qolganini avtomatik SOS ga ko'tarish, safar tugaganda
 * yopish. Sezish (qachon so'rash) — `TripSafetyMonitor`.
 *
 * Holat o'tishlari hammasi SHARTLI UPDATE (`status = 'pending'`): bir nechta
 * instans yoki javob + eskalatsiya bir vaqtda kelsa, faqat bittasi yutadi.
 */
@Injectable()
export class TripSafetyService {
  private readonly logger = new Logger(TripSafetyService.name);

  constructor(
    @InjectRepository(TripSafetyCheck)
    private readonly checkRepository: Repository<TripSafetyCheck>,
    private readonly safetyService: SafetyService,
    private readonly realtimeGateway: RealtimeGateway,
    private readonly notificationsService: NotificationsService,
    // Javobda ham, so'rovda ham koordinata bo'lmasa — haydovchining oxirgi joyi.
    @Optional() private readonly driversService?: DriversService,
  ) {}

  /**
   * So'rov yaratadi va yo'lovchiga (socket + push) hamda dispetcherlarga
   * yuboradi. Shu buyurtmada shu tur allaqachon bo'lsa (unikal indeks) —
   * `null`, hech kim bezovta qilinmaydi.
   */
  async createCheck(input: NewSafetyCheck): Promise<TripSafetyCheck | null> {
    const respondBy = new Date(input.detectedAt.getTime() + input.responseSeconds * 1000);
    const rows = returnedRows<{ id: string }>(
      await this.checkRepository.query(
        `INSERT INTO "trip_safety_checks"
           ("order_id", "passenger_id", "driver_id", "kind", "status", "lat", "lng", "detected_at", "respond_by")
         VALUES ($1, $2, $3, $4, 'pending', $5, $6, $7, $8)
         ON CONFLICT ("order_id", "kind") DO NOTHING
         RETURNING "id"`,
        [
          input.orderId,
          input.passengerId,
          input.driverId,
          input.kind,
          input.lat,
          input.lng,
          input.detectedAt,
          respondBy,
        ],
      ),
    );
    if (rows.length === 0) return null;

    const check = this.checkRepository.create({
      id: rows[0].id,
      orderId: input.orderId,
      passengerId: input.passengerId,
      driverId: input.driverId,
      kind: input.kind,
      status: TripSafetyCheckStatus.PENDING,
      lat: input.lat,
      lng: input.lng,
      detectedAt: input.detectedAt,
      respondBy,
      respondedAt: null,
      sosAlertId: null,
    });

    this.logger.warn(`Xavfsizlik so'rovi ${check.id}: ${check.kind}, buyurtma ${check.orderId}`);

    const payload = safetyCheckPayload(check);
    this.realtimeGateway.emitToUser(check.passengerId, 'safety:check', payload);
    this.realtimeGateway.emitToManagers('safety:check', { ...payload, driverId: check.driverId });
    await this.notificationsService.notifyPassengerSafetyCheck(
      check.passengerId,
      (language) => tripSafetyCheckText(check.kind, language),
      { type: 'safety_check', ...payload },
      respondBy.getTime(),
    );
    return check;
  }

  /** Yo'lovchining shu buyurtmadagi kutilayotgan so'rovi (ilova qayta ochilganda). */
  async getActive(orderId: string, passengerId: string): Promise<SafetyCheckPayload | null> {
    const check = await this.checkRepository.findOne({
      where: { orderId, passengerId, status: TripSafetyCheckStatus.PENDING },
      order: { detectedAt: 'DESC' },
    });
    return check ? safetyCheckPayload(check) : null;
  }

  /**
   * Yo'lovchi javobi. Faqat so'rov egasi va faqat `pending` paytida (aks
   * holda 409 — masalan, allaqachon avtomatik SOS ga ko'tarilgan).
   * `help` — yo'lovchi nomidan oddiy SOS (`SafetyService.reportSos`).
   */
  async respond(
    checkId: string,
    userId: string,
    response: SafetyCheckResponse,
    coords: { lat?: number; lng?: number } = {},
  ): Promise<SafetyCheckRespondResult> {
    const check = await this.checkRepository.findOne({ where: { id: checkId } });
    if (!check) throw new NotFoundException(`Safety check ${checkId} not found`);
    if (check.passengerId !== userId) throw new ForbiddenException('Bu so\'rov sizga tegishli emas');
    if (check.status !== TripSafetyCheckStatus.PENDING) {
      throw new ConflictException('So\'rovga javob berish muddati tugagan');
    }

    const status = response === 'help' ? TripSafetyCheckStatus.HELP : TripSafetyCheckStatus.OK;
    const claimed = await this.checkRepository.update(
      { id: checkId, status: TripSafetyCheckStatus.PENDING },
      { status, respondedAt: new Date() },
    );
    if (!claimed.affected) {
      throw new ConflictException('So\'rovga javob berish muddati tugagan');
    }

    let sosAlertId: string | undefined;
    if (status === TripSafetyCheckStatus.HELP) {
      const point = await this.resolvePoint(check, coords);
      const alert = await this.safetyService.reportSos(check.orderId, userId, SosReporterRole.PASSENGER, point);
      sosAlertId = alert.id;
      await this.checkRepository.update({ id: checkId }, { sosAlertId });
    }

    this.emitClosed(check, status, sosAlertId);
    return { checkId, status, ...(sosAlertId && { sosAlertId }) };
  }

  /**
   * Muddati o'tgan `pending` so'rovlar → `escalated` + avtomatik SOS
   * (`system`). `FOR UPDATE SKIP LOCKED` — parallel instans bir so'rovni
   * ikki marta ko'tarmaydi.
   */
  async escalateOverdue(): Promise<number> {
    const rows = returnedRows<CheckRow>(
      await this.checkRepository.query(
        `UPDATE "trip_safety_checks" SET "status" = 'escalated'
          WHERE "id" IN (
            SELECT "id" FROM "trip_safety_checks"
             WHERE "status" = 'pending' AND "respond_by" <= now()
             ORDER BY "respond_by"
             LIMIT ${ESCALATION_BATCH}
             FOR UPDATE SKIP LOCKED)
            AND "status" = 'pending'
          RETURNING "id", "order_id", "passenger_id", "driver_id", "kind", "lat", "lng"`,
      ),
    );

    for (const row of rows) {
      try {
        const point = await this.resolvePoint(
          { driverId: row.driver_id, lat: toNumber(row.lat), lng: toNumber(row.lng) },
          {},
        );
        const alert = await this.safetyService.raiseSystemSos({
          orderId: row.order_id,
          passengerId: row.passenger_id,
          lat: point.lat,
          lng: point.lng,
          reason: `${SAFETY_CHECK_TIMEOUT_REASON}:${row.kind}`,
          safetyCheckId: row.id,
        });
        await this.checkRepository.update({ id: row.id }, { sosAlertId: alert.id });
        this.emitClosed(
          { id: row.id, orderId: row.order_id, passengerId: row.passenger_id },
          TripSafetyCheckStatus.ESCALATED,
          alert.id,
        );
      } catch (err) {
        // Holat allaqachon `escalated` — keyingi tikda qayta urinilmaydi;
        // dispetcher baribir `safety:check` ni ko'rgan.
        this.logger.error(`Avtomatik SOS yiqildi (so'rov ${row.id}): ${(err as Error).message}`);
      }
    }
    return rows.length;
  }

  /** Safar tugagan/bekor bo'lgan buyurtmalarning kutilayotgan so'rovlari → `closed`. */
  async closeFinishedTrips(): Promise<number> {
    const rows = returnedRows<CheckRow>(
      await this.checkRepository.query(
        `UPDATE "trip_safety_checks" c SET "status" = 'closed'
           FROM "orders" o
          WHERE o."id" = c."order_id" AND c."status" = 'pending' AND o."status" <> 'in_progress'
          RETURNING c."id", c."order_id", c."passenger_id"`,
      ),
    );
    for (const row of rows) {
      this.emitClosed(
        { id: row.id, orderId: row.order_id, passengerId: row.passenger_id },
        TripSafetyCheckStatus.CLOSED,
      );
    }
    return rows.length;
  }

  /** Javob koordinatasi → so'rovdagi → haydovchining oxirgi joyi. */
  private async resolvePoint(
    check: Pick<TripSafetyCheck, 'driverId' | 'lat' | 'lng'>,
    coords: { lat?: number; lng?: number },
  ): Promise<{ lat: number; lng: number }> {
    if (typeof coords.lat === 'number' && typeof coords.lng === 'number') {
      return { lat: coords.lat, lng: coords.lng };
    }
    if (check.lat !== null && check.lng !== null) return { lat: check.lat, lng: check.lng };
    const last = await this.driversService?.getLastLocationByUserId(check.driverId).catch(() => null);
    if (last) return last;
    // `sos_alerts.lat/lng` NOT NULL — joy umuman noma'lum bo'lsa ham SOS ketishi shart.
    this.logger.warn(`Xavfsizlik SOS uchun joy noma'lum (haydovchi ${check.driverId}) — 0,0 yozildi`);
    return { lat: 0, lng: 0 };
  }

  private emitClosed(
    check: Pick<TripSafetyCheck, 'id' | 'orderId' | 'passengerId'>,
    status: TripSafetyCheckStatus,
    sosAlertId?: string,
  ): void {
    const payload = { checkId: check.id, status, ...(sosAlertId && { sosAlertId }) };
    this.realtimeGateway.emitToUser(check.passengerId, 'safety:check:closed', payload);
    this.realtimeGateway.emitToManagers('safety:check:closed', { ...payload, orderId: check.orderId });
  }
}
