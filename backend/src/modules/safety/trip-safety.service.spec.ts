import { ConflictException, ForbiddenException, NotFoundException } from '@nestjs/common';
import {
  TripSafetyCheck,
  TripSafetyCheckKind,
  TripSafetyCheckStatus,
} from '../../database/entities/trip-safety-check.entity';
import { SosReporterRole } from '../../database/entities/sos-alert.entity';
import { TripSafetyService } from './trip-safety.service';
import type { SafetyService } from './safety.service';
import type { RealtimeGateway } from '../realtime/realtime.gateway';
import type { NotificationsService } from '../notifications/notifications.service';
import type { DriversService } from '../drivers/drivers.service';

const DETECTED = new Date('2026-12-16T10:00:00.000Z');
const RESPOND_BY = new Date('2026-12-16T10:02:00.000Z');

function pendingCheck(over: Partial<TripSafetyCheck> = {}): TripSafetyCheck {
  return {
    id: 'check-1',
    orderId: 'order-1',
    passengerId: 'passenger-1',
    driverId: 'driver-1',
    kind: TripSafetyCheckKind.LONG_STOP,
    status: TripSafetyCheckStatus.PENDING,
    lat: 41.01,
    lng: 70.14,
    detectedAt: DETECTED,
    respondBy: RESPOND_BY,
    respondedAt: null,
    sosAlertId: null,
    ...over,
  };
}

describe('TripSafetyService', () => {
  let repo: { query: jest.Mock; findOne: jest.Mock; update: jest.Mock; create: jest.Mock };
  let safety: { reportSos: jest.Mock; raiseSystemSos: jest.Mock };
  let gateway: { emitToUser: jest.Mock; emitToManagers: jest.Mock };
  let notifications: { notifyPassengerSafetyCheck: jest.Mock };
  let drivers: { getLastLocationByUserId: jest.Mock };
  let service: TripSafetyService;

  beforeEach(() => {
    repo = {
      query: jest.fn(),
      findOne: jest.fn(),
      update: jest.fn(async () => ({ affected: 1 })),
      create: jest.fn((data) => ({ ...data })),
    };
    safety = {
      reportSos: jest.fn(async () => ({ id: 'sos-1' })),
      raiseSystemSos: jest.fn(async () => ({ id: 'sos-sys-1' })),
    };
    gateway = { emitToUser: jest.fn(), emitToManagers: jest.fn() };
    notifications = { notifyPassengerSafetyCheck: jest.fn(async () => undefined) };
    drivers = { getLastLocationByUserId: jest.fn(async () => ({ lat: 41.2, lng: 70.2 })) };
    service = new TripSafetyService(
      repo as never,
      safety as unknown as SafetyService,
      gateway as unknown as RealtimeGateway,
      notifications as unknown as NotificationsService,
      drivers as unknown as DriversService,
    );
  });

  describe('createCheck', () => {
    const input = {
      orderId: 'order-1',
      passengerId: 'passenger-1',
      driverId: 'driver-1',
      kind: TripSafetyCheckKind.ROUTE_DEVIATION,
      lat: 41.01,
      lng: 70.14,
      detectedAt: DETECTED,
      responseSeconds: 120,
    };
    const payload = {
      checkId: 'check-1',
      orderId: 'order-1',
      kind: 'route_deviation',
      detectedAt: '2026-12-16T10:00:00.000Z',
      respondBy: '2026-12-16T10:02:00.000Z',
    };

    it('inserts with respond_by = detectedAt + response seconds and notifies passenger + managers', async () => {
      repo.query.mockResolvedValue([{ id: 'check-1' }]);

      const check = await service.createCheck(input);

      expect(check?.id).toBe('check-1');
      const [sql, params] = repo.query.mock.calls[0];
      expect(sql).toContain('ON CONFLICT ("order_id", "kind") DO NOTHING');
      expect(params[7]).toEqual(RESPOND_BY);
      expect(gateway.emitToUser).toHaveBeenCalledWith('passenger-1', 'safety:check', payload);
      expect(gateway.emitToManagers).toHaveBeenCalledWith('safety:check', { ...payload, driverId: 'driver-1' });

      const [userId, text, data, expiresAt] = notifications.notifyPassengerSafetyCheck.mock.calls[0];
      expect(userId).toBe('passenger-1');
      expect(data).toEqual({ type: 'safety_check', ...payload });
      expect(Object.values(data).every((v) => typeof v === 'string')).toBe(true);
      expect(expiresAt).toBe(RESPOND_BY.getTime());
      expect(text('uz').title).toBe('Hammasi joyidami?');
      expect(text('ru').title).toBe('Всё в порядке?');
    });

    it('returns null and stays silent when this kind was already raised for the order', async () => {
      repo.query.mockResolvedValue([]);

      await expect(service.createCheck(input)).resolves.toBeNull();
      expect(gateway.emitToUser).not.toHaveBeenCalled();
      expect(notifications.notifyPassengerSafetyCheck).not.toHaveBeenCalled();
    });
  });

  describe('respond', () => {
    it('404 when the check does not exist', async () => {
      repo.findOne.mockResolvedValue(null);
      await expect(service.respond('check-1', 'passenger-1', 'ok')).rejects.toBeInstanceOf(NotFoundException);
    });

    it("403 for anyone but the check's passenger (driver included)", async () => {
      repo.findOne.mockResolvedValue(pendingCheck());
      await expect(service.respond('check-1', 'driver-1', 'ok')).rejects.toBeInstanceOf(ForbiddenException);
      expect(repo.update).not.toHaveBeenCalled();
    });

    it('409 when the check is no longer pending', async () => {
      repo.findOne.mockResolvedValue(pendingCheck({ status: TripSafetyCheckStatus.ESCALATED }));
      await expect(service.respond('check-1', 'passenger-1', 'ok')).rejects.toBeInstanceOf(ConflictException);
    });

    it('409 when escalation wins the race (conditional update hits 0 rows)', async () => {
      repo.findOne.mockResolvedValue(pendingCheck());
      repo.update.mockResolvedValueOnce({ affected: 0 });
      await expect(service.respond('check-1', 'passenger-1', 'help')).rejects.toBeInstanceOf(ConflictException);
      expect(safety.reportSos).not.toHaveBeenCalled();
    });

    it("'ok' marks the check ok and closes it for passenger and managers", async () => {
      repo.findOne.mockResolvedValue(pendingCheck());

      await expect(service.respond('check-1', 'passenger-1', 'ok')).resolves.toEqual({
        checkId: 'check-1',
        status: 'ok',
      });
      expect(repo.update).toHaveBeenCalledWith(
        { id: 'check-1', status: TripSafetyCheckStatus.PENDING },
        expect.objectContaining({ status: TripSafetyCheckStatus.OK, respondedAt: expect.any(Date) }),
      );
      expect(safety.reportSos).not.toHaveBeenCalled();
      expect(gateway.emitToUser).toHaveBeenCalledWith('passenger-1', 'safety:check:closed', {
        checkId: 'check-1',
        status: 'ok',
      });
      expect(gateway.emitToManagers).toHaveBeenCalledWith('safety:check:closed', {
        checkId: 'check-1',
        status: 'ok',
        orderId: 'order-1',
      });
    });

    it("'help' raises a passenger SOS at the body coordinates and stores its id", async () => {
      repo.findOne.mockResolvedValue(pendingCheck());

      const result = await service.respond('check-1', 'passenger-1', 'help', { lat: 41.5, lng: 70.5 });

      expect(result).toEqual({ checkId: 'check-1', status: 'help', sosAlertId: 'sos-1' });
      expect(safety.reportSos).toHaveBeenCalledWith('order-1', 'passenger-1', SosReporterRole.PASSENGER, {
        lat: 41.5,
        lng: 70.5,
      });
      expect(repo.update).toHaveBeenCalledWith({ id: 'check-1' }, { sosAlertId: 'sos-1' });
      expect(gateway.emitToUser).toHaveBeenCalledWith('passenger-1', 'safety:check:closed', {
        checkId: 'check-1',
        status: 'help',
        sosAlertId: 'sos-1',
      });
    });

    it("'help' without body coordinates falls back to the check's coordinates", async () => {
      repo.findOne.mockResolvedValue(pendingCheck());
      await service.respond('check-1', 'passenger-1', 'help');
      expect(safety.reportSos).toHaveBeenCalledWith('order-1', 'passenger-1', SosReporterRole.PASSENGER, {
        lat: 41.01,
        lng: 70.14,
      });
    });

    it("'help' with no coordinates anywhere uses the driver's last location", async () => {
      repo.findOne.mockResolvedValue(pendingCheck({ lat: null, lng: null }));
      await service.respond('check-1', 'passenger-1', 'help');
      expect(drivers.getLastLocationByUserId).toHaveBeenCalledWith('driver-1');
      expect(safety.reportSos).toHaveBeenCalledWith('order-1', 'passenger-1', SosReporterRole.PASSENGER, {
        lat: 41.2,
        lng: 70.2,
      });
    });
  });

  describe('escalateOverdue', () => {
    const row = {
      id: 'check-1',
      order_id: 'order-1',
      passenger_id: 'passenger-1',
      driver_id: 'driver-1',
      kind: 'signal_lost',
      lat: '41.0100000',
      lng: '70.1400000',
    };

    it('claims overdue pending checks and raises a SYSTEM SOS for each', async () => {
      // TypeORM UPDATE ... RETURNING → [rows, count].
      repo.query.mockResolvedValue([[row], 1]);

      await expect(service.escalateOverdue()).resolves.toBe(1);

      const [sql] = repo.query.mock.calls[0];
      expect(sql).toContain(`"status" = 'pending' AND "respond_by" <= now()`);
      expect(sql).toContain('FOR UPDATE SKIP LOCKED');
      expect(safety.raiseSystemSos).toHaveBeenCalledWith({
        orderId: 'order-1',
        passengerId: 'passenger-1',
        lat: 41.01,
        lng: 70.14,
        reason: 'safety_check_timeout:signal_lost',
        safetyCheckId: 'check-1',
      });
      expect(repo.update).toHaveBeenCalledWith({ id: 'check-1' }, { sosAlertId: 'sos-sys-1' });
      expect(gateway.emitToUser).toHaveBeenCalledWith('passenger-1', 'safety:check:closed', {
        checkId: 'check-1',
        status: 'escalated',
        sosAlertId: 'sos-sys-1',
      });
    });

    it('keeps going when one SOS fails', async () => {
      repo.query.mockResolvedValue([[row, { ...row, id: 'check-2', order_id: 'order-2' }], 2]);
      safety.raiseSystemSos.mockRejectedValueOnce(new Error('db down'));

      await service.escalateOverdue();

      expect(safety.raiseSystemSos).toHaveBeenCalledTimes(2);
      expect(repo.update).toHaveBeenCalledWith({ id: 'check-2' }, { sosAlertId: 'sos-sys-1' });
    });

    it('does nothing when nothing is overdue', async () => {
      repo.query.mockResolvedValue([[], 0]);
      await expect(service.escalateOverdue()).resolves.toBe(0);
      expect(safety.raiseSystemSos).not.toHaveBeenCalled();
    });
  });

  describe('closeFinishedTrips', () => {
    it('closes pending checks of orders that left in_progress and tells the passenger', async () => {
      repo.query.mockResolvedValue([[{ id: 'check-1', order_id: 'order-1', passenger_id: 'passenger-1' }], 1]);

      await expect(service.closeFinishedTrips()).resolves.toBe(1);

      expect(repo.query.mock.calls[0][0]).toContain(`o."status" <> 'in_progress'`);
      expect(gateway.emitToUser).toHaveBeenCalledWith('passenger-1', 'safety:check:closed', {
        checkId: 'check-1',
        status: 'closed',
      });
    });
  });

  describe('getActive', () => {
    it("returns the passenger's own pending check for the order", async () => {
      repo.findOne.mockResolvedValue(pendingCheck());

      await expect(service.getActive('order-1', 'passenger-1')).resolves.toEqual({
        checkId: 'check-1',
        orderId: 'order-1',
        kind: 'long_stop',
        detectedAt: '2026-12-16T10:00:00.000Z',
        respondBy: '2026-12-16T10:02:00.000Z',
      });
      expect(repo.findOne).toHaveBeenCalledWith(
        expect.objectContaining({
          where: { orderId: 'order-1', passengerId: 'passenger-1', status: TripSafetyCheckStatus.PENDING },
        }),
      );
    });

    it('returns null when there is none', async () => {
      repo.findOne.mockResolvedValue(null);
      await expect(service.getActive('order-1', 'passenger-1')).resolves.toBeNull();
    });
  });
});
