import { validate } from 'class-validator';
import { plainToInstance } from 'class-transformer';
import { CreatePlaceDto, ManagePlacesQueryDto, UpdatePlaceDto } from './place.dto';

const valid = {
  name: '  Dehqon bozori ',
  altNames: ['Дехканский рынок', ' ', 'Дехканский рынок'],
  kind: 'market',
  street: '',
  lat: 41.0105,
  lng: 70.0795,
};

const messagesFor = async (cls: new () => object, body: object) =>
  (await validate(plainToInstance(cls, body))).flatMap((e) => Object.values(e.constraints ?? {}));

describe('CreatePlaceDto', () => {
  it('accepts a place in Angren and tidies the text fields', async () => {
    const dto = plainToInstance(CreatePlaceDto, valid);
    expect(await validate(dto)).toHaveLength(0);
    expect(dto.name).toBe('Dehqon bozori');
    expect(dto.altNames).toEqual(['Дехканский рынок']);
    expect(dto.street).toBeNull();
  });

  it('rejects an unknown kind', async () => {
    const messages = await messagesFor(CreatePlaceDto, { ...valid, kind: 'bazaar' });
    expect(messages.join(' ')).toContain("Joy turi noto'g'ri");
  });

  it.each([
    ['swapped lat/lng', { lat: 70.0795, lng: 41.0105 }],
    ['Tashkent', { lat: 41.3111, lng: 69.2797 }],
  ])('rejects coordinates outside Angren (%s) with an Uzbek message', async (_label, coords) => {
    const messages = await messagesFor(CreatePlaceDto, { ...valid, ...coords });
    expect(messages.some((m) => m.includes('Angren hududida'))).toBe(true);
  });

  it('requires a name of at least 2 characters', async () => {
    expect(await messagesFor(CreatePlaceDto, { ...valid, name: ' a ' })).not.toHaveLength(0);
  });
});

describe('UpdatePlaceDto', () => {
  it('allows a partial update and still bounds coordinates', async () => {
    expect(await messagesFor(UpdatePlaceDto, { isActive: false })).toHaveLength(0);
    expect(await messagesFor(UpdatePlaceDto, { lat: 39.6 })).not.toHaveLength(0);
  });
});

describe('ManagePlacesQueryDto', () => {
  it('accepts status filter values only', async () => {
    expect(await messagesFor(ManagePlacesQueryDto, { status: 'hidden' })).toHaveLength(0);
    expect(await messagesFor(ManagePlacesQueryDto, { status: 'false' })).not.toHaveLength(0);
  });
});
