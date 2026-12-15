import {
  BadRequestException,
  ConflictException,
  Injectable,
  Logger,
  NotFoundException,
  OnModuleInit,
  Optional,
} from '@nestjs/common';
import { randomUUID } from 'crypto';
import { Cron, CronExpression } from '@nestjs/schedule';
import { InjectRepository } from '@nestjs/typeorm';
import { Between, In, LessThan, MoreThanOrEqual, Not, Raw, Repository } from 'typeorm';
import { trendingProductIds } from './market-trending';
import { normalizeProductQuery, searchProductIds } from './market-product-search';
import { toPublicStore } from './public-store';
import { Store, StoreDeliveryMode, StoreStatus } from '../../database/entities/store.entity';
import { MarketCategory } from '../../database/entities/market-category.entity';
import { Product, ProductStatus } from '../../database/entities/product.entity';
import { StockMovement } from '../../database/entities/stock-movement.entity';
import {
  MarketOrder,
  MarketOrderDeliveryMode,
  MarketOrderStatus,
  MarketPaymentMethod,
} from '../../database/entities/market-order.entity';
import {
  Transaction,
  TransactionStatus,
  TransactionType,
} from '../../database/entities/transaction.entity';
import { UpdateStoreDto } from './dto/update-store.dto';
import { CreateCategoryDto, UpdateCategoryDto } from './dto/category.dto';
import { CreateProductDto, UpdateProductDto } from './dto/product.dto';
import { BulkUpdateProductsDto } from './dto/bulk-update-products.dto';
import { VendorProductQueryDto } from './dto/vendor-product-query.dto';
import { countProductsByCategory, vendorStockSummary, VendorStockSummary } from './vendor-catalog-summary';
import { browseVendorProducts } from './vendor-product-browse';
import { CreateMarketOrderDto } from './dto/create-market-order.dto';
import { CreateStoreAdminDto } from './dto/create-store-admin.dto';
import { CatalogModerationQueryDto, likePattern } from '../../common/dto/catalog-moderation-query.dto';
import { RealtimeGateway } from '../realtime/realtime.gateway';
import { UsersService } from '../users/users.service';
import { UserRole } from '../../database/entities/user.entity';
import { OrderStatus, PaymentMethod, ServiceType } from '../../database/entities/order.entity';
import { OrdersService } from '../orders/orders.service';
import { MatchingService } from '../matching/matching.service';
import { TariffsService } from '../tariffs/tariffs.service';
import { SettingsService } from '../settings/settings.service';
import { clampPageSize } from '../../common/utils/pagination.util';
import { DeliveryEvent, DeliveryEventsService } from '../delivery/delivery-events.service';
import { checkoutDeliveryFee, deliveryRideDetails } from '../delivery/delivery-ride-details';
import { appliedDeliveryFee } from '../settings/delivery-pricing';
import { CourierTracking, courierTracking } from '../delivery/delivery-tracking';
import { assertCustomerMayCheckout } from '../delivery/customer-delivery-gates';
import { withHandoverCodes } from '../delivery/handover-code';
import { assertVendorCanConfirmReturn, handleVendorReturnEvent } from '../delivery/vendor-return';
import { OrdersReturnService } from '../orders/orders-return.service';
import { AuditLogService } from '../audit/audit-log.service';
import {
  CARD_PAYMENT_EXPIRED_REASON,
  UNPAID_CARD_EXPIRY_BATCH,
  assertCheckoutPaymentAllowed,
  assertVendorOrderPaid,
  cardPaymentPending,
  closePendingCardPayments,
  isCardOrder,
  isVendorOrderPaid,
  notPaidByCardSql,
  paidCardOrderIds,
} from '../delivery/vendor-card-payment';
import { unpaidCardOrderCancelledText } from '../notifications/misc-notification-texts';
import { PromotionsService } from '../promotions/promotions.service';
import { PromoCodesService } from '../promo-codes/promo-codes.service';
import { NotificationsService } from '../notifications/notifications.service';
import { Promotion, PromotionVendorType } from '../../database/entities/promotion.entity';
import { priceCatalogItem, priceOrderLines, strongestPromotion } from '../promotions/promotion-pricing';
import {
  cancelNotAllowed,
  cleanCancelReason,
  customerCanCancel,
  withCustomerFields,
} from '../delivery/vendor-checkout';
import { creditPromoCompensation } from '../delivery/promo-compensation';
import { isSelfDelivered, vendorOrderCommission, vendorRevenue } from '../delivery/vendor-checkout';
import { FiscalReceiptsService } from '../fiscal/fiscal-receipts.service';
import { normalizeAddressDetails } from '../../common/dto/address-details.dto';

// Rolling window the jsonb-item analytics (best sellers, category breakdown,
// stock turnover) are computed over, plus a hard row cap in case a very busy
// store fills that window. Both exist because `items` is jsonb and cannot be
// aggregated by a plain SUM — the rows have to be read into the process, so the
// set they are read from must be bounded.
const ANALYTICS_WINDOW_DAYS = 30;
const ANALYTICS_MAX_ORDERS = 2000;
const ANALYTICS_MAX_PRODUCTS = 2000;

// Dashboard list sizes. Both were previously derived by slicing a full-table
// read; they are now the query's own LIMIT.
const RECENT_ORDERS_LIMIT = 5;
// Bosh sahifa trend lentasi sahifasi (ilova 20 tadan yuklaydi).
const TRENDING_DEFAULT_LIMIT = 20;
const TRENDING_MAX_LIMIT = 50;

/** Sahifa ≥ 1, limit 1..TRENDING_MAX_LIMIT (lenta va qidiruv uchun umumiy). */
function productPaging(page: number, limit: number): { safePage: number; safeLimit: number } {
  return {
    safeLimit: Math.min(Math.max(Math.trunc(limit) || TRENDING_DEFAULT_LIMIT, 1), TRENDING_MAX_LIMIT),
    safePage: Math.max(Math.trunc(page) || 1, 1),
  };
}
const LOW_STOCK_LIST_LIMIT = 50;

// Default page size for a customer's own order history. Kept generous so the
// existing clients — which send no pagination parameters at all — keep seeing
// their whole realistic history in one response.
const CUSTOMER_ORDERS_DEFAULT_LIMIT = 50;
const CUSTOMER_ORDERS_MAX_LIMIT = 100;

/** `deleteProduct` natijasi: o'chirildi yoki (tarixi bor) yashirildi. */
export interface ProductRemoval {
  deleted: boolean;
  hidden: boolean;
  /** O'chirilgan mahsulot rasmi — chaqiruvchi tashlaydi; yashirilganda null. */
  imageKey: string | null;
}

const ORDER_TRANSITIONS: Record<string, MarketOrderStatus> = {
  [MarketOrderStatus.NEW]: MarketOrderStatus.PACKING,
  [MarketOrderStatus.PACKING]: MarketOrderStatus.SHIPPED,
  [MarketOrderStatus.SHIPPED]: MarketOrderStatus.DELIVERED,
};

@Injectable()
export class MarketService implements OnModuleInit {
  private readonly logger = new Logger(MarketService.name);

  constructor(
    @InjectRepository(Store) private readonly storeRepo: Repository<Store>,
    @InjectRepository(MarketCategory)
    private readonly categoryRepo: Repository<MarketCategory>,
    @InjectRepository(Product) private readonly productRepo: Repository<Product>,
    @InjectRepository(StockMovement)
    private readonly movementRepo: Repository<StockMovement>,
    @InjectRepository(MarketOrder) private readonly orderRepo: Repository<MarketOrder>,
    @InjectRepository(Transaction) private readonly transactionRepo: Repository<Transaction>,
    private readonly realtimeGateway: RealtimeGateway,
    private readonly usersService: UsersService,
    private readonly ordersService: OrdersService,
    private readonly matchingService: MatchingService,
    private readonly tariffsService: TariffsService,
    private readonly settingsService: SettingsService,
    @Optional() private readonly deliveryEvents?: DeliveryEventsService,
    // v5 (docs/specs/food-market-ux-v5.md): aksiyalar, promokod, push.
    @Optional() private readonly promotionsService?: PromotionsService,
    @Optional() private readonly promoCodesService?: PromoCodesService,
    @Optional() private readonly notificationsService?: NotificationsService,
    // O'zi yetkazgan buyurtmaning sotuvchi cheki (kuryer yetkazganini
    // FiscalReceiptsService o'zi `delivered` hodisasidan yozadi). Ixtiyoriy —
    // qo'lda yig'iladigan spec'lar uchun.
    @Optional() private readonly fiscalReceipts?: FiscalReceiptsService,
    // Yetkazish hodisalari (INCIDENT-POLICY §2). Ixtiyoriy — qo'lda yig'iladigan spec'lar.
    @Optional() private readonly orderReturns?: OrdersReturnService,
    @Optional() private readonly auditLog?: AuditLogService,
  ) {}

  onModuleInit(): void {
    this.deliveryEvents?.subscribe((event) =>
      event.marketOrderId ? this.onDeliveryEvent(event.marketOrderId, event) : undefined,
    );
  }

  // ---------- shared helpers ----------

  async getStoreByOwner(ownerUserId: string): Promise<Store> {
    const store = await this.storeRepo.findOne({ where: { ownerUserId } });
    if (!store) {
      throw new NotFoundException('Store not found for this vendor account');
    }
    return store;
  }

  private async getOwnedProduct(storeId: string, productId: string): Promise<Product> {
    const product = await this.productRepo.findOne({ where: { id: productId, storeId } });
    if (!product) {
      throw new NotFoundException('Product not found');
    }
    return product;
  }

  private async recordStockChange(
    storeId: string,
    product: Product,
    newStock: number,
    note: string,
  ): Promise<Product> {
    const delta = newStock - product.stock;
    product.stock = newStock;
    product.status =
      newStock === 0
        ? ProductStatus.OUT
        : product.status === ProductStatus.OUT
          ? ProductStatus.ACTIVE
          : product.status;
    const saved = await this.productRepo.save(product);
    if (delta !== 0) {
      await this.movementRepo.save(
        this.movementRepo.create({ storeId, productId: product.id, delta, note }),
      );
    }
    return saved;
  }

  // ---------- vendor: store ----------

  async updateStore(ownerUserId: string, dto: UpdateStoreDto): Promise<Store> {
    const store = await this.getStoreByOwner(ownerUserId);
    Object.assign(store, dto);
    return this.storeRepo.save(store);
  }

  // ---------- vendor: categories ----------

  listCategories(storeId: string): Promise<MarketCategory[]> {
    return this.categoryRepo.find({ where: { storeId }, order: { sortOrder: 'ASC' } });
  }

  /** Sotuvchi paneli: har kategoriyada nechta mahsulot borligi bilan (sanash bazada). */
  async listCategoriesWithCounts(storeId: string): Promise<Array<MarketCategory & { productCount: number }>> {
    const [categories, counts] = await Promise.all([
      this.listCategories(storeId),
      countProductsByCategory(this.productRepo, storeId),
    ]);
    return categories.map((category) => ({ ...category, productCount: counts[category.id] ?? 0 }));
  }

  createCategory(storeId: string, dto: CreateCategoryDto): Promise<MarketCategory> {
    return this.categoryRepo.save(
      this.categoryRepo.create({
        storeId,
        name: dto.name,
        emoji: dto.emoji ?? '🛒',
        sortOrder: dto.sortOrder ?? 0,
      }),
    );
  }

  async updateCategory(
    storeId: string,
    id: string,
    dto: UpdateCategoryDto,
  ): Promise<MarketCategory> {
    const category = await this.categoryRepo.findOne({ where: { id, storeId } });
    if (!category) {
      throw new NotFoundException('Category not found');
    }
    Object.assign(category, dto);
    return this.categoryRepo.save(category);
  }

  async deleteCategory(storeId: string, id: string): Promise<void> {
    const category = await this.categoryRepo.findOne({ where: { id, storeId } });
    if (!category) {
      throw new NotFoundException('Category not found');
    }
    await this.categoryRepo.remove(category);
  }

  // ---------- vendor: products ----------

  /** Panel ro'yxati — har mahsulotda vitrinadagi kabi `finalPrice` / `discount` (spec §4). */
  async listProducts(storeId: string) {
    const [products, promotions] = await Promise.all([
      this.productRepo.find({ where: { storeId }, order: { createdAt: 'DESC' } }),
      this.activePromotions(storeId),
    ]);
    return products.map((product) => this.withProductPricing(product, promotions));
  }

  async browseProducts(storeId: string, query: VendorProductQueryDto) {
    const [page, promotions] = await Promise.all([
      browseVendorProducts(this.productRepo, storeId, query),
      this.activePromotions(storeId),
    ]);
    return { ...page, products: page.products.map((product) => this.withProductPricing(product, promotions)) };
  }

  private activePromotions(storeId: string): Promise<Promotion[]> {
    return this.promotionsService
      ? this.promotionsService.activeForVendor(PromotionVendorType.STORE, storeId)
      : Promise.resolve([]);
  }

  private withProductPricing(product: Product, promotions: readonly Promotion[]) {
    const priced = priceCatalogItem(
      { id: product.id, categoryId: product.categoryId, price: Number(product.price) },
      promotions,
    );
    return { ...product, finalPrice: priced.finalPrice, discount: priced.discount };
  }

  createProduct(storeId: string, dto: CreateProductDto): Promise<Product> {
    const stock = dto.stock;
    return this.productRepo.save(
      this.productRepo.create({
        storeId,
        name: dto.name,
        sku: dto.sku ?? null,
        price: dto.price,
        stock,
        unit: dto.unit,
        categoryId: dto.categoryId ?? null,
        emoji: dto.emoji ?? '📦',
        hue: dto.hue ?? Math.floor(Math.random() * 360),
        status: stock === 0 ? ProductStatus.OUT : ProductStatus.ACTIVE,
      }),
    );
  }

  async updateProduct(
    storeId: string,
    id: string,
    dto: UpdateProductDto,
  ): Promise<Product> {
    const product = await this.getOwnedProduct(storeId, id);

    if (dto.stock !== undefined && dto.stock !== product.stock) {
      await this.recordStockChange(storeId, product, dto.stock, "Qo'lda o'zgartirildi");
    }

    // `stock` ATAYLAB chiqarib tashlanadi: uning o'zgarishi yuqorida
    // `recordStockChange` orqali harakat jurnaliga yozildi, shuning uchun
    // uni `Object.assign` bilan ikkinchi marta qo'llash zaxira tarixini
    // chetlab o'tgan bo'lardi.
    const { stock: _stock, ...rest } = dto;
    Object.assign(product, rest);
    return this.productRepo.save(product);
  }

  async bulkUpdateProductStatus(
    storeId: string,
    dto: BulkUpdateProductsDto,
  ): Promise<{ updated: number }> {
    const products = await this.productRepo.find({
      where: { storeId },
    });
    const toUpdate = products.filter((p) => dto.productIds.includes(p.id));
    for (const product of toUpdate) {
      product.status = dto.status;
    }
    await this.productRepo.save(toUpdate);
    return { updated: toUpdate.length };
  }

  /** O'chirilgan mahsulotning rasm kaliti — chaqiruvchi faylni tozalaydi. */
  async deleteProduct(storeId: string, id: string): Promise<ProductRemoval> {
    const product = await this.getOwnedProduct(storeId, id);
    return this.removeOrHideProduct(product);
  }

  /**
   * Mahsulotni o'chirish — tarixi bo'lsa YASHIRISH.
   *
   * `stock_movements.product_id` — `products` ga FK (ON DELETE NO ACTION):
   * sotilgan yoki zaxirasi o'zgargan mahsulotni o'chirish 500 berardi.
   * Harakatlar jurnali va eski buyurtmalar (`market_orders.items` jsonb dagi
   * `productId`) shu mahsulotga ishora qiladi, ularni yo'qotib bo'lmaydi —
   * shuning uchun mahsulot `hidden` bo'ladi (do'kon vitrinasidan chiqadi,
   * sotuvchi panelida "Yashirilgan" bo'limida qoladi) va javob
   * `{ deleted: false, hidden: true }`. Rasm o'chirilmaydi (`imageKey` null).
   * Tarixsiz mahsulot — haqiqatan o'chiriladi.
   */
  private async removeOrHideProduct(product: Product): Promise<ProductRemoval> {
    if (!(await this.productHasHistory(product.id))) {
      try {
        await this.productRepo.remove(product);
        return { deleted: true, hidden: false, imageKey: product.imageKey };
      } catch (error) {
        // Poyga: tekshiruvdan keyin sotildi/zaxira o'zgardi — FK (23503).
        if ((error as { code?: string } | null)?.code !== '23503') throw error;
      }
    }
    if (product.status !== ProductStatus.HIDDEN) {
      await this.productRepo.update({ id: product.id }, { status: ProductStatus.HIDDEN });
    }
    return { deleted: false, hidden: true, imageKey: null };
  }

  private async productHasHistory(productId: string): Promise<boolean> {
    const movements = await this.movementRepo.count({ where: { productId }, take: 1 });
    if (movements > 0) return true;
    const orders = await this.orderRepo
      .createQueryBuilder('o')
      .where('o.items @> CAST(:needle AS jsonb)', { needle: JSON.stringify([{ productId }]) })
      .getCount();
    return orders > 0;
  }

  /** Sotuvchi paneli "Zaxira": tugagan/kam qolgan sonlari va to'ldirish ro'yxati. */
  stockSummary(store: Pick<Store, 'id' | 'lowStockThreshold'>): Promise<VendorStockSummary> {
    return vendorStockSummary(this.productRepo, store.id, store.lowStockThreshold ?? 0);
  }

  listStockMovements(storeId: string): Promise<StockMovement[]> {
    return this.movementRepo.find({
      where: { storeId },
      relations: ['product'],
      order: { createdAt: 'DESC' },
      take: 30,
    });
  }

  // ---------- vendor: orders ----------

  private async findOrderEntity(storeId: string, id: string): Promise<MarketOrder> {
    const order = await this.orderRepo.findOne({
      where: { id, storeId },
      relations: ['customer'],
    });
    if (!order) {
      throw new NotFoundException('Order not found');
    }
    return order;
  }

  async listOrders(storeId: string, status?: MarketOrderStatus) {
    const orders = await this.orderRepo.find({
      where: status ? { storeId, status } : { storeId },
      relations: ['customer'],
      order: { createdAt: 'DESC' },
    });
    const paid = await paidCardOrderIds(this.transactionRepo, orders);
    // Topshirish kodi — faqat mijozga (INCIDENT-POLICY §2).
    return this.withHandoverCodes(await Promise.all(orders.map((o) => this.withDelivery(o, paid.has(o.id)))));
  }

  private withHandoverCodes<T extends { delivery: CourierTracking | null }>(items: T[]): Promise<T[]> {
    return withHandoverCodes((sql, params) => this.orderRepo.query(sql, params), items);
  }

  async getOrder(storeId: string, id: string) {
    const order = await this.findOrderEntity(storeId, id);
    return this.withDelivery(order);
  }

  async togglePackItem(storeId: string, orderId: string, itemIndex: number) {
    const order = await this.findOrderEntity(storeId, orderId);
    const item = order.items[itemIndex];
    if (!item) {
      throw new BadRequestException('Invalid item index');
    }
    item.packed = !item.packed;
    const saved = await this.orderRepo.save(order);
    return this.withDelivery(saved);
  }

  async advanceOrder(storeId: string, orderId: string) {
    const order = await this.findOrderEntity(storeId, orderId);
    const next = ORDER_TRANSITIONS[order.status];
    if (!next) {
      throw new BadRequestException(`Order cannot advance from status "${order.status}"`);
    }
    // Kartali buyurtma to'lovdan oldin sotuvchiga ketmaydi (INCIDENT-POLICY §1).
    await assertVendorOrderPaid(this.transactionRepo, order);
    // Platforma kuryeri chaqirilgan buyurtma faqat kuryer topshirganda
    // (yoki dispetcher kuryer safarini yakunlaganda) "yetkazildi" bo'ladi.
    // Kuryer topilmagan bo'lsa ham: aks holda mijoz hech narsa olmagan
    // buyurtma yopilib, sotuvchiga komissiya hisoblanib ketardi.
    if (next === MarketOrderStatus.DELIVERED && order.deliveryOrderId) {
      throw new BadRequestException(
        "Buyurtmani kuryer topshiradi — kuryer topilmasa qayta chaqiring yoki dispetcherga murojaat qiling",
      );
    }
    let saved: MarketOrder;
    if (next === MarketOrderStatus.DELIVERED) {
      // Conditional write: the courier's completion marks the order delivered
      // too (onDeliveryEvent). Whichever lands first settles the vendor; the
      // loser gets a 409 instead of booking the commission a second time.
      const result = await this.orderRepo.update(
        { id: order.id, status: order.status },
        { status: next },
      );
      if (!result.affected) {
        throw new ConflictException('Order status has already changed — refresh the board');
      }
      saved = { ...order, status: next };
    } else if (order.status === MarketOrderStatus.NEW) {
      // Shartli yozuv: mijoz shu lahzada bekor qilgan bo'lsa (v5 §1),
      // yig'ish bekor qilingan buyurtmani "tiriltirmasin".
      const result = await this.orderRepo.update(
        { id: order.id, status: MarketOrderStatus.NEW },
        { status: next },
      );
      if (!result.affected) {
        throw new ConflictException('Order status has already changed — refresh the board');
      }
      saved = { ...order, status: next };
    } else {
      order.status = next;
      saved = await this.orderRepo.save(order);
    }
    this.realtimeGateway.emitToUser(saved.customerId, 'market:order:status', {
      orderId: saved.id,
      status: saved.status,
    });

    if (next === MarketOrderStatus.SHIPPED) {
      const store = await this.storeRepo.findOneOrFail({ where: { id: storeId } });
      if (store.deliveryMode === StoreDeliveryMode.PLATFORM) {
        saved = await this.dispatchDelivery(store, saved);
      }
    }

    if (next === MarketOrderStatus.DELIVERED) {
      const store = await this.storeRepo.findOneOrFail({ where: { id: storeId } });
      await this.settleDelivered(store, saved);
    }

    return this.withDelivery(saved);
  }

  // Settles the platform's commission on a delivered order's goods total —
  // separate from (and in addition to) any courier delivery-fee commission
  // OrdersService/DriversService already settles for the dispatched delivery
  // Order. A CASH order means the customer already paid the store directly
  // (at pickup, or via COD reconciliation with the courier) — the platform
  // never held that money, so only the commission the store now owes hits
  // the ledger, as a DEBIT (mirrors a driver's cash-trip commission in
  // OrdersService.completeTrip). Deliberately does NOT also book a gross
  // CREDIT for cash orders: doing so would let the store's ledger-computed
  // wallet balance (see PaymentsService.computeBalance, used by
  // requestWithdrawal) show a positive net payout it could withdraw from the
  // platform on top of cash it already has in hand. A CARD/online order
  // means the platform holds the funds, so the store is credited the gross
  // and debited the commission, netting to the payout the platform owes.
  private async settleDelivered(store: Store, order: MarketOrder): Promise<void> {
    await this.settleStoreEarnings(store, order);
    // Kuryer safari yo'q — chekni hech qanday `delivered` hodisasi yozmaydi.
    // Bir martalik: `createAndSend` mavjud chekni qaytaradi; xato chiqarmaydi.
    if (isSelfDelivered(order)) {
      await this.fiscalReceipts?.recordForVendorOrder('market', order.id);
    }
    // Promokod (platforma hisobidan): naqdni olgan tomonga farq qaytariladi.
    const isCash = order.paymentMethod === MarketPaymentMethod.CASH;
    if (!isCash || !(Number(order.promoDiscount ?? 0) > 0)) return;
    let collectorUserId: string | null = store.ownerUserId;
    if (order.deliveryOrderId) {
      const ride = await this.ordersService.findByIdOrThrow(order.deliveryOrderId);
      collectorUserId = ride.driverId ?? null;
    }
    await creditPromoCompensation(this.transactionRepo, {
      kind: 'market',
      vendorOrderId: order.id,
      isCash,
      promoDiscount: Number(order.promoDiscount),
      collectorUserId,
      collectorIsCourier: Boolean(order.deliveryOrderId),
    });
  }

  private async settleStoreEarnings(store: Store, order: MarketOrder): Promise<void> {
    // Hamyon rejimida (e-tijorat qonuni 23-modda) tovar summasi va komissiya
    // olib ketishda allaqachon daftarga yozilgan
    // (`delivery/vendor-wallet-settlement.ts`) — ikkinchi marta yozilmaydi.
    if (order.vendorWalletSettledAt) {
      return;
    }
    // Himoya (INCIDENT-POLICY §1): karta puli platformaga tushmagan bo'lsa,
    // sotuvchiga "karta tushumi" ham, komissiya ham yozilmaydi — aks holda
    // platforma olmagan pulini sotuvchiga qarz bo'lib qolardi.
    if (!(await isVendorOrderPaid(this.transactionRepo, order))) {
      this.logger.warn(
        `To'lanmagan kartali market buyurtmasi yetkazildi (${order.id}) — sotuvchiga tushum yozilmadi`,
      );
      return;
    }

    // Komissiya FAQAT tovardan, yetkazish haqidan hech qachon
    // (`vendorOrderCommission`). Sotuvchi tushumi: platforma kuryeri
    // yetkazsa — tovar (yetkazish haqi kuryer safarining to'lovi); o'zi
    // yetkazsa — tovar + yetkazish haqi (`vendorRevenue`).
    const commissionAmount = vendorOrderCommission(order, Number(store.commissionRate));
    const revenue = vendorRevenue(order);

    const isCash = order.paymentMethod === MarketPaymentMethod.CASH;
    const paymentMethod = isCash ? PaymentMethod.CASH : PaymentMethod.CARD;

    if (!isCash && revenue > 0) {
      await this.transactionRepo.save({
        userId: store.ownerUserId,
        orderId: null,
        amount: revenue,
        type: TransactionType.CREDIT,
        paymentMethod,
        status: TransactionStatus.COMPLETED,
        externalId: `market_order_${order.id}`,
      });
    }

    if (commissionAmount <= 0) {
      return;
    }
    await this.transactionRepo.save({
      userId: store.ownerUserId,
      orderId: null,
      amount: commissionAmount,
      type: TransactionType.DEBIT,
      paymentMethod,
      status: TransactionStatus.COMPLETED,
      externalId: `market_order_commission_${order.id}`,
    });
  }

  // Bridges a Market order into the ride-hailing driver-matching pipeline —
  // creates a real Order (store as pickup, customer as dropoff) and starts
  // the same nearest-driver search used by taxi/cargo.
  private async dispatchDelivery(store: Store, order: MarketOrder): Promise<MarketOrder> {
    if (store.lat == null || store.lng == null) {
      throw new BadRequestException(
        "Do'kon manzili (koordinatalar) sozlanmagan — Sozlamalar bo'limida o'rnating",
      );
    }
    const tariffs = await this.tariffsService.findAll('market');
    if (tariffs.length === 0) {
      throw new BadRequestException('No active delivery tariff configured for market orders');
    }

    // The courier ride IS the delivery the customer already paid for at
    // checkout: priced at that fee (the tariff price charged delivery twice)
    // and paid the same way as the order, so a card order never has the
    // courier asking for cash at the door.
    const deliveryOrder = await this.ordersService.create(
      order.customerId,
      {
        tariffId: tariffs[0].id,
        pickupLat: store.lat,
        pickupLng: store.lng,
        dropoffLat: order.deliveryLat,
        dropoffLng: order.deliveryLng,
        pickupAddress: store.name,
        dropoffAddress: order.deliveryAddress,
        serviceType: ServiceType.MARKET,
        paymentMethod:
          order.paymentMethod === MarketPaymentMethod.CASH ? PaymentMethod.CASH : PaymentMethod.CARD,
        details: {
          marketOrderId: order.id,
          ...deliveryRideDetails({
            vendorName: store.name,
            vendorPhone: store.phone ?? null,
            customerPhone: order.customerPhone ?? order.customer?.phone ?? null,
            itemsCount: order.items.reduce((sum, item) => sum + item.qty, 0),
            totalPrice: order.totalPrice,
            // Tovar summasi — kuryer do'konga shuni to'laydi (`vendor-cash.ts`).
            itemsTotal: Number(order.totalPrice) - checkoutDeliveryFee(order),
            isCash: order.paymentMethod === MarketPaymentMethod.CASH,
            promoDiscount: Number(order.promoDiscount ?? 0),
            addressDetails: order.addressDetails ?? null,
          }),
        },
      },
      { agreedFare: checkoutDeliveryFee(order) },
    );
    this.matchingService.startSearch(deliveryOrder.id).catch(() => {
      // Matching failures are logged inside MatchingService itself; the
      // market order still ships, just without an auto-assigned courier yet.
    });

    order.deliveryOrderId = deliveryOrder.id;
    return this.orderRepo.save(order);
  }

  /**
   * Sends a new courier for a SHIPPED platform-delivery order whose previous
   * courier ride ended without a delivery. Refuses while a courier ride is
   * still live, so a double click cannot put two couriers on one parcel.
   */
  async redispatchDelivery(storeId: string, id: string) {
    const order = await this.findOrderEntity(storeId, id);
    if (order.status !== MarketOrderStatus.SHIPPED) {
      throw new BadRequestException('Only shipped orders can be sent to a courier');
    }
    const store = await this.storeRepo.findOneOrFail({ where: { id: storeId } });
    if (store.deliveryMode !== StoreDeliveryMode.PLATFORM) {
      throw new BadRequestException('This store delivers its own orders');
    }
    if (order.deliveryOrderId) {
      const ride = await this.ordersService.findByIdOrThrow(order.deliveryOrderId);
      if (ride.status !== OrderStatus.CANCELLED) {
        throw new ConflictException('A courier is already being searched for or assigned');
      }
    }
    const saved = await this.dispatchDelivery(store, order);
    return this.withDelivery(saved);
  }

  /** Sotuvchi: qaytarilgan tovar do'konga qaytib keldi (INCIDENT-POLICY §2; ovqatdagi bilan bir xil). */
  async confirmReturned(storeId: string, id: string) {
    const order = await this.findOrderEntity(storeId, id);
    assertVendorCanConfirmReturn(order, MarketOrderStatus.RETURNING);
    if (!this.orderReturns) throw new BadRequestException('Bu buyurtma qaytarilmayapti');
    const store = await this.storeRepo.findOneOrFail({ where: { id: storeId } });
    await this.orderReturns.confirmReturned(order.deliveryOrderId, { kind: 'vendor', userId: store.ownerUserId });
    return this.withDelivery(await this.findOrderEntity(storeId, id));
  }

  /**
   * Courier ride → market order. Only the ride currently linked to the order
   * counts; late events from a ride abandoned by a re-dispatch are ignored.
   */
  private async onDeliveryEvent(marketOrderId: string, event: DeliveryEvent): Promise<void> {
    const order = await this.orderRepo.findOne({ where: { id: marketOrderId } });
    if (!order || order.deliveryOrderId !== event.deliveryOrderId) return;

    // "Yetkazib bo'lmadi" → qaytarilmoqda; "qaytib keldi" → tushumsiz yopiladi,
    // tovar zaxiraga qaytadi (§2).
    if (event.kind === 'delivery_failed' || event.kind === 'returned') {
      const store = await this.storeRepo.findOneOrFail({ where: { id: order.storeId } });
      await handleVendorReturnEvent(
        {
          kind: 'market',
          order,
          ownerUserId: store.ownerUserId,
          repo: this.orderRepo,
          transactions: this.transactionRepo,
          inTransitStatus: MarketOrderStatus.SHIPPED,
          emit: (userId, name, payload) => this.realtimeGateway.emitToUser(userId, name, payload),
          push: (userIds, text, name, data) =>
            this.notificationsService?.notifyUserIds(userIds, text, name, data) ?? Promise.resolve(),
          audit: (entry) => this.auditLog?.record(entry) ?? Promise.resolve(),
          afterReturned: () => this.restoreStock(order, 'Yetkazib bo‘lmadi — qaytarildi'),
        },
        event,
      );
      return;
    }

    if (event.kind === 'delivered') {
      // Conditional write so a simultaneous manual "delivered" click and the
      // courier's completion cannot both settle the store.
      const result = await this.orderRepo.update(
        { id: order.id, status: MarketOrderStatus.SHIPPED },
        { status: MarketOrderStatus.DELIVERED },
      );
      if (!result.affected) return;

      const store = await this.storeRepo.findOneOrFail({ where: { id: order.storeId } });
      await this.settleDelivered(store, { ...order, status: MarketOrderStatus.DELIVERED });
      for (const userId of [order.customerId, store.ownerUserId]) {
        this.realtimeGateway.emitToUser(userId, 'market:order:status', {
          orderId: order.id,
          status: MarketOrderStatus.DELIVERED,
        });
      }
      return;
    }

    if (event.kind === 'cancelled') {
      if (order.status !== MarketOrderStatus.SHIPPED) return;
      const store = await this.storeRepo.findOne({ where: { id: order.storeId } });
      if (store) {
        this.realtimeGateway.emitToUser(store.ownerUserId, 'market:delivery:failed', {
          orderId: order.id,
        });
      }
      this.realtimeGateway.emitToUser(order.customerId, 'market:order:courier', {
        orderId: order.id,
        stage: 'searching_again',
      });
      return;
    }

    this.realtimeGateway.emitToUser(order.customerId, 'market:order:courier', {
      orderId: order.id,
      // Qayta biriktirish — mijoz uchun yangi kuryer qabul qildi.
      stage: event.kind === 'reassigned' ? 'accepted' : event.kind,
    });
  }

  /**
   * `paid` — ro'yxatda oldindan bitta so'rov bilan hisoblangan
   * (`paidCardOrderIds`); berilmasa shu buyurtma uchun tekshiriladi.
   */
  private async withDelivery(order: MarketOrder, paid?: boolean) {
    const base = { ...withCustomerFields(order), paymentPending: await this.paymentPendingOf(order, paid) };
    if (!order.deliveryOrderId) {
      return { ...base, delivery: null };
    }
    try {
      const deliveryOrder = await this.ordersService.findByIdOrThrow(order.deliveryOrderId);
      // Vendor panels read orderId/status/driverName/driverPhone; the customer
      // app also uses the car and the two points for its live courier map.
      return { ...base, delivery: courierTracking(deliveryOrder) };
    } catch (err) {
      // A genuine failure here (DB down, bad join) used to be indistinguishable
      // from "no courier assigned yet": both returned delivery: null, so the
      // vendor board showed a dispatched order as undispatched with nothing in
      // the logs. The fallback stays — an unavailable courier lookup must not
      // break the order list — but it is no longer silent.
      this.logger.error(
        `Failed to resolve delivery for market order ${order.id}: ${(err as Error).message}`,
      );
      return { ...base, delivery: null };
    }
  }

  /** `paymentPending` — kartali, bekor qilinmagan va to'lanmagan (§1). */
  private async paymentPendingOf(order: MarketOrder, paid?: boolean): Promise<boolean> {
    if (!isCardOrder(order) || order.status === MarketOrderStatus.CANCELLED) return false;
    return cardPaymentPending(order, paid ?? (await isVendorOrderPaid(this.transactionRepo, order)));
  }

  /** Bekor qilingan kartali buyurtmaning ochiq to'lovi yopiladi — xato so'rovni yiqitmaydi. */
  private async closeCardPayments(order: MarketOrder): Promise<void> {
    if (!isCardOrder(order)) return;
    try {
      await closePendingCardPayments(this.transactionRepo, order);
    } catch (err) {
      this.logger.error(`Karta to'lovi yopilmadi (market ${order.id}): ${(err as Error).message}`);
    }
  }

  // ---------- vendor: dashboard & reports ----------

  /**
   * Vendor dashboard (GET /market/vendor/dashboard, polled by web-market).
   *
   * This used to load the store's entire product catalogue and its entire order
   * history — with the `customer` relation joined on every row — only to derive
   * a handful of counters from them in JS. A vendor with a few thousand orders
   * turned each dashboard poll into a full read of both tables.
   *
   * The counters are now COUNT/SUM aggregates evaluated in Postgres against the
   * existing (store_id, created_at) / (store_id, status) indexes, and only the
   * rows actually rendered are materialised. The response shape is unchanged —
   * web-market's `DashboardData` reads every field below by name.
   */
  async getDashboard(storeId: string) {
    const store = await this.storeRepo.findOneOrFail({ where: { id: storeId } });

    const startOfToday = new Date();
    startOfToday.setHours(0, 0, 0, 0);

    const [
      todayAggregate,
      outOfStockCount,
      activeProductsCount,
      hiddenProductsCount,
      lowStock,
      recentOrders,
      bestSellerOrders,
    ] = await Promise.all([
      this.orderRepo
        .createQueryBuilder('o')
        .select('COUNT(o.id)', 'cnt')
        .addSelect('COALESCE(SUM(o.total_price), 0)', 'revenue')
        .where('o.store_id = :storeId', { storeId })
        .andWhere('o.created_at >= :since', { since: startOfToday })
        .getRawOne<{ cnt: string; revenue: string }>(),
      this.productRepo.count({ where: { storeId, stock: 0 } }),
      this.productRepo.count({ where: { storeId, status: ProductStatus.ACTIVE } }),
      this.productRepo.count({ where: { storeId, status: ProductStatus.HIDDEN } }),
      // Scarcest first, so the capped list is the part the vendor must act on.
      this.productRepo.find({
        where: { storeId, stock: Between(1, store.lowStockThreshold) },
        order: { stock: 'ASC' },
        take: LOW_STOCK_LIST_LIMIT,
      }),
      this.orderRepo.find({
        where: { storeId },
        relations: ['customer'],
        order: { createdAt: 'DESC' },
        take: RECENT_ORDERS_LIMIT,
      }),
      this.findOrdersForAggregation(storeId),
    ]);

    return {
      storeName: store.name,
      lowStockThreshold: store.lowStockThreshold,
      todayOrdersCount: parseInt(todayAggregate?.cnt ?? '0', 10) || 0,
      todayRevenue: parseFloat(todayAggregate?.revenue ?? '0') || 0,
      outOfStockCount,
      activeProductsCount,
      hiddenProductsCount,
      lowStock: lowStock.map((p) => ({ id: p.id, name: p.name, stock: p.stock, unit: p.unit })),
      recentOrders: recentOrders.map((o) => this.serializeOrder(o)),
      bestSellers: this.computeBestSellers(bestSellerOrders).slice(0, 5),
    };
  }

  /**
   * Loads the order rows the JSON-item aggregates (best sellers, category
   * breakdown, stock turnover) are computed from.
   *
   * `items` is a jsonb column, so those totals cannot be pushed into a plain
   * SUM the way revenue can. Instead of reading the whole order history, the
   * set is bounded twice: to a rolling ANALYTICS_WINDOW_DAYS window and to a
   * hard row cap. Note this narrows the figures from all-time to the window —
   * intentional, since "best seller" and "stock turnover" are only meaningful
   * against recent trade anyway, and the response shape is unaffected.
   */
  private findOrdersForAggregation(storeId: string): Promise<MarketOrder[]> {
    const since = new Date();
    since.setDate(since.getDate() - ANALYTICS_WINDOW_DAYS);

    return this.orderRepo.find({
      // Qaytarilgan/qaytarilayotgan buyurtma — sotilgan tovar emas (§2).
      where: {
        storeId,
        createdAt: MoreThanOrEqual(since),
        status: Not(In([MarketOrderStatus.RETURNING, MarketOrderStatus.RETURNED])),
      },
      order: { createdAt: 'DESC' },
      take: ANALYTICS_MAX_ORDERS,
    });
  }

  /**
   * Vendor reports (GET /market/vendor/reports).
   *
   * Previously read every order and every product the store has ever had. Both
   * reads are now bounded: orders to the analytics window (see
   * findOrdersForAggregation), products to the rows needed for the category
   * lookup and the stock-on-hand total, which is a single SUM.
   */
  async getReports(storeId: string) {
    const [orders, products, stockAggregate] = await Promise.all([
      this.findOrdersForAggregation(storeId),
      this.productRepo.find({ where: { storeId }, relations: ['category'], take: ANALYTICS_MAX_PRODUCTS }),
      this.productRepo
        .createQueryBuilder('p')
        .select('COALESCE(SUM(p.stock), 0)', 'stock')
        .where('p.store_id = :storeId', { storeId })
        .getRawOne<{ stock: string }>(),
    ]);

    const days = ['Ya', 'Du', 'Se', 'Ch', 'Pa', 'Ju', 'Sh'];
    const weeklyRevenue = Array.from({ length: 7 }, (_, i) => {
      const dayStart = new Date();
      dayStart.setHours(0, 0, 0, 0);
      dayStart.setDate(dayStart.getDate() - (6 - i));
      const dayEnd = new Date(dayStart);
      dayEnd.setDate(dayEnd.getDate() + 1);
      const total = orders
        .filter((o) => o.createdAt >= dayStart && o.createdAt < dayEnd)
        .reduce((sum, o) => sum + Number(o.totalPrice), 0);
      return { day: days[dayStart.getDay()], total };
    });

    const categoryTotals = new Map<string, number>();
    for (const order of orders) {
      for (const item of order.items) {
        const product = products.find((p) => p.id === item.productId);
        const categoryName = product?.category?.name ?? "Boshqa";
        categoryTotals.set(
          categoryName,
          (categoryTotals.get(categoryName) ?? 0) + item.qty * item.price,
        );
      }
    }
    const grandTotal = [...categoryTotals.values()].reduce((a, b) => a + b, 0) || 1;
    const categoryBreakdown = [...categoryTotals.entries()].map(([name, total]) => ({
      name,
      total,
      pct: Math.round((total / grandTotal) * 100),
    }));

    const totalUnitsSold = orders.reduce(
      (sum, o) => sum + o.items.reduce((s, i) => s + i.qty, 0),
      0,
    );
    const totalCurrentStock = parseInt(stockAggregate?.stock ?? '0', 10) || 0;
    const stockTurnover = totalCurrentStock > 0 ? totalUnitsSold / totalCurrentStock : 0;

    return {
      weeklyRevenue,
      categoryBreakdown,
      bestSellers: this.computeBestSellers(orders).slice(0, 5),
      stockTurnover: Math.round(stockTurnover * 10) / 10,
    };
  }

  private computeBestSellers(orders: MarketOrder[]) {
    const sold = new Map<string, { name: string; sold: number }>();
    for (const order of orders) {
      for (const item of order.items) {
        const entry = sold.get(item.productId) ?? { name: item.name, sold: 0 };
        entry.sold += item.qty;
        sold.set(item.productId, entry);
      }
    }
    return [...sold.values()].sort((a, b) => b.sold - a.sold);
  }

  private serializeOrder(order: MarketOrder) {
    return {
      id: order.id,
      customer: [order.customer?.firstName, order.customer?.lastName]
        .filter(Boolean)
        .join(' ')
        .trim() || order.customerPhone || 'Mijoz',
      status: order.status,
      itemsCount: order.items.reduce((sum, i) => sum + i.qty, 0),
      totalPrice: Number(order.totalPrice),
      createdAt: order.createdAt,
    };
  }

  // ---------- storefront (customer) ----------

  /** Har do'konga `activePromotion` (eng kattasi) yoki null (spec §4). */
  async listActiveStores() {
    const [stores, promotions] = await Promise.all([
      this.storeRepo.find({ where: { status: StoreStatus.ACTIVE }, order: { name: 'ASC' } }),
      this.promotionsService
        ? this.promotionsService.activeByVendor(PromotionVendorType.STORE)
        : Promise.resolve(new Map<string, Promotion[]>()),
    ]);
    return stores.map((store) => ({
      ...toPublicStore(store),
      activePromotion: strongestPromotion(promotions.get(store.id) ?? []),
    }));
  }

  /**
   * Bosh sahifadagi "Trenddagi mahsulotlar" lentasi (tartib — `market-trending.ts`).
   * Narx vitrinadagi kabi aksiya bilan; har mahsulotda do'koni (faqat id va
   * nom): ilova savat qaysi do'konga tegishli ekanini shundan biladi.
   * `limit + 1` so'raladi — ortiqchasi bo'lsa `hasMore`.
   */
  async listTrendingProducts(page = 1, limit = TRENDING_DEFAULT_LIMIT) {
    const { safePage, safeLimit } = productPaging(page, limit);
    const ids = await trendingProductIds(
      (sql, params) => this.productRepo.query(sql, params),
      safeLimit + 1,
      (safePage - 1) * safeLimit,
    );
    return this.productCardPage(ids, safePage, safeLimit);
  }

  /**
   * Market sahifasidagi qidiruv — BARCHA ochiq do'konlar bo'yicha
   * (`market-product-search.ts`). Natija lenta bilan bir xil shaklda: har
   * mahsulotda do'koni, savat shu orqali to'g'ri do'konga bog'lanadi.
   */
  async searchProducts(rawQuery: string | undefined, page = 1, limit = TRENDING_DEFAULT_LIMIT) {
    const { safePage, safeLimit } = productPaging(page, limit);
    const q = normalizeProductQuery(rawQuery);
    if (!q) return { items: [], page: safePage, limit: safeLimit, hasMore: false };
    const ids = await searchProductIds(
      (sql, params) => this.productRepo.query(sql, params),
      q,
      safeLimit + 1,
      (safePage - 1) * safeLimit,
    );
    return this.productCardPage(ids, safePage, safeLimit);
  }

  /**
   * Tartiblangan `ids` (`limit + 1` ta so'ralgan) → mahsulot kartochkalari:
   * vitrinadagi aksiya narxi va do'koni (faqat id va nom). Ortiqchasi
   * bo'lsa `hasMore`.
   */
  private async productCardPage(ids: string[], page: number, limit: number) {
    const pageIds = ids.slice(0, limit);
    if (pageIds.length === 0) return { items: [], page, limit, hasMore: false };

    const [products, promotions] = await Promise.all([
      this.productRepo.find({ where: { id: In(pageIds) }, relations: { store: true } }),
      this.promotionsService
        ? this.promotionsService.activeByVendor(PromotionVendorType.STORE)
        : Promise.resolve(new Map<string, Promotion[]>()),
    ]);
    const byId = new Map(products.map((product) => [product.id, product]));
    const items = pageIds
      .map((id) => byId.get(id))
      .filter((product): product is Product => product !== undefined)
      .map(({ store, ...product }) => ({
        ...this.withProductPricing(product as Product, promotions.get(product.storeId) ?? []),
        store: { id: store?.id ?? product.storeId, name: store?.name ?? '' },
      }));
    return { items, page, limit, hasMore: ids.length > limit };
  }

  async getStoreDetail(storeId: string) {
    const store = await this.storeRepo.findOne({ where: { id: storeId } });
    if (!store) {
      throw new NotFoundException('Store not found');
    }
    const [categories, products, promotions] = await Promise.all([
      this.categoryRepo.find({ where: { storeId, isActive: true }, order: { sortOrder: 'ASC' } }),
      this.productRepo.find({ where: { storeId, status: ProductStatus.ACTIVE } }),
      this.activePromotions(storeId),
    ]);
    return {
      store: { ...toPublicStore(store), promotions, activePromotion: strongestPromotion(promotions) },
      categories,
      products: products.map((product) => this.withProductPricing(product, promotions)),
      promotions,
    };
  }

  /**
   * Narx serverda (spec §2, §4): avval aksiya (sotuvchi hisobidan, qatorga
   * `price = finalPrice`, `unitPrice`, `discountAmount`), keyin promokod
   * (platforma hisobidan, `promoDiscount`, `totalPrice` ga kirmaydi).
   */
  async createOrder(customerId: string, customerPhone: string | null, dto: CreateMarketOrderDto) {
    const store = await this.storeRepo.findOne({ where: { id: dto.storeId } });
    if (!store) {
      throw new NotFoundException('Store not found');
    }

    const productIds = dto.items.map((i) => i.productId);
    const products = await this.productRepo.find({ where: { storeId: store.id } });
    const byId = new Map(products.map((p) => [p.id, p]));

    const lines = dto.items.map((input) => {
      const product = byId.get(input.productId);
      if (!product || !productIds.includes(product.id)) {
        throw new NotFoundException(`Product ${input.productId} not found in this store`);
      }
      if (product.status !== ProductStatus.ACTIVE) {
        throw new ConflictException(`"${product.name}" is not available`);
      }
      if (product.stock < input.qty) {
        throw new ConflictException(`Not enough stock for "${product.name}"`);
      }
      return { product, qty: input.qty };
    });

    const priced = priceOrderLines(
      lines.map(({ product, qty }) => ({
        item: { id: product.id, categoryId: product.categoryId, price: Number(product.price) },
        qty,
      })),
      await this.activePromotions(store.id),
    );
    const items = lines.map(({ product, qty }, index) => ({
      productId: product.id,
      name: product.name,
      qty,
      // Undiriladigan narx — komissiya, kuryer to'lovi va fiskal chek shundan.
      price: priced.lines[index].finalPrice,
      unitPrice: priced.lines[index].unitPrice,
      discountAmount: priced.lines[index].discountPerUnit,
      packed: false,
    }));

    // The delivery fee is part of what the customer owes, so it belongs in
    // the recorded total. It used to exist only as a client-side constant in
    // the app, which meant the checkout screen showed one figure and the
    // order row, the vendor board and the receipt all showed a smaller one.
    //
    // Bepul yetkazish (docs/specs/food-market-ux-v5.md §7): chegara aksiyadan
    // KEYINGI, promokoddan OLDINGI tovar summasiga qaraydi. Qo'llangan haq
    // `totalPrice` ga kiradi — kuryer safari, chek va JSON'dagi `deliveryFee`
    // shundan (`checkoutDeliveryFee`) olinadi, ya'ni bepulda hammasi 0.
    const itemsTotal = priced.itemsTotal;
    const deliveryFee = appliedDeliveryFee(await this.settingsService.getDeliveryPricing(), itemsTotal);
    const totalPrice = itemsTotal + deliveryFee;

    // Naqd chegarasi ZAXIRAGA TEGISHDAN OLDIN: rad etilgan buyurtma
    // mahsulotni band qilib qo'ymasin. Faqat platforma kuryeri uchun — u
    // tovarni do'kondan o'z pulidan oladi (`delivery/vendor-cash.ts`);
    // do'konning o'z kuryeri pulni do'kon nomidan oladi.
    // Karta provayderi sozlanmagan bo'lsa kartali buyurtma ham rad
    // (INCIDENT-POLICY §1).
    const deliveryMode = dto.deliveryMode ?? MarketOrderDeliveryMode.PLATFORM;
    // Qarz va rad etishlar darvozasi (INCIDENT-POLICY §2).
    await assertCustomerMayCheckout(
      { query: (sql, params) => this.orderRepo.query(sql, params), transactions: this.transactionRepo },
      {
        customerId,
        isCash: (dto.paymentMethod ?? MarketPaymentMethod.CASH) === MarketPaymentMethod.CASH,
        settings: await this.settingsService.getDeliveryIncidentSettings(),
      },
    );
    assertCheckoutPaymentAllowed({
      isCash: (dto.paymentMethod ?? MarketPaymentMethod.CASH) === MarketPaymentMethod.CASH,
      totalPrice,
      cashLimit: await this.settingsService.getMaxCashVendorOrder(),
      cashLimitApplies: deliveryMode === MarketOrderDeliveryMode.PLATFORM,
      cardAvailable: this.settingsService.cardPaymentsAvailable(),
    });

    // Promokod ham zaxiraga tegishdan oldin: yaroqsiz kod hech narsani band qilmaydi.
    const promo = await this.resolvePromo(customerId, dto.promoCode, itemsTotal);
    const orderId = randomUUID();
    if (promo) {
      await this.requirePromoCodes().claimForVendorOrder(promo.promoCodeId, customerId, { kind: 'market', id: orderId });
    }

    let order: MarketOrder;
    try {
      for (const item of items) {
        const product = byId.get(item.productId);
        if (!product) continue;
        await this.recordStockChange(store.id, product, product.stock - item.qty, `Buyurtma`);
      }
      order = await this.orderRepo.save(
        this.orderRepo.create({
          id: orderId,
          storeId: store.id,
          customerId,
          items,
          totalPrice,
          deliveryAddress: dto.deliveryAddress,
          deliveryLat: dto.deliveryLat,
          deliveryLng: dto.deliveryLng,
          deliveryMode,
          paymentMethod: dto.paymentMethod ?? MarketPaymentMethod.CASH,
          customerPhone,
          note: dto.note ?? null,
          status: MarketOrderStatus.NEW,
          promoCodeId: promo?.promoCodeId ?? null,
          promoCode: promo?.code ?? null,
          promoDiscount: promo?.discount ?? 0,
          promotionDiscount: priced.promotionDiscount,
          addressDetails: normalizeAddressDetails(dto.addressDetails),
          cancelledBy: null,
          cancelReason: null,
          cancelledAt: null,
        }),
      );
    } catch (err) {
      if (promo) {
        await this.requirePromoCodes().releaseForVendorOrder(promo.promoCodeId, customerId, { kind: 'market', id: orderId });
      }
      throw err;
    }

    this.realtimeGateway.emitToUser(store.ownerUserId, 'market:order:created', {
      orderId: order.id,
      storeId: store.id,
    });

    // Yangi buyurtmaning to'lovi hali boshlanmagan.
    return { ...withCustomerFields(order), paymentPending: isCardOrder(order) };
  }

  private requirePromoCodes(): PromoCodesService {
    if (!this.promoCodesService) {
      throw new BadRequestException('Promo code not found');
    }
    return this.promoCodesService;
  }

  /** Promokod — tovar summasiga (aksiyadan keyin, yetkazishsiz); chegirma tovar summasidan oshmaydi. */
  private async resolvePromo(
    customerId: string,
    code: string | undefined,
    itemsTotal: number,
  ): Promise<{ promoCodeId: string; code: string; discount: number } | null> {
    const trimmed = code?.trim();
    if (!trimmed) return null;
    const result = await this.requirePromoCodes().validate(trimmed, customerId, itemsTotal, {
      serviceType: ServiceType.MARKET,
    });
    return {
      promoCodeId: result.promoCodeId,
      code: trimmed.toUpperCase(),
      discount: Math.min(itemsTotal, Math.max(0, Math.round(result.discountAmount))),
    };
  }

  private async releasePromo(order: Pick<MarketOrder, 'id' | 'promoCodeId' | 'customerId'>): Promise<void> {
    if (!order.promoCodeId || !this.promoCodesService) return;
    try {
      await this.promoCodesService.releaseForVendorOrder(order.promoCodeId, order.customerId, {
        kind: 'market',
        id: order.id,
      });
    } catch (err) {
      this.logger.error(`Promokod bo'shatilmadi (market ${order.id}): ${(err as Error).message}`);
    }
  }

  /**
   * Mijoz bekor qilishi (spec §1): faqat do'kon QABUL QILMAGAN (`new`)
   * buyurtma. Shartli yozuv; zaxira qaytariladi, promokod bo'shatiladi.
   */
  async cancelByCustomer(customerId: string, id: string, reason?: string) {
    const order = await this.orderRepo.findOne({ where: { id, customerId } });
    if (!order) {
      throw new NotFoundException('Order not found');
    }
    if (!customerCanCancel(order)) {
      throw cancelNotAllowed('market');
    }
    const changes = {
      status: MarketOrderStatus.CANCELLED,
      cancelledBy: 'customer' as const,
      cancelReason: cleanCancelReason(reason),
      cancelledAt: new Date(),
    };
    const result = await this.orderRepo.update({ id, customerId, status: MarketOrderStatus.NEW }, changes);
    if (!result.affected) {
      throw cancelNotAllowed('market');
    }
    const saved: MarketOrder = { ...order, ...changes };
    await this.restoreStock(saved);
    await this.releasePromo(saved);
    await this.closeCardPayments(saved);

    const store = await this.storeRepo.findOne({ where: { id: order.storeId } });
    if (store) {
      this.realtimeGateway.emitToUser(store.ownerUserId, 'market:order:cancelled', {
        orderId: saved.id,
        cancelledBy: 'customer',
        cancelReason: saved.cancelReason,
      });
      await this.pushVendorCancelled(store.ownerUserId, saved);
    }
    this.realtimeGateway.emitToUser(customerId, 'market:order:status', {
      orderId: saved.id,
      status: saved.status,
    });
    return this.withDelivery(saved);
  }

  private async restoreStock(order: MarketOrder, reason = 'Mijoz bekor qildi'): Promise<void> {
    for (const item of order.items) {
      try {
        const product = await this.productRepo.findOne({ where: { id: item.productId, storeId: order.storeId } });
        if (!product) continue;
        await this.recordStockChange(order.storeId, product, product.stock + item.qty, reason);
      } catch (err) {
        this.logger.error(`Zaxira qaytarilmadi (market ${order.id}, ${item.productId}): ${(err as Error).message}`);
      }
    }
  }

  // ---------- to'lanmagan kartali buyurtma muddati (INCIDENT-POLICY §1) ----------

  @Cron(CronExpression.EVERY_MINUTE, { name: 'market-unpaid-card-orders' })
  async handleUnpaidCardOrdersTick(): Promise<void> {
    // Ushlanmagan xato scheduler'ni jim qoldirishi mumkin.
    try {
      await this.expireUnpaidCardOrders();
    } catch (err) {
      this.logger.error(`To'lanmagan kartali market buyurtmalarini bekor qilish yiqildi: ${err}`);
    }
  }

  /**
   * `cardPaymentTimeoutMinutes` ichida to'lanmagan kartali (`new`)
   * buyurtmalarni bekor qiladi: ochiq to'lov yopiladi, zaxira qaytadi,
   * promokod bo'shaydi, mijozga push. Bir nechta instansda xavfsiz —
   * bekor qilish shartli UPDATE (`status = 'new'`). Qaytaradi: bekor
   * qilinganlar soni.
   */
  async expireUnpaidCardOrders(now: Date = new Date()): Promise<number> {
    const minutes = await this.settingsService.getCardPaymentTimeoutMinutes();
    const cutoff = new Date(now.getTime() - minutes * 60_000);
    const candidates = await this.orderRepo.find({
      where: {
        status: MarketOrderStatus.NEW,
        paymentMethod: MarketPaymentMethod.CARD,
        createdAt: LessThan(cutoff),
        id: Raw(notPaidByCardSql),
      },
      order: { createdAt: 'ASC' },
      take: UNPAID_CARD_EXPIRY_BATCH,
    });
    let cancelled = 0;
    for (const order of candidates) {
      try {
        if (await this.expireUnpaidCardOrder(order, minutes, now)) cancelled += 1;
      } catch (err) {
        this.logger.error(`To'lanmagan market buyurtmasi bekor qilinmadi (${order.id}): ${(err as Error).message}`);
      }
    }
    return cancelled;
  }

  private async expireUnpaidCardOrder(order: MarketOrder, minutes: number, now: Date): Promise<boolean> {
    // Avval ochiq to'lov yopiladi — shundan keyin kelgan callback pulni
    // bekor qilingan buyurtmaga tushira olmaydi; keyin to'langanmi qayta
    // tekshiriladi (shu orada to'lagan mijozning buyurtmasi qoladi).
    await closePendingCardPayments(this.transactionRepo, order);
    if (await isVendorOrderPaid(this.transactionRepo, order)) return false;

    const changes = {
      status: MarketOrderStatus.CANCELLED,
      cancelledBy: 'system' as const,
      cancelReason: CARD_PAYMENT_EXPIRED_REASON,
      cancelledAt: now,
    };
    const result = await this.orderRepo.update({ id: order.id, status: MarketOrderStatus.NEW }, changes);
    if (!result.affected) return false;
    const saved: MarketOrder = { ...order, ...changes };
    await this.restoreStock(saved, "Karta to'lovi muddati o'tdi");
    await this.releasePromo(saved);

    this.realtimeGateway.emitToUser(saved.customerId, 'market:order:status', {
      orderId: saved.id,
      status: saved.status,
      reason: saved.cancelReason,
    });
    const store = await this.storeRepo.findOne({ where: { id: order.storeId } });
    if (store) {
      this.realtimeGateway.emitToUser(store.ownerUserId, 'market:order:cancelled', {
        orderId: saved.id,
        cancelledBy: 'system',
        cancelReason: saved.cancelReason,
      });
    }
    try {
      await this.notificationsService?.notifyUserIds(
        [saved.customerId],
        (language) => unpaidCardOrderCancelledText(minutes, language),
        'market_order_payment_expired',
        { orderId: saved.id },
      );
    } catch (err) {
      this.logger.warn(`To'lov muddati push'i yuborilmadi (market ${saved.id}): ${(err as Error).message}`);
    }
    return true;
  }

  private async pushVendorCancelled(ownerUserId: string, order: MarketOrder): Promise<void> {
    if (!this.notificationsService) return;
    try {
      const owner = await this.usersService.findById(ownerUserId);
      if (owner) {
        await this.notificationsService.notifyVendorOrderCancelled(owner, 'market', order.id, order.cancelReason);
      }
    } catch (err) {
      this.logger.warn(`Bekor qilish push'i yuborilmadi (market ${order.id}): ${(err as Error).message}`);
    }
  }

  /**
   * A customer's own market order history (GET /market/orders).
   *
   * Was an unbounded read of every order the customer ever placed, each one then
   * fanned out into a `withDelivery` lookup — so the number of queries grew with
   * the history too.
   *
   * The response stays a bare array: the Flutter client hits `/market/orders`
   * and decodes a list, so an envelope would break it. Pagination is therefore
   * opt-in via query parameters, and a caller that sends none keeps the previous
   * behaviour for any realistic history (newest CUSTOMER_ORDERS_DEFAULT_LIMIT).
   */
  async listCustomerOrders(customerId: string, page = 1, limit = CUSTOMER_ORDERS_DEFAULT_LIMIT) {
    const safePage = Number.isFinite(page) && page >= 1 ? Math.floor(page) : 1;
    const safeLimit = clampPageSize(limit, CUSTOMER_ORDERS_DEFAULT_LIMIT, CUSTOMER_ORDERS_MAX_LIMIT);

    const orders = await this.orderRepo.find({
      where: { customerId },
      order: { createdAt: 'DESC' },
      skip: (safePage - 1) * safeLimit,
      take: safeLimit,
    });
    const paid = await paidCardOrderIds(this.transactionRepo, orders);
    return Promise.all(orders.map((o) => this.withDelivery(o, paid.has(o.id))));
  }

  async getCustomerOrder(customerId: string, id: string) {
    const order = await this.orderRepo.findOne({ where: { id, customerId } });
    if (!order) {
      throw new NotFoundException('Order not found');
    }
    const [shown] = await this.withHandoverCodes([await this.withDelivery(order)]);
    return shown;
  }

  // ---------- admin ----------

  adminListStores(): Promise<Store[]> {
    return this.storeRepo.find({ relations: ['owner'], order: { createdAt: 'DESC' } });
  }

  async adminCreateStore(dto: CreateStoreAdminDto): Promise<Store> {
    const owner = await this.usersService.createWithRole(
      dto.phone,
      UserRole.MARKET,
      dto.firstName,
      dto.lastName,
    );
    return this.storeRepo.save(
      this.storeRepo.create({
        ownerUserId: owner.id,
        name: dto.storeName,
        phone: dto.storePhone ?? dto.phone,
        address: dto.storeAddress ?? null,
        lat: dto.lat ?? null,
        lng: dto.lng ?? null,
        status: StoreStatus.ACTIVE,
      }),
    );
  }

  async adminSetStoreStatus(id: string, status: StoreStatus): Promise<Store> {
    const store = await this.storeRepo.findOne({ where: { id } });
    if (!store) {
      throw new NotFoundException('Store not found');
    }
    store.status = status;
    return this.storeRepo.save(store);
  }

  // Content moderation — an admin reviewing products across every store, not
  // scoped to a single vendor's own catalog (see listProducts for that).
  async adminListProducts(
    query: CatalogModerationQueryDto,
  ): Promise<{ products: Product[]; total: number; page: number; limit: number }> {
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const qb = this.productRepo
      .createQueryBuilder('product')
      .leftJoinAndSelect('product.store', 'store')
      .orderBy('product.createdAt', 'DESC')
      .skip((page - 1) * limit)
      .take(limit);
    const search = query.search?.trim();
    if (search) {
      qb.where('(product.name ILIKE :q OR store.name ILIKE :q)', { q: likePattern(search) });
    }
    const [products, total] = await qb.getManyAndCount();
    return { products, total, page, limit };
  }

  /** O'chirilgan mahsulotning rasm kaliti — chaqiruvchi faylni tozalaydi. */
  /** Moderatsiya: vendor bilan bir xil qoida — tarixi bo'lsa yashiriladi. */
  async adminDeleteProduct(id: string): Promise<ProductRemoval> {
    const product = await this.productRepo.findOne({ where: { id } });
    if (!product) {
      throw new NotFoundException('Product not found');
    }
    return this.removeOrHideProduct(product);
  }
}
