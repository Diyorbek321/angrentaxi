import { normalizeForSearch, PlacesService } from './places.service';

describe('normalizeForSearch', () => {
  it('treats Latin/Cyrillic and apostrophe variants alike', () => {
    expect(normalizeForSearch("O‘zbekiston ko'chasi")).toBe(normalizeForSearch('Ozbekiston kochasi'));
    expect(normalizeForSearch('Хорезмская')).toBe(normalizeForSearch('Xorezmskaya'));
    expect(normalizeForSearch('Qo‘l')).toBe('kol');
  });
});

describe('PlacesService', () => {
  const service = new PlacesService();

  it('finds markets for "bozor" (was empty with the phone geocoder)', () => {
    const kinds = service.search('bozor').map((p) => p.kind);
    expect(kinds).toContain('market');
  });

  it('finds the bus station in Cyrillic and Latin', () => {
    const latin = service.search('avtovokzal').map((p) => p.name);
    expect(latin.some((n) => /Автовокзал|vokzal/i.test(n))).toBe(true);
  });

  it('finds streets by partial name', () => {
    const names = service.search('navoiy').map((p) => p.name);
    expect(names).toContain("Navoiy ko'chasi");
  });

  it('labels results in the asked language', () => {
    const [first] = service.search('maktab', { lang: 'ru' });
    expect(first.subtitle.startsWith('Школа')).toBe(true);
  });

  it('caps the result count and returns nothing for gibberish', () => {
    expect(service.search('maktab', { limit: 3 })).toHaveLength(3);
    expect(service.search('zzqqxyy')).toHaveLength(0);
  });
});
