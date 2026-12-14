/**
 * Shaharlararo o'rindiq xaritasi (migr 058) — SOF mantiq, bazasiz.
 *
 * Hozircha faqat sedan, 4 o'rin (biznes qarori 2026-12-14). Haydovchi
 * old-chapda o'tiradi (O'zbekistonda chap rul):
 *
 *        [ rul ]  [  F ]        F  — old, haydovchi yonida (ustamali)
 *        [ BL ]  [ BM ]  [ BR ] BL/BM/BR — orqa chap / o'rta / o'ng
 *
 * Kodlar API kontrakti va `intercity_seat_claims.seat_code` CHECK'i bilan
 * bir xil — o'zgartirmang, faqat qo'shing.
 */
export const SEAT_CODES = ['F', 'BL', 'BM', 'BR'] as const;
export type SeatCode = (typeof SEAT_CODES)[number];

export const FRONT_SEAT: SeatCode = 'F';

/**
 * Haydovchi faqat SONINI aytganda qaysi joylar taklif qilinadi: o'rta joy
 * eng oxirgi (eng noqulay — 3 kishi taklif qilinsa, o'rta bo'sh qoladi).
 */
const OFFER_ORDER: readonly SeatCode[] = ['F', 'BL', 'BR', 'BM'];

/**
 * Yo'lovchi joy TANLAMAGANDA (eski ilova, so'rovlar taxtasi) — orqa
 * joylar avval, old joy oxirida: ustamali joy tanlovsiz berilmasin.
 */
const AUTO_ASSIGN_ORDER: readonly SeatCode[] = ['BL', 'BR', 'BM', 'F'];

export function isSeatCode(value: unknown): value is SeatCode {
  return typeof value === 'string' && (SEAT_CODES as readonly string[]).includes(value);
}

/** Kodlarni mashinadagi tartibda (F, BL, BM, BR) qaytaradi — ko'rinish uchun. */
export function sortSeats(codes: readonly string[]): SeatCode[] {
  return SEAT_CODES.filter((code) => codes.includes(code));
}

/**
 * Haydovchi e'lon qilganda taklif qilinadigan joylar: aniq ro'yxat berilsa
 * — o'sha (tartiblangan), aks holda [count] ta joy [OFFER_ORDER] bo'yicha.
 */
export function offeredSeatsFor(count: number, explicit?: readonly string[] | null): SeatCode[] {
  if (explicit && explicit.length > 0) return sortSeats(explicit);
  return sortSeats(OFFER_ORDER.slice(0, Math.max(0, Math.min(count, OFFER_ORDER.length))));
}

/** Tanlovsiz band uchun bo'sh joylar; yetmasa `null`. */
export function autoAssignSeats(
  offered: readonly string[],
  taken: readonly string[],
  count: number,
): SeatCode[] | null {
  const free = AUTO_ASSIGN_ORDER.filter((code) => offered.includes(code) && !taken.includes(code));
  return free.length >= count ? sortSeats(free.slice(0, count)) : null;
}

export type SeatChoiceProblem = 'unknown' | 'duplicate' | 'not_offered';

/** Yo'lovchi tanlagan kodlar yaroqlimi (band-ligi bu yerda EMAS — bazada). */
export function seatChoiceProblem(codes: readonly unknown[], offered: readonly string[]): SeatChoiceProblem | null {
  if (!codes.every(isSeatCode)) return 'unknown';
  if (new Set(codes).size !== codes.length) return 'duplicate';
  if (!codes.every((code) => offered.includes(code as string))) return 'not_offered';
  return null;
}

/**
 * O'rindiq bandi narxi: har joy `seatPrice`, old joy bo'lsa + ustama.
 * Ustama faqat yo'lovchi old joyni O'ZI tanlaganda ([chosen] = true) —
 * tanlovsiz berilgan joy uchun qo'shimcha haq olinmaydi.
 */
export function seatBookingPrice(
  trip: { seatPrice: number; frontSeatSurcharge?: number | null },
  codes: readonly string[],
  chosen: boolean,
): number {
  const base = codes.length * trip.seatPrice;
  const front = chosen && codes.includes(FRONT_SEAT) ? Math.max(0, trip.frontSeatSurcharge ?? 0) : 0;
  return base + front;
}

/**
 * Yangi qatnov uchun joylar va ustama: old joy taklif qilinmasa ustama 0
 * (ko'rinishda chalg'itmasin).
 */
export function seatPlan(
  seatsTotal: number,
  explicit: readonly string[] | null | undefined,
  routeFrontSurcharge: number | null | undefined,
): { offeredSeats: SeatCode[]; frontSeatSurcharge: number } {
  const offeredSeats = offeredSeatsFor(seatsTotal, explicit);
  return {
    offeredSeats,
    frontSeatSurcharge: offeredSeats.includes(FRONT_SEAT) ? Math.max(0, routeFrontSurcharge ?? 0) : 0,
  };
}
