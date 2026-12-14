import { BadRequestException } from '@nestjs/common';
import { DriversService } from './drivers.service';
import { ServiceType } from '../../database/entities/order.entity';
import { UserRole } from '../../database/entities/user.entity';
import { CourierTransport } from './courier-transport';

/** Mashinasiz kuryer arizasi (migr 059): yosh darvozasi va boshlang'ich xizmatlar. */
describe('DriversService.createProfile — kuryer', () => {
  function buildService(minAge = 18) {
    const driverRepository = {
      findOne: jest.fn(async () => null),
      save: jest.fn(async (entity: Record<string, unknown>) => entity),
    };
    const usersService = {
      findByIdOrThrow: jest.fn(async () => ({ id: 'user-2', role: UserRole.PASSENGER })),
      updateRole: jest.fn(async () => undefined),
      updateStatus: jest.fn(async () => undefined),
    };
    const settings = { getCourierSettings: jest.fn(async () => ({ courierMinAge: minAge })) };
    const service = new DriversService(
      driverRepository as never,
      {} as never,
      {} as never,
      usersService as never,
      {} as never,
      {} as never,
      undefined,
      undefined,
      undefined,
      undefined,
      settings as never,
    );
    return { service, driverRepository };
  }

  const yearsAgo = (years: number, extraDays = 0) => {
    const d = new Date();
    d.setUTCFullYear(d.getUTCFullYear() - years);
    d.setUTCDate(d.getUTCDate() + extraDays);
    return d.toISOString().slice(0, 10);
  };

  it('velosipedchi posilka + market bilan boshlanadi, transport va sana saqlanadi', async () => {
    const { service, driverRepository } = buildService();
    await service.createProfile('user-2', {
      courierTransport: CourierTransport.BICYCLE,
      birthDate: yearsAgo(20),
    });
    const saved = driverRepository.save.mock.calls[0][0] as Record<string, unknown>;
    expect(saved.courierTransport).toBe('bicycle');
    expect(saved.birthDate).toBe(yearsAgo(20));
    expect(saved.serviceTypes).toEqual([ServiceType.PARCEL, ServiceType.MARKET]);
  });

  it("tug'ilgan sanasiz kuryer arizasi rad etiladi", async () => {
    const { service, driverRepository } = buildService();
    await expect(service.createProfile('user-2', { courierTransport: CourierTransport.FOOT })).rejects.toBeInstanceOf(
      BadRequestException,
    );
    expect(driverRepository.save).not.toHaveBeenCalled();
  });

  it('18 yoshga bir kun yetmagan kuryer rad etiladi, aynan 18 — qabul', async () => {
    const { service, driverRepository } = buildService();
    await expect(
      service.createProfile('user-2', { courierTransport: CourierTransport.FOOT, birthDate: yearsAgo(18, 1) }),
    ).rejects.toMatchObject({ response: expect.objectContaining({ code: 'COURIER_TOO_YOUNG' }) });
    expect(driverRepository.save).not.toHaveBeenCalled();

    await service.createProfile('user-2', { courierTransport: CourierTransport.FOOT, birthDate: yearsAgo(18) });
    expect(driverRepository.save).toHaveBeenCalledTimes(1);
  });

  it('transportsiz ariza — eski taksi oqimi, yosh tekshirilmaydi', async () => {
    const { service, driverRepository } = buildService();
    await service.createProfile('user-2', { carModel: 'Cobalt' });
    const saved = driverRepository.save.mock.calls[0][0] as Record<string, unknown>;
    expect(saved.courierTransport).toBeNull();
    expect(saved.serviceTypes).toEqual([ServiceType.TAXI]);
  });
});
