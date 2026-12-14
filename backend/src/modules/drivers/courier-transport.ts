import { ServiceType } from '../../database/entities/order.entity';

/**
 * KURYER TRANSPORTI (migratsiya 059) — sof qoidalar, bazasiz.
 *
 * Biznes qarori (2026-12-14): yetkazib berishda mashinasiz kuryerlar ham
 * ishlaydi — piyoda, velosiped (elektrovelosiped ham), moped/mototsikl.
 *
 * NEGA `VehicleType` EMAS: u yuk tariflari bilan TENGLIK bo'yicha
 * solishtiriladi (`driver-capabilities.ts`), `null` esa "yengil avtomobil"
 * degani. Velosipedni o'sha enumga qo'shish yuk matching'ini ham, "null =
 * mashina" kelishuvini ham buzardi. Transport — alohida o'q.
 *
 * `drivers.courier_transport = NULL` — mashina (barcha mavjud haydovchilar).
 */
export enum CourierTransport {
  FOOT = 'foot',
  BICYCLE = 'bicycle',
  MOTO = 'moto',
  CAR = 'car',
}

export const COURIER_TRANSPORTS: readonly CourierTransport[] = Object.values(CourierTransport);

/** NULL ustun — mashina: migratsiyadan oldingi butun park mashinada. */
export function effectiveTransport(value: string | null | undefined): CourierTransport {
  return COURIER_TRANSPORTS.includes(value as CourierTransport) ? (value as CourierTransport) : CourierTransport.CAR;
}

/**
 * Faqat mashina bajaradigan xizmatlar: odam tashish (taksi, shaharlararo) va
 * yuk. Piyoda/velosiped/moto kuryer ularni YOQA OLMAYDI va matching ularni
 * unga hech qachon taklif qilmaydi.
 */
export const CAR_ONLY_SERVICES: readonly ServiceType[] = [ServiceType.TAXI, ServiceType.INTERCITY, ServiceType.CARGO];

/** Yetkazib berish xizmatlari — transport cheklovlari faqat shularga. */
export const DELIVERY_SERVICES: readonly ServiceType[] = [ServiceType.FOOD, ServiceType.MARKET, ServiceType.PARCEL];

export function transportCanServe(transport: CourierTransport, serviceType: ServiceType): boolean {
  return transport === CourierTransport.CAR || !CAR_ONLY_SERVICES.includes(serviceType);
}

/**
 * Yangi kuryer profili qaysi xizmatlardan boshlanadi. Faqat HECH QANDAY
 * tekshiruv talabi yo'q xizmatlar: posilka va market. Ovqat termosumka
 * rasmi talab qiladi (040) — kuryer uni yuklab, keyin
 * `PATCH /drivers/me/services` bilan yoqadi (darvozadan o'tib).
 */
export const COURIER_START_SERVICES: readonly ServiceType[] = [ServiceType.PARCEL, ServiceType.MARKET];

/**
 * Hujjat/rasm talabi shu transportga tegishlimi.
 * `transports = NULL` yoki bo'sh — hammaga (eski qatorlar ham shunday).
 */
export function requirementAppliesToTransport(
  transports: readonly string[] | null | undefined,
  driverTransport: string | null | undefined,
): boolean {
  if (!transports || transports.length === 0) return true;
  return transports.includes(effectiveTransport(driverTransport));
}

/** Admin sozlaydigan masofa chegaralari, km. Mashina — cheklovsiz. */
export interface CourierTransportLimits {
  footMaxKm: number;
  bicycleMaxKm: number;
  motoMaxKm: number;
}

export const DEFAULT_COURIER_LIMITS: CourierTransportLimits = {
  footMaxKm: 2,
  bicycleMaxKm: 5,
  motoMaxKm: 12,
};

export function maxKmFor(transport: CourierTransport, limits: CourierTransportLimits): number {
  switch (transport) {
    case CourierTransport.FOOT:
      return limits.footMaxKm;
    case CourierTransport.BICYCLE:
      return limits.bicycleMaxKm;
    case CourierTransport.MOTO:
      return limits.motoMaxKm;
    default:
      return Number.POSITIVE_INFINITY;
  }
}

/** Posilka o'lchami (`orders/parcel.ts`): katta — bagajga sig'adigan, faqat mashina. */
function parcelFits(transport: CourierTransport, parcelSize: string | null | undefined): boolean {
  if (parcelSize === 'large') return transport === CourierTransport.CAR;
  if (parcelSize === 'medium') return transport !== CourierTransport.FOOT;
  return true;
}

/** Buyurtma tomonidan transport filtri uchun ma'lumot (navbatda saqlanadi). */
export interface DeliveryTransportFilter {
  /** Olish → topshirish to'g'ri chiziq masofasi, km. `null` — noma'lum (cheklanmaydi). */
  deliveryKm: number | null;
  /** Faqat posilkada: small | medium | large. */
  parcelSize?: string | null;
  limits: CourierTransportLimits;
}

/**
 * Shu kuryer shu buyurtmani olib bora oladimi.
 *
 * Masofa ikki qismdan: kuryerdan olish nuqtasigacha ([pickupKm]) va
 * yetkazish ([filter.deliveryKm]). Ikkalasi ham transport chegarasidan
 * oshmasligi kerak — piyoda kuryerga 5 km narida turgan restoran ham,
 * 9 km'lik yetkazish ham taklif qilinmaydi.
 */
export function courierCanCarry(
  transport: CourierTransport,
  serviceType: ServiceType,
  pickupKm: number,
  filter: DeliveryTransportFilter | null | undefined,
): boolean {
  if (!transportCanServe(transport, serviceType)) return false;
  if (transport === CourierTransport.CAR || !filter || !DELIVERY_SERVICES.includes(serviceType)) return true;
  const max = maxKmFor(transport, filter.limits);
  if (pickupKm > max) return false;
  if (filter.deliveryKm != null && filter.deliveryKm > max) return false;
  return serviceType !== ServiceType.PARCEL || parcelFits(transport, filter.parcelSize);
}
