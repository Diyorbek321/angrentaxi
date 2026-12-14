import { ServiceType } from '../../database/entities/order.entity';
import {
  CourierTransport,
  DEFAULT_COURIER_LIMITS,
  courierCanCarry,
  effectiveTransport,
  requirementAppliesToTransport,
  transportCanServe,
} from './courier-transport';
import { driverMatchesCapabilities } from './driver-capabilities';

const limits = DEFAULT_COURIER_LIMITS;

describe('courier transport', () => {
  it('null / unknown transport is a car (existing fleet unchanged)', () => {
    expect(effectiveTransport(null)).toBe(CourierTransport.CAR);
    expect(effectiveTransport(undefined)).toBe(CourierTransport.CAR);
    expect(effectiveTransport('rocket')).toBe(CourierTransport.CAR);
    expect(effectiveTransport('bicycle')).toBe(CourierTransport.BICYCLE);
  });

  it('non-car couriers never carry people or cargo', () => {
    for (const t of [CourierTransport.FOOT, CourierTransport.BICYCLE, CourierTransport.MOTO]) {
      expect(transportCanServe(t, ServiceType.TAXI)).toBe(false);
      expect(transportCanServe(t, ServiceType.INTERCITY)).toBe(false);
      expect(transportCanServe(t, ServiceType.CARGO)).toBe(false);
      expect(transportCanServe(t, ServiceType.FOOD)).toBe(true);
      expect(transportCanServe(t, ServiceType.PARCEL)).toBe(true);
    }
    expect(transportCanServe(CourierTransport.CAR, ServiceType.TAXI)).toBe(true);
  });

  it('requirement scoping: NULL means everyone, otherwise listed transports only', () => {
    expect(requirementAppliesToTransport(null, 'foot')).toBe(true);
    expect(requirementAppliesToTransport([], 'foot')).toBe(true);
    expect(requirementAppliesToTransport(['car'], 'bicycle')).toBe(false);
    expect(requirementAppliesToTransport(['car'], null)).toBe(true);
    expect(requirementAppliesToTransport(['car', 'moto'], 'moto')).toBe(true);
    expect(requirementAppliesToTransport(['bicycle'], 'bicycle')).toBe(true);
  });

  describe('courierCanCarry', () => {
    const filter = (deliveryKm: number | null, parcelSize?: string) => ({ deliveryKm, parcelSize, limits });

    it('foot courier: 2 km from pickup and 2 km delivery at most', () => {
      expect(courierCanCarry(CourierTransport.FOOT, ServiceType.FOOD, 1.5, filter(1.8))).toBe(true);
      expect(courierCanCarry(CourierTransport.FOOT, ServiceType.FOOD, 2.5, filter(1))).toBe(false);
      expect(courierCanCarry(CourierTransport.FOOT, ServiceType.FOOD, 1, filter(3))).toBe(false);
    });

    it('bicycle 5 km, moto 12 km, car unlimited', () => {
      expect(courierCanCarry(CourierTransport.BICYCLE, ServiceType.MARKET, 3, filter(4.9))).toBe(true);
      expect(courierCanCarry(CourierTransport.BICYCLE, ServiceType.MARKET, 3, filter(6))).toBe(false);
      expect(courierCanCarry(CourierTransport.MOTO, ServiceType.MARKET, 3, filter(11))).toBe(true);
      expect(courierCanCarry(CourierTransport.CAR, ServiceType.MARKET, 5, filter(40))).toBe(true);
    });

    it('parcel size: large only by car, medium not on foot', () => {
      expect(courierCanCarry(CourierTransport.FOOT, ServiceType.PARCEL, 1, filter(1, 'small'))).toBe(true);
      expect(courierCanCarry(CourierTransport.FOOT, ServiceType.PARCEL, 1, filter(1, 'medium'))).toBe(false);
      expect(courierCanCarry(CourierTransport.BICYCLE, ServiceType.PARCEL, 1, filter(1, 'medium'))).toBe(true);
      expect(courierCanCarry(CourierTransport.MOTO, ServiceType.PARCEL, 1, filter(1, 'large'))).toBe(false);
      expect(courierCanCarry(CourierTransport.CAR, ServiceType.PARCEL, 1, filter(1, 'large'))).toBe(true);
    });

    it('unknown delivery distance only limits the pickup leg', () => {
      expect(courierCanCarry(CourierTransport.FOOT, ServiceType.FOOD, 1, filter(null))).toBe(true);
      expect(courierCanCarry(CourierTransport.FOOT, ServiceType.FOOD, 1, null)).toBe(true);
    });

    it('rejects taxi for a bicycle regardless of distance', () => {
      expect(courierCanCarry(CourierTransport.BICYCLE, ServiceType.TAXI, 0.1, filter(1))).toBe(false);
    });
  });

  it('capability match rejects taxi for a bicycle courier even with a corrupted service list', () => {
    const driver = { serviceTypes: [ServiceType.TAXI], vehicleType: null, courierTransport: 'bicycle' };
    expect(driverMatchesCapabilities(driver, { serviceType: ServiceType.TAXI })).toBe(false);
    expect(driverMatchesCapabilities({ ...driver, courierTransport: null }, { serviceType: ServiceType.TAXI })).toBe(true);
  });
});
