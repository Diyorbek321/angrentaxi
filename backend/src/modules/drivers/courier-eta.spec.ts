import {
  CAR_FALLBACK_SPEED_KMH,
  COURIER_DETOUR_FACTOR,
  DEFAULT_COURIER_SPEEDS,
  courierEtaSeconds,
  courierSpeedKmh,
  courierTravelKm,
} from './courier-eta';

/** Transport bo'yicha ETA (migr 061) — prod OSRM'da faqat mashina profili. */
describe('courier-eta', () => {
  it('standart tezliklar: piyoda 4.5, velosiped 14, moto 28 km/soat', () => {
    expect(DEFAULT_COURIER_SPEEDS).toEqual({ footSpeedKmh: 4.5, bicycleSpeedKmh: 14, motoSpeedKmh: 28 });
    expect(COURIER_DETOUR_FACTOR).toBe(1.3);
  });

  describe('courierSpeedKmh', () => {
    it('mashinasiz transportga tezlik, mashina/NULL/noma\'lumga null', () => {
      expect(courierSpeedKmh('foot')).toBe(4.5);
      expect(courierSpeedKmh('bicycle')).toBe(14);
      expect(courierSpeedKmh('moto')).toBe(28);
      expect(courierSpeedKmh('car')).toBeNull();
      expect(courierSpeedKmh(null)).toBeNull();
      expect(courierSpeedKmh(undefined)).toBeNull();
      expect(courierSpeedKmh('rocket')).toBeNull();
    });

    it('admin sozlamasini ishlatadi; 0/NaN — standartga qaytadi (nolga bo\'linmaydi)', () => {
      const speeds = { footSpeedKmh: 6, bicycleSpeedKmh: 0, motoSpeedKmh: Number.NaN };
      expect(courierSpeedKmh('foot', speeds)).toBe(6);
      expect(courierSpeedKmh('bicycle', speeds)).toBe(14);
      expect(courierSpeedKmh('moto', speeds)).toBe(28);
    });
  });

  describe('courierTravelKm', () => {
    it('OSRM yo\'l masofasi bo\'lsa — u, bo\'lmasa to\'g\'ri chiziq × 1.3', () => {
      expect(courierTravelKm(1, 1800)).toBeCloseTo(1.8);
      expect(courierTravelKm(1, null)).toBeCloseTo(1.3);
      expect(courierTravelKm(1)).toBeCloseTo(1.3);
      expect(courierTravelKm(-2)).toBe(0);
    });
  });

  describe('courierEtaSeconds', () => {
    it('mashina — OSRM vaqti o\'zgarishsiz', () => {
      expect(courierEtaSeconds({ transport: null, straightKm: 3, carSeconds: 240 })).toBe(240);
      expect(courierEtaSeconds({ transport: 'car', straightKm: 3, carSeconds: 0 })).toBe(0);
    });

    it('mashina, OSRM yo\'q — eski 25 km/soat zaxira bahosi (aylanmasiz)', () => {
      expect(CAR_FALLBACK_SPEED_KMH).toBe(25);
      expect(courierEtaSeconds({ transport: null, straightKm: 5, carSeconds: null })).toBeCloseTo(720);
    });

    it('piyoda: OSRM yo\'l masofasi ÷ 4.5 km/soat, mashina vaqti e\'tiborsiz', () => {
      // 1.5 km ÷ 4.5 km/soat = 20 daqiqa
      expect(courierEtaSeconds({ transport: 'foot', straightKm: 1, roadMeters: 1500, carSeconds: 180 })).toBeCloseTo(
        1200,
      );
    });

    it('velosiped, yo\'l masofasi yo\'q: to\'g\'ri chiziq × 1.3 ÷ 14', () => {
      // 2 × 1.3 = 2.6 km ÷ 14 = 0.1857 soat ≈ 668.6 s
      expect(courierEtaSeconds({ transport: 'bicycle', straightKm: 2 })).toBeCloseTo((2.6 / 14) * 3600);
    });

    it('moto — admin tezligi bilan', () => {
      const speeds = { ...DEFAULT_COURIER_SPEEDS, motoSpeedKmh: 30 };
      expect(courierEtaSeconds({ transport: 'moto', straightKm: 0, roadMeters: 5000 }, speeds)).toBeCloseTo(600);
    });

    it('bir xil masofada: piyoda > velosiped > moto', () => {
      const at = (transport: string) => courierEtaSeconds({ transport, straightKm: 1 });
      expect(at('foot')).toBeGreaterThan(at('bicycle'));
      expect(at('bicycle')).toBeGreaterThan(at('moto'));
    });
  });
});
