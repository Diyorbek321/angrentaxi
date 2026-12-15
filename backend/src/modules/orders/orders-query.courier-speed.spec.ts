// Migr 061: mijoz ilovasi kuryer ETA'sini `driver.courierSpeedKmh` bilan
// hisoblaydi (masofa ÷ tezlik) — mashinada `null`, ya'ni OSRM vaqti.
import { Test } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { Order, OrderStatus, ServiceType } from '../../database/entities/order.entity';
import { DispatchOverride } from '../../database/entities/dispatch-override.entity';
import { Trip } from '../../database/entities/trip.entity';
import { DriversService } from '../drivers/drivers.service';
import { SettingsService } from '../settings/settings.service';
import { OrdersQueryService } from './orders-query.service';

describe('OrdersQueryService — kuryer transporti va tezligi', () => {
  const order = {
    id: 'order-1',
    passengerId: 'pax-1',
    driverId: 'courier-user',
    status: OrderStatus.ACCEPTED,
    serviceType: ServiceType.PARCEL,
    pickupAddress: 'A',
    dropoffAddress: 'B',
    waypoints: null,
    completedAt: null,
    driver: { id: 'courier-user', firstName: 'Ali', lastName: null, phone: '+998900000000' },
  } as unknown as Order;

  async function build(courierTransport: string | null, settings?: Partial<SettingsService>) {
    const module = await Test.createTestingModule({
      providers: [
        OrdersQueryService,
        {
          provide: getRepositoryToken(Order),
          useValue: { findOne: jest.fn(async () => ({ ...order, driver: { ...order.driver } })), query: jest.fn(async () => []) },
        },
        { provide: getRepositoryToken(DispatchOverride), useValue: {} },
        { provide: getRepositoryToken(Trip), useValue: { find: jest.fn().mockResolvedValue([]) } },
        {
          provide: DriversService,
          useValue: {
            findByUserId: jest.fn().mockResolvedValue({ userId: 'courier-user', courierTransport, rating: 5 }),
          },
        },
        ...(settings ? [{ provide: SettingsService, useValue: settings }] : []),
      ],
    }).compile();
    return module.get(OrdersQueryService);
  }

  const driverOf = async (service: OrdersQueryService) =>
    (await service.findByIdOrThrow('order-1')).driver as unknown as Record<string, unknown>;

  it('mashina (NULL): courierSpeedKmh = null, sozlama o\'qilmaydi', async () => {
    const getCourierSettings = jest.fn();
    const driver = await driverOf(await build(null, { getCourierSettings } as never));
    expect(driver).toMatchObject({ courierTransport: null, courierSpeedKmh: null });
    expect(getCourierSettings).not.toHaveBeenCalled();
  });

  it('piyoda — admin tezligi', async () => {
    const getCourierSettings = jest.fn().mockResolvedValue({
      courierFootSpeedKmh: 5,
      courierBicycleSpeedKmh: 14,
      courierMotoSpeedKmh: 28,
    });
    const driver = await driverOf(await build('foot', { getCourierSettings } as never));
    expect(driver).toMatchObject({ courierTransport: 'foot', courierSpeedKmh: 5 });
  });

  it('sozlama xizmati yo\'q yoki xato — standart tezlik (velosiped 14)', async () => {
    expect(await driverOf(await build('bicycle'))).toMatchObject({ courierSpeedKmh: 14 });
    const failing = { getCourierSettings: jest.fn().mockRejectedValue(new Error('db down')) };
    expect(await driverOf(await build('moto', failing as never))).toMatchObject({ courierSpeedKmh: 28 });
  });
});
