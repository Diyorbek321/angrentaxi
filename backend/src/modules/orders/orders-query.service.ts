// Read side of the orders module: single-order lookups (including the
// ownership-checked variant used by the public GET /orders/:id endpoint),
// paginated history/listing queries, the dispatcher board feed, and the
// dispatch-override audit list. Also owns attachDisplayFields, the response
// enrichment every read path shares — which is why the write-side services
// (creation, lifecycle, completion, dispatch) depend on this service for their
// own findByIdOrThrow calls rather than duplicating it.
import { HANDOVER_CODE_SERVICE_TYPES } from '../delivery/delivery-return';
import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  Logger,
  NotFoundException,
  Optional,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, In } from 'typeorm';
import { Order, OrderStatus } from '../../database/entities/order.entity';
import { DispatchOverride } from '../../database/entities/dispatch-override.entity';
import { UserRole } from '../../database/entities/user.entity';
import { DriversService } from '../drivers/drivers.service';
import { CourierTransport, effectiveTransport } from '../drivers/courier-transport';
import { CourierTransportSpeeds, DEFAULT_COURIER_SPEEDS, courierSpeedKmh } from '../drivers/courier-eta';
import { SettingsService, courierSpeedsOf } from '../settings/settings.service';
import {
  IntercityContactTrip,
  redactUnrevealedDriverPhone,
} from '../intercity/intercity-contact-redaction';
import { IntercityTripStatus } from '../../database/entities/intercity-trip.entity';
import { PaginatedOrders } from './orders.types';
import { Trip } from '../../database/entities/trip.entity';
import { SCHEDULED_LIST_LIMIT } from './scheduled-orders.constants';
import { waitingSettingsOf, waitingStartOf } from '../tariffs/waiting-charge';

// Upper bound on the dispatcher board feed (see getActiveOrders). Sized well
// above any realistic number of simultaneously in-flight orders for a single
// city, so it acts as a runaway guard rather than as pagination.
const ACTIVE_ORDERS_LIMIT = 200;

const ORDER_STATUS_VALUES: readonly string[] = Object.values(OrderStatus);

function isOrderStatus(value: string): value is OrderStatus {
  return ORDER_STATUS_VALUES.includes(value);
}

@Injectable()
export class OrdersQueryService {
  private readonly logger = new Logger(OrdersQueryService.name);

  constructor(
    @InjectRepository(Order)
    private readonly orderRepository: Repository<Order>,
    @InjectRepository(DispatchOverride)
    private readonly dispatchOverrideRepository: Repository<DispatchOverride>,
    @InjectRepository(Trip)
    private readonly tripRepository: Repository<Trip>,
    private readonly driversService: DriversService,
    // Ixtiyoriy — `SettingsService` siz yig'iladigan spec'lar uchun; unda
    // standart tezliklar (`courier-eta.ts`).
    @Optional() private readonly settingsService?: SettingsService,
  ) {}

  async getPassengerHistory(
    passengerId: string,
    page: number = 1,
    limit: number = 20,
  ): Promise<PaginatedOrders> {
    const [orders, total] = await this.orderRepository.findAndCount({
      where: { passengerId },
      order: { createdAt: 'DESC' },
      skip: (page - 1) * limit,
      take: limit,
      relations: ['passenger', 'driver', 'tariff'],
    });

    const shown = await this.redactIntercityContacts(await this.attachDisplayFields(orders));
    return { orders: shown, total, page, limit };
  }

  async getDriverHistory(
    driverId: string,
    page: number = 1,
    limit: number = 20,
  ): Promise<PaginatedOrders> {
    const [orders, total] = await this.orderRepository.findAndCount({
      where: { driverId },
      order: { createdAt: 'DESC' },
      skip: (page - 1) * limit,
      take: limit,
      relations: ['passenger', 'driver', 'tariff'],
    });

    return { orders: await this.attachDisplayFields(orders), total, page, limit };
  }

  /**
   * Dispatcher board feed (GET /orders/active, polled by web-manager).
   *
   * Hard-capped: this used to be an unbounded `find()` that loaded every
   * in-flight order plus three eagerly joined relations on every poll. The
   * board only ever renders a screenful, so ACTIVE_ORDERS_LIMIT newest
   * orders is plenty; without the cap a matching backlog (many orders stuck
   * in SEARCHING) turns a routine poll into a full table read.
   *
   * The response shape stays a bare `Order[]` because web-manager's
   * `getActiveOrders()` in web-manager/src/lib/api.ts unwraps
   * `ApiResponse<Order[]>` directly — wrapping it in a
   * `{ orders, truncated }` envelope would break the panel. Truncation is
   * therefore signalled out-of-band, as a server-side warning log: if it
   * ever fires in production it means dispatch is genuinely backlogged, and
   * the board needs real pagination rather than a bigger cap.
   */
  async getActiveOrders(): Promise<Order[]> {
    const orders = await this.orderRepository.find({
      where: [
        { status: OrderStatus.SEARCHING },
        { status: OrderStatus.ACCEPTED },
        { status: OrderStatus.ARRIVED },
        { status: OrderStatus.IN_PROGRESS },
      ],
      order: { createdAt: 'DESC' },
      take: ACTIVE_ORDERS_LIMIT,
      relations: ['passenger', 'driver', 'tariff'],
    });

    if (orders.length === ACTIVE_ORDERS_LIMIT) {
      this.logger.warn(
        `Active orders hit the ${ACTIVE_ORDERS_LIMIT}-row dispatcher cap; ` +
          'older in-flight orders are not being shown on the board.',
      );
    }

    return this.attachDisplayFields(orders);
  }

  /**
   * Yo'lovchining kelgusi rejalashtirilgan safarlari (`GET /orders/scheduled`).
   *
   * ⚠️ `getActiveOrders` ATAYLAB o'zgarmadi — rejalashtirilgan buyurtma
   * dispetcher taxtasida ko'rinmaydi. Taxta 200 qator bilan cheklangan va
   * faqat JONLI safarlar uchun; kelasi haftagacha bo'lgan rejalar uni
   * bosib ketardi.
   *
   * ⚠️ `attachDisplayFields` MAJBURIY: `pickupLocation` ORM orqali opaque
   * PostGIS geometry bo'lib qaytadi, mobil `Order.fromJson` esa
   * `json['pickup']` ni kutadi — usiz ro'yxat ekranida null exception.
   */
  async getScheduledOrders(passengerId: string): Promise<Order[]> {
    const orders = await this.orderRepository.find({
      where: { passengerId, status: OrderStatus.SCHEDULED },
      // Eng yaqin reja birinchi — ro'yxatning tabiiy o'qilish tartibi.
      order: { scheduledAt: 'ASC' },
      take: SCHEDULED_LIST_LIMIT,
      relations: ['passenger', 'driver', 'tariff'],
    });

    return this.redactIntercityContacts(await this.attachDisplayFields(orders));
  }

  async findByIdOrThrow(id: string): Promise<Order> {
    const order = await this.orderRepository.findOne({
      where: { id },
      relations: ['passenger', 'driver', 'tariff'],
    });

    if (!order) {
      throw new NotFoundException(`Order ${id} not found`);
    }

    const [enriched] = await this.attachDisplayFields([order]);
    return enriched;
  }

  /**
   * Ownership-checked variant of {@link findByIdOrThrow} for the public
   * `GET /orders/:id` endpoint.
   *
   * `findByIdOrThrow` eagerly loads the `passenger`, `driver` and `tariff`
   * relations (names, phone numbers, addresses) and is used from many
   * internal call sites, so it must stay permissive. This wrapper adds the
   * access rule for externally reachable reads: only the order's passenger,
   * the assigned driver, or a manager/admin may read an order.
   *
   * Note: `order.driverId` references `User.id` (the `driver` relation is a
   * `@ManyToOne(() => User)`), not `Driver.id`, so comparing it against the
   * authenticated user's id is correct.
   */
  async findByIdForUser(
    id: string,
    user: { id: string; role: UserRole },
  ): Promise<Order> {
    const order = await this.findByIdOrThrow(id);

    const isPassenger = order.passengerId === user.id;
    const isAssignedDriver = order.driverId !== null && order.driverId === user.id;
    const isStaff = user.role === UserRole.MANAGER || user.role === UserRole.ADMIN;

    if (!isPassenger && !isAssignedDriver && !isStaff) {
      throw new ForbiddenException('You are not authorized to view this order');
    }

    // Shaharlararo: yo'lovchiga haydovchi telefoni faqat jo'nashga yaqin
    // ochiladi (haydovchi va menejer o'zgarishsiz ko'radi).
    if (isPassenger && !isStaff && order.intercityTripId) {
      const [shown] = await this.redactIntercityContacts([order]);
      return this.withDeliveryPinIfSender(shown, isPassenger, id);
    }

    return this.withDeliveryPinIfSender(order, isPassenger, id);
  }

  // Topshirish kodi — faqat yuboruvchi/mijozga (posilka: qabul qiluvchiga
  // aytadi; ovqat/market: mijozning o'zi kuryerga aytadi, INCIDENT-POLICY §2).
  // Haydovchi uni HECH QACHON ko'rmasligi kerak: aks holda tekshiruv ma'nosiz bo'lardi.
  private async withDeliveryPinIfSender(order: Order, isPassenger: boolean, id: string): Promise<Order> {
    if (isPassenger && HANDOVER_CODE_SERVICE_TYPES.includes(order.serviceType)) {
      const [row] = (await this.orderRepository.query(
        'SELECT delivery_pin FROM orders WHERE id = $1',
        [id],
      )) as Array<{ delivery_pin: string | null }>;
      return { ...order, deliveryPin: row?.delivery_pin ?? null };
    }
    return order;
  }

  /**
   * Yo'lovchiga qaytadigan ro'yxatlarda shaharlararo bandlarning haydovchi
   * telefonini yashiradi (`redactUnrevealedDriverPhone`). Bandsiz sahifada
   * bazaga murojaat yo'q; aks holda bitta `ANY` so'rovi.
   */
  private async redactIntercityContacts(orders: Order[], now: Date = new Date()): Promise<Order[]> {
    const tripIds = [...new Set(orders.map((o) => o.intercityTripId).filter((id): id is string => !!id))];
    if (tripIds.length === 0) return orders;
    const rows = (await this.orderRepository.query(
      `SELECT "id", "status", "departure_at" FROM "intercity_trips" WHERE "id" = ANY($1)`,
      [tripIds],
    )) as Array<{ id: string; status: IntercityTripStatus; departure_at: Date | string }>;
    const tripsById = new Map<string, IntercityContactTrip>(
      rows.map((row) => [row.id, { status: row.status, departureAt: new Date(row.departure_at) }]),
    );
    return orders.map((order) =>
      redactUnrevealedDriverPhone(order, order.intercityTripId ? tripsById.get(order.intercityTripId) : undefined, now),
    );
  }

  /**
   * Admin/manager order list.
   *
   * `status` is validated rather than blind-cast: it arrives as a raw query
   * string, and while TypeORM parameterises it (so there is no injection), an
   * unrecognised value used to be cast to `OrderStatus` and quietly matched
   * nothing — the panel showed "no orders" for what was really a bad filter.
   * ListOrdersQueryDto rejects it at the HTTP boundary; this check covers the
   * service's other (internal) callers.
   */
  async getAllOrders(
    page: number = 1,
    limit: number = 20,
    status?: string,
  ): Promise<PaginatedOrders> {
    if (status !== undefined && !isOrderStatus(status)) {
      throw new BadRequestException(
        `Invalid order status "${status}". Must be one of: ${Object.values(OrderStatus).join(', ')}`,
      );
    }

    const where = status ? { status: status } : {};
    const [orders, total] = await this.orderRepository.findAndCount({
      where,
      order: { createdAt: 'DESC' },
      skip: (page - 1) * limit,
      take: limit,
      relations: ['passenger', 'driver', 'tariff'],
    });
    return { orders: await this.attachDisplayFields(orders), total, page, limit };
  }

  // Dispatcher "Exceptions" worklist — orders MatchingService gave up on
  // (see MatchingService.handleNoDriversFound, which cancels with this exact
  // reason string once the 60s search deadline passes with no acceptance).
  // Read-only: a cancelled order isn't in reassignableStatuses, so the
  // remedy is a fresh manual order (Manual Order Creation), not a reassign.
  async getNoDriversFoundExceptions(
    page: number = 1,
    limit: number = 20,
  ): Promise<PaginatedOrders> {
    const [orders, total] = await this.orderRepository.findAndCount({
      where: { status: OrderStatus.CANCELLED, cancelReason: 'No drivers available' },
      order: { createdAt: 'DESC' },
      skip: (page - 1) * limit,
      take: limit,
      relations: ['passenger', 'driver', 'tariff'],
    });
    return { orders: await this.attachDisplayFields(orders), total, page, limit };
  }

  async getDispatchOverrides(
    page: number = 1,
    limit: number = 20,
  ): Promise<{ overrides: DispatchOverride[]; total: number; page: number; limit: number }> {
    const [overrides, total] = await this.dispatchOverrideRepository.findAndCount({
      order: { createdAt: 'DESC' },
      skip: (page - 1) * limit,
      take: limit,
    });
    return { overrides, total, page, limit };
  }

  /** Kuryer tezliklari (migr 061); o'qib bo'lmasa — standart (javob yiqilmasin). */
  private async courierSpeeds(): Promise<CourierTransportSpeeds> {
    try {
      const settings = await this.settingsService?.getCourierSettings();
      return settings ? courierSpeedsOf(settings) : DEFAULT_COURIER_SPEEDS;
    } catch {
      return DEFAULT_COURIER_SPEEDS;
    }
  }

  // The `passenger`/`driver` relations only carry raw User columns (firstName/
  // lastName, no car info or rating — that lives on the separate Driver profile
  // table). The web panels expect a flattened `name` plus the driver's car/rating,
  // so we merge that in here rather than pushing this shape decision into every caller.
  // Also attaches `pickup`/`dropoff` as {address, lat, lng} — the raw pickupLocation/
  // dropoffLocation columns are opaque PostGIS geometry values when read through the
  // ORM (not plain lat/lng), so mobile clients need this extracted for them here.
  private async attachDisplayFields(orders: Order[]): Promise<Order[]> {
    const driverUserIds = [...new Set(orders.map((o) => o.driverId).filter((id): id is string => !!id))];

    const driverProfiles = await Promise.all(
      driverUserIds.map((userId) => this.driversService.findByUserId(userId)),
    );
    const profileByUserId = new Map(
      driverProfiles
        .filter((d): d is NonNullable<typeof d> => !!d)
        .map((d) => [d.userId, d]),
    );

    // Mashinasiz kuryer bor bo'lsagina sozlama o'qiladi — taksi parki uchun
    // qo'shimcha so'rov yo'q.
    const hasCarlessCourier = [...profileByUserId.values()].some(
      (d) => effectiveTransport(d.courierTransport) !== CourierTransport.CAR,
    );
    const speeds = hasCarlessCourier ? await this.courierSpeeds() : DEFAULT_COURIER_SPEEDS;

    const orderIds = orders.map((o) => o.id);
    const coordsByOrderId = new Map<
      string,
      { pickupLat: number; pickupLng: number; dropoffLat: number; dropoffLng: number }
    >();

    if (orderIds.length > 0) {
      const coordsResult = await this.orderRepository.query(
        `SELECT id,
                ST_Y(pickup_location::geometry) as pickup_lat,
                ST_X(pickup_location::geometry) as pickup_lng,
                ST_Y(dropoff_location::geometry) as dropoff_lat,
                ST_X(dropoff_location::geometry) as dropoff_lng
         FROM orders WHERE id = ANY($1)`,
        [orderIds],
      );

      for (const row of coordsResult as Array<{
        id: string;
        pickup_lat: string;
        pickup_lng: string;
        dropoff_lat: string;
        dropoff_lng: string;
      }>) {
        coordsByOrderId.set(row.id, {
          pickupLat: parseFloat(row.pickup_lat),
          pickupLng: parseFloat(row.pickup_lng),
          dropoffLat: parseFloat(row.dropoff_lat),
          dropoffLng: parseFloat(row.dropoff_lng),
        });
      }
    }

    // Haqiqiy masofa va davomiylik `trips` da yashaydi.
    //
    // ⚠️ MAVJUD XATO TUZATILMOQDA: mobil `Order.fromJson` `distanceKm`,
    // `durationMin` va `completedAt` ni o'qiydi, lekin ular javobga HECH
    // QACHON qo'shilmasdi — ya'ni tarix ekranidagi "Masofa" va "Davomiyligi"
    // qatorlari prodda hech qachon ko'rinmagan. Demo rejimida ko'ringani
    // uchun bu sezilmay qolgan.
    //
    // Bitta `IN` so'rovi — sahifadagi har bir buyurtma uchun alohida emas.
    const tripByOrderId = new Map<string, Trip>();
    if (orderIds.length > 0) {
      const trips = await this.tripRepository.find({
        where: { orderId: In(orderIds) },
      });
      for (const trip of trips) {
        tripByOrderId.set(trip.orderId, trip);
      }
    }

    for (const order of orders) {
      if (order.passenger) {
        const passenger = order.passenger as unknown as Record<string, unknown>;
        passenger.name =
          [order.passenger.firstName, order.passenger.lastName].filter(Boolean).join(' ').trim() ||
          'Passenger';
      }

      if (order.driver) {
        const profile = order.driverId ? profileByUserId.get(order.driverId) : undefined;
        const driver = order.driver as unknown as Record<string, unknown>;
        driver.name =
          [order.driver.firstName, order.driver.lastName].filter(Boolean).join(' ').trim() || 'Driver';
        driver.carModel = profile?.carModel ?? null;
        driver.carNumber = profile?.carNumber ?? null;
        driver.rating = profile?.rating ?? 0;
        // Mijoz ilovasi ETA'ni shu bilan hisoblaydi (`PickupEtaTracker`):
        // tezlik bor — masofa ÷ tezlik; `null` (mashina) — OSRM vaqti.
        driver.courierTransport = profile?.courierTransport ?? null;
        driver.courierSpeedKmh = courierSpeedKmh(profile?.courierTransport, speeds);
      }

      const coords = coordsByOrderId.get(order.id);
      const orderRecord = order as unknown as Record<string, unknown>;
      orderRecord.pickup = {
        address: order.pickupAddress,
        lat: coords?.pickupLat ?? null,
        lng: coords?.pickupLng ?? null,
      };
      orderRecord.dropoff = {
        address: order.dropoffAddress,
        lat: coords?.dropoffLat ?? null,
        lng: coords?.dropoffLng ?? null,
      };
      orderRecord.waypoints = order.waypoints ?? [];

      const trip = tripByOrderId.get(order.id);
      orderRecord.distanceKm = trip?.actualDistanceKm ?? null;
      orderRecord.durationMin = trip?.actualDurationMin ?? null;
      orderRecord.completedAt = order.completedAt ?? null;

      // ⚠️ KUTISH SHARTNOMASI — HAR BIR BUYURTMA JAVOBIDA.
      //
      // Uchta maydon birga chiqadi va ular MOBIL ILOVALAR UCHUN YAGONA
      // MANBA: `arrivedAt` (hisob qachondan boshlanadi), `freeWaitMinutes`
      // (qachongacha bepul) va `waitingPricePerMinute` (keyin daqiqasiga
      // qancha). Haydovchi ham, yo'lovchi ham SHU uchtadan hisoblaydi.
      //
      // NEGA MUHIM: ilgari kutish hisoblagichi faqat haydovchi ilovasida,
      // LOKAL edi — ekran ochilganda boshlanardi, ilova qayta ishga tushsa
      // nolga qaytardi, yo'lovchi esa umuman ko'rmasdi. Ikki tomon har xil
      // raqam ko'rardi. Endi raqam bitta va u pul bilan bir xil manbadan
      // (`orders-completion.service.ts` ham aynan shu maydonlardan
      // hisoblaydi).
      //
      // Tarif qiymatlari buyurtma yozuvining o'ziga TEKISLAB qo'yiladi:
      // mobil `Order.fromJson` ni `order.tariff` ichiga kirishga majburlash
      // uni tarif munosabati yuklanishiga bog'lab qo'yardi, holbuki ba'zi
      // javoblarda u yuklanmasligi mumkin.
      const waiting = waitingSettingsOf(order.tariff ?? {});
      orderRecord.arrivedAt = order.arrivedAt ?? null;
      // Kutish hisobi shu lahzadan boshlanadi: rejalashtirilgan safarda erta
      // kelgan haydovchi uchun — belgilangan vaqtdan (yakuniy narx bilan bir
      // xil qoida, `waitingStartOf`). Mobil hisoblagich shuni ishlatadi.
      orderRecord.waitingStartsAt = waitingStartOf(order.arrivedAt, order.scheduledAt) ?? null;
      orderRecord.freeWaitMinutes = waiting.freeWaitMinutes;
      orderRecord.waitingPricePerMinute = waiting.waitingPricePerMinute;
    }

    return orders;
  }
}
