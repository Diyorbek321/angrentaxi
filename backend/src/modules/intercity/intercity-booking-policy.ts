import { ErrorReason } from '../../common/errors/coded-error';
import { IntercityBookingKind, PaymentMethod } from '../../database/entities/order.entity';
import { PointZone, ZonePoint, zoneOf } from './intercity-extension';
import { SeatCode, seatBookingPrice, seatChoiceProblem, sortSeats } from './intercity-seats';

/** `reasons[].code` qiymatlari — kontrakt: o'zgartirmang, faqat qo'shing. */
export const INTERCITY_BOOKING_REASONS = {
  seatsOutOfRange: 'SEATS_OUT_OF_RANGE',
  paymentUnsupported: 'PAYMENT_METHOD_UNSUPPORTED',
  pickupOutsideOrigin: 'PICKUP_OUTSIDE_ORIGIN',
  dropoffOutsideDestination: 'DROPOFF_OUTSIDE_DESTINATION',
  /** Tanlangan o'rindiq kodi noma'lum / takror / haydovchi taklif qilmagan (058). */
  seatCodesInvalid: 'SEAT_CODES_INVALID',
} as const;

/**
 * Hozircha faqat naqd (naqd pilot). Karta/hamyon keyin: hamyonda oldindan
 * yechish kelmay qolgan yo'lovchi muammosini ham hal qiladi
 * (docs/CONTINGENCY-PLAN.md — shaharlararo B rejasi).
 */
const SUPPORTED_PAYMENT_METHODS: readonly PaymentMethod[] = [PaymentMethod.CASH];

interface LatLng {
  lat: number;
  lng: number;
}

export interface IntercityBookingRequest {
  kind: IntercityBookingKind;
  seats?: number;
  /** Aniq tanlangan joylar (058). Berilsa `seats` = uzunligi. */
  seatCodes?: string[];
  paymentMethod: PaymentMethod;
  pickup: LatLng;
  dropoff: LatLng;
}

export interface IntercityBookingContext {
  trip: {
    seatPrice: number;
    wholeCarPrice: number;
    seatsTotal: number;
    /** Eski qatnov qatorlarida bo'lmasligi mumkin — unda hamma 4 joy. */
    offeredSeats?: string[] | null;
    frontSeatSurcharge?: number | null;
  };
  /** Davom maydonlari bo'lsa radiusdan tashqari manzil ham qabul qilinadi. */
  origin: ZonePoint;
  destination: ZonePoint;
  maxSeatsPerBooking: number;
}

export type IntercityBookingEvaluation =
  /**
   * `price` — qat'iy asosiy narx (nuqtadan nuqtagacha). `extension` zonali
   * tomon uchun km haqi servisda yo'l masofasidan qo'shiladi.
   */
  | {
      ok: true;
      seats: number;
      price: number;
      pickupZone: PointZone;
      dropoffZone: PointZone;
      /** Yo'lovchi tanlagan joylar (tartiblangan); tanlamagan bo'lsa `null` — server o'zi beradi. */
      seatCodes: SeatCode[] | null;
    }
  | { ok: false; reasons: ErrorReason[] };

const reason = (code: string, message: string): ErrorReason => ({ code, message });

function chosenCodes(request: IntercityBookingRequest): string[] | null {
  return request.kind === IntercityBookingKind.SEAT && request.seatCodes && request.seatCodes.length > 0
    ? request.seatCodes
    : null;
}

function seatsFor(request: IntercityBookingRequest, context: IntercityBookingContext): number {
  // Butun mashina — qatnovning BARCHA joylari; yo'lovchi yuborgan son
  // ahamiyatsiz (o'rindiq hisobi baribir to'liq band bo'ladi).
  if (request.kind === IntercityBookingKind.WHOLE_CAR) return context.trip.seatsTotal;
  return chosenCodes(request)?.length ?? request.seats ?? 1;
}

/**
 * Band qilish so'rovini tekshiradi va narxni hisoblaydi.
 *
 * ⚠️ Bu yerda BO'SH JOY tekshirilmaydi — u faqat bazadagi shartli UPDATE'da
 * (`IntercityBookingsService.book`). O'qib-tekshirish ikki parallel bandga
 * oxirgi joyni ikki marta berardi.
 *
 * Barcha buzilgan qoidalar BIRDANIGA qaytadi — ilova hammasini bir ekranda
 * ko'rsatadi, yo'lovchi xatoni bittalab topmaydi.
 */
export function evaluateBooking(
  request: IntercityBookingRequest,
  context: IntercityBookingContext,
): IntercityBookingEvaluation {
  const seats = seatsFor(request, context);
  const pickupZone = zoneOf(context.origin, request.pickup.lat, request.pickup.lng);
  const dropoffZone = zoneOf(context.destination, request.dropoff.lat, request.dropoff.lng);
  const maxSeats = Math.min(context.maxSeatsPerBooking, context.trip.seatsTotal);
  const isWholeCar = request.kind === IntercityBookingKind.WHOLE_CAR;
  const codes = chosenCodes(request);
  const offered = context.trip.offeredSeats ?? ['F', 'BL', 'BM', 'BR'];
  const seatProblem = codes ? seatChoiceProblem(codes, offered) : null;
  // Eski ilova `seats` ni ham yuborishi mumkin — ziddiyat bo'lsa rad etamiz.
  const countMismatch = codes !== null && request.seats !== undefined && request.seats !== codes.length;

  const reasons: ErrorReason[] = [
    ...(seatProblem || countMismatch
      ? [reason(INTERCITY_BOOKING_REASONS.seatCodesInvalid, "Tanlangan o'rindiqlar noto'g'ri — joylarni qaytadan tanlang")]
      : []),
    ...(!isWholeCar && (!Number.isInteger(seats) || seats < 1 || seats > maxSeats)
      ? [reason(INTERCITY_BOOKING_REASONS.seatsOutOfRange, `O'rindiqlar soni 1–${maxSeats} bo'lishi kerak`)]
      : []),
    ...(!SUPPORTED_PAYMENT_METHODS.includes(request.paymentMethod)
      ? [reason(INTERCITY_BOOKING_REASONS.paymentUnsupported, "Shaharlararo qatnov hozircha faqat naqd to'lanadi")]
      : []),
    ...(pickupZone === 'outside'
      ? [reason(INTERCITY_BOOKING_REASONS.pickupOutsideOrigin, "Olib ketish joyi qatnov boshlanadigan shahar ichida bo'lishi kerak")]
      : []),
    ...(dropoffZone === 'outside'
      ? [reason(INTERCITY_BOOKING_REASONS.dropoffOutsideDestination, "Tushish joyi qatnov manzili hududida bo'lishi kerak")]
      : []),
  ];
  if (reasons.length > 0) return { ok: false, reasons };

  const seatCodes = codes ? sortSeats(codes) : null;
  const price = isWholeCar
    ? context.trip.wholeCarPrice
    : seatCodes
      ? seatBookingPrice(context.trip, seatCodes, true)
      : seats * context.trip.seatPrice;
  return { ok: true, seats, price, pickupZone, dropoffZone, seatCodes };
}

export interface SeatRelease {
  seats: number;
  clearsWholeCar: boolean;
}

/** Bekor qilingan band qatnovga qaytaradigan joylar. */
export function seatReleaseOf(booking: {
  bookingKind: IntercityBookingKind | null;
  seats: number | null;
}): SeatRelease {
  return {
    seats: Math.max(0, booking.seats ?? 0),
    clearsWholeCar: booking.bookingKind === IntercityBookingKind.WHOLE_CAR,
  };
}

/**
 * Bekor qilish bepul oynadan keyinmi (jo'nashga `freeCancelMinutes` dan kam
 * qolganmi). Naqd pilotda jarima yo'q — faqat belgi yoziladi.
 */
export function isLateCancel(departureAt: Date, now: Date, freeCancelMinutes: number): boolean {
  return departureAt.getTime() - now.getTime() < freeCancelMinutes * 60 * 1000;
}
