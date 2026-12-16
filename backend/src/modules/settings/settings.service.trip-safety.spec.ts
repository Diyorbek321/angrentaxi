import { SettingsService } from './settings.service';
import { DEFAULT_TRIP_SAFETY_SETTINGS, toTripSafetySettings } from './trip-safety-settings';

/** Safar xavfsizligi monitori sozlamalari (migratsiya 063). */
describe('SettingsService — safar xavfsizligi monitori', () => {
  function build(overrides: Record<string, unknown> = {}) {
    const row: Record<string, unknown> = { id: 's1', platformName: 'Angren Taxi', ...overrides };
    const repo = {
      find: jest.fn(async () => [row]),
      update: jest.fn(async (_id: string, changes: Record<string, unknown>) => {
        Object.assign(row, changes);
        return { affected: 1 };
      }),
    };
    return { service: new SettingsService(repo as never), repo };
  }

  it('standart qiymatlar — yoqiq, 6 daq / 1500 m / 3 daq / 120 s', async () => {
    await expect(build().service.getTripSafetySettings()).resolves.toEqual({
      tripSafetyMonitorEnabled: true,
      tripSafetyStopMinutes: 6,
      tripSafetyDeviationM: 1500,
      tripSafetySignalMinutes: 3,
      tripSafetyResponseSeconds: 120,
    });
    expect(DEFAULT_TRIP_SAFETY_SETTINGS.tripSafetyMonitorEnabled).toBe(true);
  });

  it("o'chirilgan bayroq va noto'g'ri raqam", () => {
    const s = toTripSafetySettings({ tripSafetyMonitorEnabled: false, tripSafetyStopMinutes: 'abc' });
    expect(s.tripSafetyMonitorEnabled).toBe(false);
    expect(s.tripSafetyStopMinutes).toBe(6);
  });

  it('GET/PATCH global orqali sozlanadi va o\'chiriladi', async () => {
    const { service, repo } = build({ tripSafetyStopMinutes: 8 });
    await expect(service.getGlobalSettings()).resolves.toMatchObject({
      tripSafetyStopMinutes: 8,
      tripSafetyMonitorEnabled: true,
    });
    await service.updateGlobalSettings({ tripSafetyMonitorEnabled: false, tripSafetyDeviationM: 2000 });
    expect(repo.update).toHaveBeenCalledWith('s1', { tripSafetyMonitorEnabled: false, tripSafetyDeviationM: 2000 });
    await expect(service.getTripSafetySettings()).resolves.toMatchObject({ tripSafetyMonitorEnabled: false });
  });
});
