import { NotFoundException } from '@nestjs/common';
import { ProductStatus } from '../../database/entities/product.entity';
import { MarketService } from './market.service';

/** Sotilgan mahsulotni o'chirish 500 berardi (`stock_movements` FK) — endi yashiriladi. */
describe("MarketService — mahsulotni o'chirish", () => {
  function setup(opts: { movements?: number; orders?: number; removeError?: unknown; status?: ProductStatus } = {}) {
    const product = {
      id: 'prod-1',
      storeId: 'store-1',
      status: opts.status ?? ProductStatus.ACTIVE,
      imageKey: 'catalog/abc.jpg',
    };
    const productRepo = {
      findOne: jest.fn(async ({ where }: { where: { id: string; storeId?: string } }) =>
        where.id === product.id && (where.storeId === undefined || where.storeId === product.storeId) ? product : null,
      ),
      remove: jest.fn(async () => {
        if (opts.removeError) throw opts.removeError;
        return product;
      }),
      update: jest.fn(async () => ({ affected: 1 })),
    };
    const movementRepo = { count: jest.fn(async () => opts.movements ?? 0) };
    const qb = {
      where: jest.fn().mockReturnThis(),
      getCount: jest.fn(async () => opts.orders ?? 0),
    };
    const orderRepo = { createQueryBuilder: jest.fn(() => qb) };
    const none = {} as never;
    const service = new MarketService(
      none,
      none,
      productRepo as never,
      movementRepo as never,
      orderRepo as never,
      none,
      none,
      none,
      none,
      none,
      none,
      none,
    );
    return { service, productRepo, movementRepo, qb };
  }

  it("tarixsiz mahsulot — haqiqatan o'chiriladi, rasm kaliti qaytadi", async () => {
    const { service, productRepo } = setup();
    await expect(service.deleteProduct('store-1', 'prod-1')).resolves.toEqual({
      deleted: true,
      hidden: false,
      imageKey: 'catalog/abc.jpg',
    });
    expect(productRepo.remove).toHaveBeenCalled();
    expect(productRepo.update).not.toHaveBeenCalled();
  });

  it("zaxira harakati bor — o'chirilmaydi, yashiriladi; rasm saqlanadi", async () => {
    const { service, productRepo } = setup({ movements: 3 });
    await expect(service.deleteProduct('store-1', 'prod-1')).resolves.toEqual({
      deleted: false,
      hidden: true,
      imageKey: null,
    });
    expect(productRepo.remove).not.toHaveBeenCalled();
    expect(productRepo.update).toHaveBeenCalledWith({ id: 'prod-1' }, { status: ProductStatus.HIDDEN });
  });

  it("buyurtmada bor (items jsonb) — yashiriladi", async () => {
    const { service, productRepo, qb } = setup({ orders: 1 });
    await expect(service.deleteProduct('store-1', 'prod-1')).resolves.toMatchObject({ deleted: false, hidden: true });
    expect(qb.where).toHaveBeenCalledWith('o.items @> CAST(:needle AS jsonb)', {
      needle: JSON.stringify([{ productId: 'prod-1' }]),
    });
    expect(productRepo.remove).not.toHaveBeenCalled();
  });

  it('allaqachon yashirilgan — qayta yozilmaydi', async () => {
    const { service, productRepo } = setup({ movements: 1, status: ProductStatus.HIDDEN });
    await expect(service.deleteProduct('store-1', 'prod-1')).resolves.toMatchObject({ hidden: true });
    expect(productRepo.update).not.toHaveBeenCalled();
  });

  it("poyga: tekshiruvdan keyin sotildi (FK 23503) — 500 emas, yashiriladi", async () => {
    const { service, productRepo } = setup({ removeError: Object.assign(new Error('fk'), { code: '23503' }) });
    await expect(service.deleteProduct('store-1', 'prod-1')).resolves.toEqual({
      deleted: false,
      hidden: true,
      imageKey: null,
    });
    expect(productRepo.update).toHaveBeenCalledWith({ id: 'prod-1' }, { status: ProductStatus.HIDDEN });
  });

  it('boshqa baza xatosi yutilmaydi', async () => {
    const { service } = setup({ removeError: new Error('connection lost') });
    await expect(service.deleteProduct('store-1', 'prod-1')).rejects.toThrow('connection lost');
  });

  it("begona do'kon mahsuloti — 404", async () => {
    const { service } = setup();
    await expect(service.deleteProduct('store-2', 'prod-1')).rejects.toThrow(NotFoundException);
  });

  it('admin moderatsiyasi — xuddi shu qoida', async () => {
    const { service, productRepo } = setup({ movements: 2 });
    await expect(service.adminDeleteProduct('prod-1')).resolves.toMatchObject({ deleted: false, hidden: true });
    expect(productRepo.remove).not.toHaveBeenCalled();
    await expect(service.adminDeleteProduct('missing')).rejects.toThrow(NotFoundException);
  });
});
