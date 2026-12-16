import { TripSafetyCheckKind } from '../../database/entities/trip-safety-check.entity';
import {
  TripSafetyObservation,
  TripSafetyState,
  TripSafetyThresholds,
  distanceM,
  evaluateTripSafety,
} from './trip-safety-detector';

const T: TripSafetyThresholds = {
  tripSafetyStopMinutes: 6,
  tripSafetyDeviationM: 1500,
  tripSafetySignalMinutes: 3,
};

// Angren markazi; 0.001° kenglik ≈ 111 m.
const DROPOFF = { lat: 41.0167, lng: 70.1436 };
const FAR = { lat: 41.0, lng: 70.1436 }; // manzildan ~1.86 km janubda
const MIN = 60_000;

function obs(over: Partial<TripSafetyObservation> & { now: number }): TripSafetyObservation {
  return { driver: FAR, locationAgeSeconds: 5, dropoff: DROPOFF, ...over };
}

/** Kuzatuvlar ketma-ketligi; har qadamdagi sezilganlar va oxirgi holat. */
function run(steps: TripSafetyObservation[], thresholds = T, start: TripSafetyState | null = null) {
  let state = start;
  const seen: TripSafetyCheckKind[][] = [];
  for (const step of steps) {
    const result = evaluateTripSafety(state, step, thresholds);
    // Monitor kabi: sezilgan tur bazaga yozilgach `fired` ga qo'shiladi.
    result.state.fired.push(...result.detections);
    state = result.state;
    seen.push(result.detections);
  }
  return { seen, state: state as TripSafetyState };
}

describe('evaluateTripSafety', () => {
  it('sanity: test points are where the comments say', () => {
    expect(distanceM(FAR, DROPOFF)).toBeGreaterThan(1800);
    expect(distanceM(FAR, DROPOFF)).toBeLessThan(1900);
  });

  describe('long_stop', () => {
    it('fires once the driver stays within 60 m for the configured minutes', () => {
      const jitter = { lat: FAR.lat + 0.0003, lng: FAR.lng }; // ~33 m — GPS tebranishi
      const { seen } = run([
        obs({ now: 0 }),
        obs({ now: 3 * MIN, driver: jitter }),
        obs({ now: 6 * MIN - 1000 }),
        obs({ now: 6 * MIN }),
      ]);
      expect(seen).toEqual([[], [], [], [TripSafetyCheckKind.LONG_STOP]]);
    });

    it('resets the anchor when the driver moves more than 60 m', () => {
      const moved = { lat: FAR.lat + 0.001, lng: FAR.lng }; // ~111 m
      const { seen } = run([
        obs({ now: 0 }),
        obs({ now: 5 * MIN, driver: moved }),
        obs({ now: 10 * MIN, driver: moved }),
        obs({ now: 11 * MIN, driver: moved }),
      ]);
      expect(seen).toEqual([[], [], [], [TripSafetyCheckKind.LONG_STOP]]);
    });

    it('does not fire within 300 m of the dropoff (passenger getting out)', () => {
      const near = { lat: DROPOFF.lat - 0.002, lng: DROPOFF.lng }; // ~222 m
      const { seen } = run([obs({ now: 0, driver: near }), obs({ now: 20 * MIN, driver: near })]);
      expect(seen.flat()).toEqual([]);
    });

    it('respects a custom stop threshold', () => {
      const { seen } = run([obs({ now: 0 }), obs({ now: 2 * MIN })], { ...T, tripSafetyStopMinutes: 2 });
      expect(seen[1]).toEqual([TripSafetyCheckKind.LONG_STOP]);
    });

    it('fires only once per trip', () => {
      const { seen } = run([obs({ now: 0 }), obs({ now: 6 * MIN }), obs({ now: 12 * MIN }), obs({ now: 30 * MIN })]);
      expect(seen.flat()).toEqual([TripSafetyCheckKind.LONG_STOP]);
    });
  });

  describe('route_deviation', () => {
    const closest = { lat: DROPOFF.lat - 0.005, lng: DROPOFF.lng }; // ~556 m

    it('fires when distance to dropoff grows by the threshold over the trip minimum', () => {
      const away1 = { lat: DROPOFF.lat - 0.018, lng: DROPOFF.lng }; // ~2.0 km: +1.44 km
      const away2 = { lat: DROPOFF.lat - 0.0185, lng: DROPOFF.lng }; // ~2.06 km: +1.5 km
      const { seen, state } = run([
        obs({ now: 0, driver: closest }),
        obs({ now: 30_000, driver: away1 }),
        obs({ now: 60_000, driver: away2 }),
      ]);
      expect(seen).toEqual([[], [], [TripSafetyCheckKind.ROUTE_DEVIATION]]);
      expect(state.minDropoffM).toBeCloseTo(distanceM(closest, DROPOFF), 0);
    });

    it('does not fire while the driver keeps approaching the dropoff', () => {
      const steps = [0.03, 0.02, 0.01, 0.005].map((d, i) =>
        obs({ now: i * 30_000, driver: { lat: DROPOFF.lat - d, lng: DROPOFF.lng } }),
      );
      expect(run(steps).seen.flat()).toEqual([]);
    });

    it('fires only once per trip', () => {
      const away = { lat: DROPOFF.lat - 0.03, lng: DROPOFF.lng };
      const further = { lat: DROPOFF.lat - 0.05, lng: DROPOFF.lng };
      const { seen } = run([
        obs({ now: 0, driver: closest }),
        obs({ now: 30_000, driver: away }),
        obs({ now: 60_000, driver: further }),
      ]);
      expect(seen.flat()).toEqual([TripSafetyCheckKind.ROUTE_DEVIATION]);
    });
  });

  describe('signal_lost', () => {
    it('fires when the driver location is older than the threshold', () => {
      const { seen } = run([
        obs({ now: 0, locationAgeSeconds: 10 }),
        obs({ now: 30_000, locationAgeSeconds: 179 }),
        obs({ now: 60_000, locationAgeSeconds: 180 }),
      ]);
      expect(seen).toEqual([[], [], [TripSafetyCheckKind.SIGNAL_LOST]]);
    });

    it('suppresses long_stop on a stale position (no second, false check)', () => {
      const { seen } = run([
        obs({ now: 0, locationAgeSeconds: 5 }),
        obs({ now: 4 * MIN, locationAgeSeconds: 240 }),
        obs({ now: 10 * MIN, locationAgeSeconds: 600 }),
      ]);
      expect(seen.flat()).toEqual([TripSafetyCheckKind.SIGNAL_LOST]);
    });

    it('counts from first sight when the driver never sent a location', () => {
      const { seen } = run([
        obs({ now: 0, driver: null, locationAgeSeconds: null }),
        obs({ now: 2 * MIN, driver: null, locationAgeSeconds: null }),
        obs({ now: 3 * MIN, driver: null, locationAgeSeconds: null }),
      ]);
      expect(seen).toEqual([[], [], [TripSafetyCheckKind.SIGNAL_LOST]]);
    });

    it('fires only once per trip', () => {
      const { seen } = run([
        obs({ now: 0, locationAgeSeconds: 200 }),
        obs({ now: 30_000, locationAgeSeconds: 230 }),
      ]);
      expect(seen.flat()).toEqual([TripSafetyCheckKind.SIGNAL_LOST]);
    });
  });

  it('does not mutate the previous state object', () => {
    const first = evaluateTripSafety(null, obs({ now: 0 }), T).state;
    const snapshot = JSON.stringify(first);
    evaluateTripSafety(first, obs({ now: 7 * MIN }), T);
    expect(JSON.stringify(first)).toBe(snapshot);
  });
});
