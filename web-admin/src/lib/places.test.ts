import { describe, expect, it } from 'vitest';
import {
  isInAngren,
  mapUrl,
  parseAltNames,
  parseCoordinate,
  parseCoordinatePair,
  placeKindLabel,
  validatePlaceForm,
  type PlaceForm,
} from './places';

const VALID: PlaceForm = {
  name: 'Dehqon bozori',
  altNames: ['Дехканский рынок'],
  kind: 'market',
  street: null,
  lat: 41.0105,
  lng: 70.0795,
  isActive: true,
};

describe('parseCoordinatePair', () => {
  it.each([
    ['41.0105, 70.0795'],
    ['41.0105,70.0795'],
    ['41.0105 70.0795'],
    ['  41.0105 ;  70.0795 '],
    ['41,0105, 70,0795'],
    ['41,0105; 70,0795'],
  ])('xaritadan nusxani ajratadi: %s', (raw) => {
    expect(parseCoordinatePair(raw)).toEqual({ lat: 41.0105, lng: 70.0795 });
  });

  it.each([['41.0105'], ['41,0105'], ['41'], [''], ['abc, def'], ['41.1, 70.2, 3']])(
    'juftlik emas: %s',
    (raw) => {
      expect(parseCoordinatePair(raw)).toBeNull();
    }
  );
});

describe('parseCoordinate / parseAltNames', () => {
  it('vergulli o\'nlikni qabul qiladi, bo\'sh — NaN', () => {
    expect(parseCoordinate(' 41,0105 ')).toBe(41.0105);
    expect(parseCoordinate('')).toBeNaN();
  });

  it("bo'shlarni tashlaydi va takrorlarni birlashtiradi", () => {
    expect(parseAltNames('Дехканский рынок, ,Eski bozor,  Дехканский рынок ')).toEqual([
      'Дехканский рынок',
      'Eski bozor',
    ]);
    expect(parseAltNames('   ')).toEqual([]);
  });
});

describe('validatePlaceForm', () => {
  it("to'g'ri forma — xato yo'q", () => {
    expect(validatePlaceForm(VALID)).toEqual({});
  });

  it('nom, tur va koordinatani talab qiladi', () => {
    const errors = validatePlaceForm({ ...VALID, name: ' a ', kind: '', lat: Number.NaN, lng: Number.NaN });
    expect(Object.keys(errors).sort()).toEqual(['kind', 'lat', 'lng', 'name']);
  });

  it('Angrendan tashqari nuqtani rad etadi', () => {
    const errors = validatePlaceForm({ ...VALID, lat: 41.3111, lng: 69.2797 });
    expect(errors.lat).toBeDefined();
    expect(errors.lng).toBeDefined();
  });

  it('almashib ketgan lat/lng ni alohida aytadi', () => {
    const errors = validatePlaceForm({ ...VALID, lat: 70.0795, lng: 41.0105 });
    expect(errors.lat).toBe(errors.lng);
    expect(errors.lat).toMatch(/almashib/);
  });

  it('noma\'lum turni rad etadi', () => {
    expect(validatePlaceForm({ ...VALID, kind: 'bazaar' }).kind).toBeDefined();
  });
});

describe('yordamchilar', () => {
  it('isInAngren chegaralari', () => {
    expect(isInAngren(41.0105, 70.0795)).toBe(true);
    expect(isInAngren(40.79, 70)).toBe(false);
  });

  it('tur yorlig\'i, noma\'lum kod o\'zicha', () => {
    expect(placeKindLabel('market')).toBe('Bozor');
    expect(placeKindLabel('xyz')).toBe('xyz');
  });

  it('xarita havolasi', () => {
    expect(mapUrl(41.01, 70.07)).toContain('mlat=41.01&mlon=70.07');
  });
});
