import { describe, expect, it } from 'vitest';
import { COURIER_LIMITS, validateCourierSettings, type CourierSettings } from './courier';

const valid: CourierSettings = {
  courierFootMaxKm: 2,
  courierBicycleMaxKm: 5,
  courierMotoMaxKm: 12,
  courierMinAge: 18,
  courierFootSpeedKmh: 4.5,
  courierBicycleSpeedKmh: 14,
  courierMotoSpeedKmh: 28,
};

describe('validateCourierSettings', () => {
  it('standart qiymatlar — xatosiz', () => {
    expect(validateCourierSettings(valid)).toEqual({});
  });

  it('tezlik chegarasi backend DTO bilan bir xil', () => {
    expect(COURIER_LIMITS.courierFootSpeedKmh).toMatchObject({ min: 2, max: 8 });
    expect(COURIER_LIMITS.courierBicycleSpeedKmh).toMatchObject({ min: 5, max: 30 });
    expect(COURIER_LIMITS.courierMotoSpeedKmh).toMatchObject({ min: 10, max: 60 });
    expect(Object.keys(validateCourierSettings({ ...valid, courierFootSpeedKmh: 0 }))).toEqual(['courierFootSpeedKmh']);
  });

  it('tezlik tartibi buzilsa (piyoda ≥ velosiped) — xato velosiped maydonida', () => {
    const errors = validateCourierSettings({ ...valid, courierFootSpeedKmh: 8, courierBicycleSpeedKmh: 6 });
    expect(Object.keys(errors)).toEqual(['courierBicycleSpeedKmh']);
  });
});
