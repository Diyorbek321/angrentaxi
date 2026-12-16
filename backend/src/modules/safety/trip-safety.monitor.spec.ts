import { TripSafetyCheckKind } from '../../database/entities/trip-safety-check.entity';
import { DEFAULT_TRIP_SAFETY_SETTINGS, TripSafetySettings } from '../settings/trip-safety-settings';
import type { SettingsService } from '../settings/settings.service';
import type { TripSafetyService } from './trip-safety.service';
import {
  ActiveTripRow,
  TRIP_SAFETY_ORDERS_KEY,
  TripSafetyMonitor,
  tripSafetyStateKey,
} from './trip-safety.monitor';

/** Minimal xotiradagi Redis — monitor ishlatadigan buyruqlargina. */
class FakeRedis {
  kv = new Map<string, string>();
  sets = new Map<string, Set<string>>();
  async get(key: string) {
    return this.kv.get(key) ?? null;
  }
  async set(key: string, value: string) {
    this.kv.set(key, value);
    return 'OK';
  }
  async del(...keys: string[]) {
    keys.forEach((k) => this.kv.delete(k));
    return keys.length;
  }
  async sadd(key: string, ...members: string[]) {
    const set = this.sets.get(key) ?? new Set<string>();
    members.forEach((m) => set.add(m));
    this.sets.set(key, set);
    return members.length;
  }
  async srem(key: string, ...members: string[]) {
    members.forEach((m) => this.sets.get(key)?.delete(m));
    return members.length;
  }
  async smembers(key: string) {
    return [...(this.sets.get(key) ?? [])];
  }
}

const DROPOFF = { lat: 41.0167, lng: 70.1436 };
const MIN = 60_000;

function trip(over: Partial<ActiveTripRow> = {}): ActiveTripRow {
  return {
    id: 'order-1',
    passenger_id: 'passenger-1',
    driver_id: 'driver-1',
    dropoff_lat: String(DROPOFF.lat),
    dropoff_lng: String(DROPOFF.lng),
    lat: '41.0000000',
    lng: '70.1436000',
    location_age_s: '5',
    has_pending: false,
    ...over,
  };
}

describe('TripSafetyMonitor', () => {
  let rows: ActiveTripRow[];
  let dataSource: { query: jest.Mock };
  let redis: FakeRedis;
  let settings: TripSafetySettings;
  let tripSafety: {
    closeFinishedTrips: jest.Mock;
    escalateOverdue: jest.Mock;
    createCheck: jest.Mock;
  };
  let monitor: TripSafetyMonitor;

  beforeEach(() => {
    rows = [trip()];
    dataSource = { query: jest.fn(async () => rows) };
    redis = new FakeRedis();
    settings = { ...DEFAULT_TRIP_SAFETY_SETTINGS };
    tripSafety = {
      closeFinishedTrips: jest.fn(async () => 0),
      escalateOverdue: jest.fn(async () => 0),
      createCheck: jest.fn(async () => ({ id: 'check-1' })),
    };
    monitor = new TripSafetyMonitor(
      dataSource as never,
      redis as never,
      { getTripSafetySettings: jest.fn(async () => settings) } as unknown as SettingsService,
      tripSafety as unknown as TripSafetyService,
    );
  });

  it('is a no-op when trip_safety_monitor_enabled is off', async () => {
    settings.tripSafetyMonitorEnabled = false;

    await monitor.tick(new Date(0));
    await monitor.tick(new Date(20 * MIN));

    expect(dataSource.query).not.toHaveBeenCalled();
    expect(tripSafety.closeFinishedTrips).not.toHaveBeenCalled();
    expect(tripSafety.escalateOverdue).not.toHaveBeenCalled();
    expect(tripSafety.createCheck).not.toHaveBeenCalled();
  });

  it('only scans plain taxi rides with a destination', async () => {
    await monitor.tick(new Date(0));

    const sql: string = dataSource.query.mock.calls[0][0];
    expect(sql).toContain(`o."status" = 'in_progress'`);
    expect(sql).toContain(`o."service_type" = 'taxi'`);
    expect(sql).toContain(`o."intercity_trip_id" IS NULL`);
    expect(sql).toContain(`o."is_metered" = false`);
  });

  it('closes finished trips and escalates overdue checks every tick, before scanning', async () => {
    const order: string[] = [];
    tripSafety.closeFinishedTrips.mockImplementation(async () => order.push('close'));
    tripSafety.escalateOverdue.mockImplementation(async () => order.push('escalate'));
    dataSource.query.mockImplementation(async () => {
      order.push('scan');
      return rows;
    });

    await monitor.tick(new Date(0));

    expect(order).toEqual(['close', 'escalate', 'scan']);
  });

  it('raises a long_stop check after the driver stands still, once', async () => {
    await monitor.tick(new Date(0));
    await monitor.tick(new Date(3 * MIN));
    expect(tripSafety.createCheck).not.toHaveBeenCalled();

    await monitor.tick(new Date(6 * MIN));
    expect(tripSafety.createCheck).toHaveBeenCalledTimes(1);
    expect(tripSafety.createCheck).toHaveBeenCalledWith({
      orderId: 'order-1',
      passengerId: 'passenger-1',
      driverId: 'driver-1',
      kind: TripSafetyCheckKind.LONG_STOP,
      lat: 41,
      lng: 70.1436,
      detectedAt: new Date(6 * MIN),
      responseSeconds: 120,
    });

    await monitor.tick(new Date(12 * MIN));
    expect(tripSafety.createCheck).toHaveBeenCalledTimes(1);
  });

  it('raises signal_lost from drivers.location_updated_at age', async () => {
    rows = [trip({ location_age_s: '200' })];
    await monitor.tick(new Date(0));
    expect(tripSafety.createCheck).toHaveBeenCalledWith(
      expect.objectContaining({ kind: TripSafetyCheckKind.SIGNAL_LOST }),
    );
  });

  it('does not stack a second check while one is pending, and asks later', async () => {
    rows = [trip({ location_age_s: '200', has_pending: true })];
    await monitor.tick(new Date(0));
    expect(tripSafety.createCheck).not.toHaveBeenCalled();

    rows = [trip({ location_age_s: '230', has_pending: false })];
    await monitor.tick(new Date(30_000));
    expect(tripSafety.createCheck).toHaveBeenCalledTimes(1);
  });

  it('uses the configured thresholds', async () => {
    settings.tripSafetySignalMinutes = 10;
    rows = [trip({ location_age_s: '300' })];
    await monitor.tick(new Date(0));
    expect(tripSafety.createCheck).not.toHaveBeenCalled();
  });

  it('keeps per-order state in Redis and drops it once the order leaves in_progress', async () => {
    await monitor.tick(new Date(0));
    expect(redis.kv.has(tripSafetyStateKey('order-1'))).toBe(true);
    expect(await redis.smembers(TRIP_SAFETY_ORDERS_KEY)).toEqual(['order-1']);

    rows = [];
    await monitor.tick(new Date(30_000));
    expect(redis.kv.has(tripSafetyStateKey('order-1'))).toBe(false);
    expect(await redis.smembers(TRIP_SAFETY_ORDERS_KEY)).toEqual([]);
  });

  it('one failing trip does not stop the others', async () => {
    rows = [trip({ id: 'order-1', location_age_s: '200' }), trip({ id: 'order-2', location_age_s: '200' })];
    tripSafety.createCheck.mockRejectedValueOnce(new Error('boom'));

    await monitor.tick(new Date(0));

    expect(tripSafety.createCheck).toHaveBeenCalledTimes(2);
  });

  it('skips a tick while the previous one is still running', async () => {
    let release!: () => void;
    tripSafety.closeFinishedTrips.mockImplementation(
      () => new Promise<number>((resolve) => (release = () => resolve(0))),
    );

    const first = monitor.handleTick();
    await new Promise((r) => setImmediate(r));
    await monitor.handleTick();
    release();
    await first;

    expect(tripSafety.closeFinishedTrips).toHaveBeenCalledTimes(1);
  });
});
