import { SettingsService, courierSpeedsOf } from './settings.service';

/** Mashinasiz kuryer sozlamalari (migr 059, 061): masofa, yosh va tezlik. */
describe('SettingsService — kuryer sozlamalari', () => {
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

  it('ustunlar yo\'q eski qator — standart qiymatlar (tezliklar 4.5 / 14 / 28)', async () => {
    await expect(build().service.getCourierSettings()).resolves.toEqual({
      courierFootMaxKm: 2,
      courierBicycleMaxKm: 5,
      courierMotoMaxKm: 12,
      courierMinAge: 18,
      courierFootSpeedKmh: 4.5,
      courierBicycleSpeedKmh: 14,
      courierMotoSpeedKmh: 28,
    });
  });

  it('decimal ustun (satr) o\'qiladi; 0 — standart', async () => {
    const { service } = build({ courierFootSpeedKmh: '5.5', courierBicycleSpeedKmh: 0 });
    await expect(service.getCourierSettings()).resolves.toMatchObject({
      courierFootSpeedKmh: 5.5,
      courierBicycleSpeedKmh: 14,
    });
  });

  it('PATCH — faqat ma\'lum kalitlar yoziladi', async () => {
    const { service, repo } = build();
    const result = await service.updateCourierSettings({
      courierMotoSpeedKmh: 32,
      courierFootMaxKm: 1.5,
      unknownKey: 99,
    } as never);
    expect(repo.update).toHaveBeenCalledWith('s1', { courierMotoSpeedKmh: 32, courierFootMaxKm: 1.5 });
    expect(result).toMatchObject({ courierMotoSpeedKmh: 32, courierFootMaxKm: 1.5, courierFootSpeedKmh: 4.5 });
  });

  it('courierSpeedsOf — ETA helper shakli', async () => {
    const settings = await build({ courierBicycleSpeedKmh: 16 }).service.getCourierSettings();
    expect(courierSpeedsOf(settings)).toEqual({ footSpeedKmh: 4.5, bicycleSpeedKmh: 16, motoSpeedKmh: 28 });
  });
});
