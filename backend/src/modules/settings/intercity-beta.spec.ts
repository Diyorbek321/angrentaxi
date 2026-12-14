import { intercityBetaActive, normalizeBetaPhone, runAsIntercityBeta } from './intercity-beta';

describe('intercity-beta (058)', () => {
  it("raqamni +998XXXXXXXXX ga keltiradi", () => {
    expect(normalizeBetaPhone('+998 90 123-45-67')).toBe('+998901234567');
    expect(normalizeBetaPhone('998901234567')).toBe('+998901234567');
    expect(normalizeBetaPhone('90 123 45 67')).toBe('+998901234567');
    expect(normalizeBetaPhone('12345')).toBeNull();
    expect(normalizeBetaPhone('+7 900 123 45 67')).toBeNull();
  });

  it("kontekst faqat runAsIntercityBeta ichida, async chegaradan o'tib ham", async () => {
    expect(intercityBetaActive()).toBe(false);
    await runAsIntercityBeta(async () => {
      await Promise.resolve();
      expect(intercityBetaActive()).toBe(true);
    });
    expect(intercityBetaActive()).toBe(false);
  });
});
