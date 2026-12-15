import { NotFoundException } from '@nestjs/common';
import { Place } from '../../../database/entities/place.entity';
import { normalizeForSearch, PlacesService } from './places.service';

const place = (over: Partial<Place> = {}): Place =>
  ({
    id: 'p1',
    name: 'Dehqon bozori',
    altNames: ['Дехканский рынок'],
    kind: 'market',
    street: "Navoiy ko'chasi",
    lat: 41.0105,
    lng: 70.0795,
    isActive: true,
    createdAt: new Date(0),
    updatedAt: new Date(0),
    ...over,
  }) as Place;

function makeRepo(rows: Place[] = []) {
  return {
    find: jest.fn().mockResolvedValue(rows),
    findOne: jest.fn(),
    create: jest.fn((v: Partial<Place>) => v),
    save: jest.fn(async (v: Partial<Place>) => ({ id: 'new', ...v })),
    remove: jest.fn().mockResolvedValue(undefined),
    createQueryBuilder: jest.fn(),
  };
}

const serviceWith = (repo: ReturnType<typeof makeRepo>) => new PlacesService(repo as never);

describe('normalizeForSearch', () => {
  it('treats Latin/Cyrillic and apostrophe variants alike', () => {
    expect(normalizeForSearch("O‘zbekiston ko'chasi")).toBe(normalizeForSearch('Ozbekiston kochasi'));
    expect(normalizeForSearch('Хорезмская')).toBe(normalizeForSearch('Xorezmskaya'));
    expect(normalizeForSearch('Qo‘l')).toBe('kol');
  });
});

describe('PlacesService (OSM list)', () => {
  const service = serviceWith(makeRepo());

  it('finds markets for "bozor" (was empty with the phone geocoder)', async () => {
    const kinds = (await service.search('bozor')).map((p) => p.kind);
    expect(kinds).toContain('market');
  });

  it('finds the bus station in Cyrillic and Latin', async () => {
    const latin = (await service.search('avtovokzal')).map((p) => p.name);
    expect(latin.some((n) => /Автовокзал|vokzal/i.test(n))).toBe(true);
  });

  it('finds streets by partial name', async () => {
    const names = (await service.search('navoiy')).map((p) => p.name);
    expect(names).toContain("Navoiy ko'chasi");
  });

  it('labels results in the asked language', async () => {
    const [first] = await service.search('maktab', { lang: 'ru' });
    expect(first.subtitle.startsWith('Школа')).toBe(true);
  });

  it('caps the result count and returns nothing for gibberish', async () => {
    expect(await service.search('maktab', { limit: 3 })).toHaveLength(3);
    expect(await service.search('zzqqxyy')).toHaveLength(0);
  });
});

describe('PlacesService (admin places)', () => {
  afterEach(() => jest.useRealTimers());

  it('finds a place OSM lacks, by name, Cyrillic alt name and kind word', async () => {
    const service = serviceWith(makeRepo([place()]));
    expect((await service.search('dehqon'))[0]).toEqual({
      name: 'Dehqon bozori',
      subtitle: "Bozor · Navoiy ko'chasi",
      kind: 'market',
      lat: 41.0105,
      lng: 70.0795,
    });
    expect((await service.search('дехканский'))[0].name).toBe('Dehqon bozori');
    expect((await service.search('bozor', { limit: 20 })).map((p) => p.name)).toContain('Dehqon bozori');
  });

  it('ranks an admin place above an equally matching OSM place', async () => {
    // "Kiyim bozori" OSM'da bor; admin xuddi shunday mos keladigan joyni boshqa nuqtada qo'shdi.
    const service = serviceWith(makeRepo([place({ name: 'Kiyim bozori', altNames: [], lat: 41.05, lng: 70.2 })]));
    const results = await service.search('kiyim bozori');
    expect(results[0]).toMatchObject({ name: 'Kiyim bozori', lat: 41.05 });
    expect(results.filter((p) => p.name === 'Kiyim bozori')).toHaveLength(2);
  });

  it('does not let an admin place beat a much better OSM match', async () => {
    const service = serviceWith(makeRepo([place({ name: 'Navoiyobod savdo', altNames: [], kind: 'shop' })]));
    const [first] = await service.search("navoiy ko'chasi");
    expect(first.name).toBe("Navoiy ko'chasi");
  });

  it('drops the OSM copy of a place the admin re-added nearby', async () => {
    const service = serviceWith(
      makeRepo([place({ name: 'Kiyim bozori', altNames: [], lat: 41.0049, lng: 70.0633 })]),
    );
    const hits = (await service.search('kiyim bozori')).filter((p) => p.name === 'Kiyim bozori');
    expect(hits).toHaveLength(1);
    expect(hits[0].lat).toBe(41.0049);
  });

  it('keeps searching the OSM list when the database read fails', async () => {
    const repo = makeRepo();
    repo.find.mockRejectedValue(new Error('connection refused'));
    const service = serviceWith(repo);
    const logger = (service as unknown as { logger: { error: (m: string) => void } }).logger;
    const logged = jest.spyOn(logger, 'error').mockImplementation(() => undefined);

    const kinds = (await service.search('bozor')).map((p) => p.kind);

    expect(kinds).toContain('market');
    expect(logged).toHaveBeenCalledTimes(1);
  });

  it('reads the database once per TTL, and again right after a write', async () => {
    jest.useFakeTimers({ now: 0 });
    const repo = makeRepo([place()]);
    const service = serviceWith(repo);

    await Promise.all([service.search('dehqon'), service.search('dehqon')]);
    await service.search('bozor');
    expect(repo.find).toHaveBeenCalledTimes(1);
    expect(repo.find).toHaveBeenCalledWith({ where: { isActive: true } });

    jest.setSystemTime(61_000);
    await service.search('dehqon');
    expect(repo.find).toHaveBeenCalledTimes(2);

    await service.create({ name: 'Yangi joy', kind: 'place', lat: 41, lng: 70.1 });
    await service.search('dehqon');
    expect(repo.find).toHaveBeenCalledTimes(3);
  });
});

describe('PlacesService management', () => {
  it('creates with defaults', async () => {
    const repo = makeRepo();
    await serviceWith(repo).create({ name: 'Dehqon bozori', kind: 'market', lat: 41.01, lng: 70.07 });
    expect(repo.save).toHaveBeenCalledWith({
      name: 'Dehqon bozori',
      altNames: [],
      kind: 'market',
      street: null,
      lat: 41.01,
      lng: 70.07,
      isActive: true,
    });
  });

  it('updates only the given fields', async () => {
    const repo = makeRepo();
    const existing = place();
    repo.findOne.mockResolvedValue(existing);
    await serviceWith(repo).update('p1', { isActive: false });
    expect(repo.save).toHaveBeenCalledWith({ ...existing, isActive: false });
  });

  it('404s for an unknown id on update and delete', async () => {
    const repo = makeRepo();
    repo.findOne.mockResolvedValue(null);
    const service = serviceWith(repo);
    await expect(service.update('x', { name: 'A' })).rejects.toBeInstanceOf(NotFoundException);
    await expect(service.remove('x')).rejects.toBeInstanceOf(NotFoundException);
    expect(repo.remove).not.toHaveBeenCalled();
  });

  it('deletes an existing place', async () => {
    const repo = makeRepo();
    const existing = place();
    repo.findOne.mockResolvedValue(existing);
    await serviceWith(repo).remove('p1');
    expect(repo.remove).toHaveBeenCalledWith(existing);
  });

  it('lists with search, status filter and pagination', async () => {
    const qb = {
      andWhere: jest.fn().mockReturnThis(),
      orderBy: jest.fn().mockReturnThis(),
      addOrderBy: jest.fn().mockReturnThis(),
      skip: jest.fn().mockReturnThis(),
      take: jest.fn().mockReturnThis(),
      getManyAndCount: jest.fn().mockResolvedValue([[place()], 21]),
    };
    const repo = makeRepo();
    repo.createQueryBuilder.mockReturnValue(qb);

    const result = await serviceWith(repo).findAll({ q: '50%_off', status: 'hidden', page: 2, limit: 20 });

    expect(result).toEqual({ items: [place()], total: 21, page: 2, limit: 20 });
    expect(qb.andWhere).toHaveBeenCalledWith(expect.stringContaining('ILIKE :q'), { q: '%50\\%\\_off%' });
    expect(qb.andWhere).toHaveBeenCalledWith('place.is_active = :active', { active: false });
    expect(qb.skip).toHaveBeenCalledWith(20);
    expect(qb.take).toHaveBeenCalledWith(20);
  });
});
