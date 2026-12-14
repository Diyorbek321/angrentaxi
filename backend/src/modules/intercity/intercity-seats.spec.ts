import {
  autoAssignSeats,
  offeredSeatsFor,
  seatBookingPrice,
  seatChoiceProblem,
  seatPlan,
  sortSeats,
} from './intercity-seats';

describe('intercity-seats (058)', () => {
  it("kodlarni mashina tartibida qaytaradi: F, BL, BM, BR", () => {
    expect(sortSeats(['BR', 'F', 'BM'])).toEqual(['F', 'BM', 'BR']);
    expect(sortSeats(['XX', 'BL'])).toEqual(['BL']);
  });

  it("soni bilan e'lon: o'rta joy oxirgi taklif qilinadi", () => {
    expect(offeredSeatsFor(4)).toEqual(['F', 'BL', 'BM', 'BR']);
    expect(offeredSeatsFor(3)).toEqual(['F', 'BL', 'BR']);
    expect(offeredSeatsFor(1)).toEqual(['F']);
    expect(offeredSeatsFor(9)).toEqual(['F', 'BL', 'BM', 'BR']);
  });

  it("aniq ro'yxat berilsa — o'sha (oilasi bilan: faqat orqa)", () => {
    expect(offeredSeatsFor(4, ['BR', 'BL', 'BM'])).toEqual(['BL', 'BM', 'BR']);
  });

  it("tanlovsiz band: orqa joylar avval, old joy oxirida", () => {
    expect(autoAssignSeats(['F', 'BL', 'BM', 'BR'], [], 1)).toEqual(['BL']);
    expect(autoAssignSeats(['F', 'BL', 'BM', 'BR'], ['BL'], 2)).toEqual(['BM', 'BR']);
    expect(autoAssignSeats(['F', 'BL', 'BM', 'BR'], ['BL', 'BM', 'BR'], 1)).toEqual(['F']);
    expect(autoAssignSeats(['F', 'BL'], ['BL'], 2)).toBeNull();
  });

  it("tanlov tekshiruvi: noma'lum, takror, taklif qilinmagan", () => {
    const offered = ['BL', 'BM', 'BR'];
    expect(seatChoiceProblem(['BL', 'BR'], offered)).toBeNull();
    expect(seatChoiceProblem(['ZZ'], offered)).toBe('unknown');
    expect(seatChoiceProblem(['BL', 'BL'], offered)).toBe('duplicate');
    expect(seatChoiceProblem(['F'], offered)).toBe('not_offered');
  });

  it("narx: joylar × narx, old joy TANLANSA ustama", () => {
    const trip = { seatPrice: 25_000, frontSeatSurcharge: 5_000 };
    expect(seatBookingPrice(trip, ['BL', 'BR'], true)).toBe(50_000);
    expect(seatBookingPrice(trip, ['F', 'BL'], true)).toBe(55_000);
    // Server o'zi bergan old joy uchun qo'shimcha haq yo'q.
    expect(seatBookingPrice(trip, ['F'], false)).toBe(25_000);
    expect(seatBookingPrice({ seatPrice: 25_000 }, ['F'], true)).toBe(25_000);
  });

  it("yangi qatnov: old joy taklif qilinmasa ustama 0", () => {
    expect(seatPlan(4, null, 5_000)).toEqual({ offeredSeats: ['F', 'BL', 'BM', 'BR'], frontSeatSurcharge: 5_000 });
    expect(seatPlan(3, ['BL', 'BM', 'BR'], 5_000)).toEqual({ offeredSeats: ['BL', 'BM', 'BR'], frontSeatSurcharge: 0 });
    expect(seatPlan(2, undefined, null)).toEqual({ offeredSeats: ['F', 'BL'], frontSeatSurcharge: 0 });
  });
});
