import { COURIER_START_SERVICES, courierCanCarry, effectiveTransport } from './courier-transport';
import { fullYearsBetween } from './driver-legal-eligibility';
import { SettingsService } from '../settings/settings.service';
import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Inject,
  Injectable,
  Logger,
  NotFoundException,
  OnModuleInit,
  Optional,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { EntityManager, In, Repository } from 'typeorm';
import Redis from 'ioredis';
import { Driver } from '../../database/entities/driver.entity';
import {
  computeWalletBalance,
  computeWalletBalances,
  syncDriverBalanceColumn,
} from '../payments/wallet-balance.util';
import { UserRole, UserStatus } from '../../database/entities/user.entity';
import { Transaction } from '../../database/entities/transaction.entity';
import { DRIVER_ACTIVE_ORDER_STATUSES } from '../../database/entities/order.entity';
import {
  PASSENGER_LIVE_ORDER_STATUSES,
  PASSENGER_ORDER_ACTIVE_MESSAGE,
} from '../orders/driver-as-passenger';
import { REDIS_CLIENT } from '../../config/redis.config';
import { CreateDriverDto } from './dto/create-driver.dto';
import { UpdateDriverDto } from './dto/update-driver.dto';
import { UsersService } from '../users/users.service';
import { RoadSpeedService } from './road-speed.service';
import { TaximeterService } from '../taximeter/taximeter.service';
import { DriverVerificationService } from './driver-verification.service';
import { DriverLegalBrief, DriverLegalService } from './driver-legal.service';
import { LegalAcceptanceService } from '../legal/legal-acceptance.service';
import { SuspensionGate } from '../incidents/suspension-gate.service';
import {
  DEFAULT_DRIVER_SERVICE_TYPES,
  DriverCapabilityFilter,
  driverMatchesCapabilities,
} from './driver-capabilities';
import { normalizeTripOptions } from '../orders/trip-options';
import { ERROR_CODES, codedBadRequest } from '../../common/errors/coded-error';
import { DRIVERS_ONLINE_KEY, DRIVER_PRESENCE_PREFIX } from './driver-presence.keys';

export interface NearbyDriver {
  driverId: string;
  userId: string;
  distanceKm: number;
  lat: number;
  lng: number;
  /**
   * `drivers.courier_transport` (migr 059); `null`/yo'q — mashina. Matching
   * ETA'si shunga qarab hisoblanadi (`courier-eta.ts`). Ixtiyoriy: deploy
   * paytida Redis navbatida qolgan eski yozuvlarda yo'q.
   */
  courierTransport?: string | null;
}

export interface OnlineDriverSummary {
  id: string;
  name: string;
  phone: string;
  carModel: string;
  carNumber: string;
  rating: number;
  status: 'online' | 'busy';
  currentOrderId: string | null;
  lastSeen: Date;
  location?: { lat: number; lng: number };
}

interface OnlineDriverRow {
  id: string;
  user_id: string;
  car_model: string | null;
  car_number: string | null;
  rating: string;
  updated_at: Date;
  first_name: string | null;
  last_name: string | null;
  phone: string;
  current_order_id: string | null;
}


/**
 * Haydovchining JONLI MAVJUDLIGI — `is_online` dan ALOHIDA tushuncha.
 *
 * ⚠️ NEGA ikkitasi kerak. Ilgari ular bitta narsa deb qaralardi: socket
 * uzilishi haydovchini darhol oflayn qilib, Redis geo-to'plamidan
 * chiqarardi. Lekin socket telefon ekrani o'chgani, ilova fonga tushgani,
 * WiFi'dan LTE'ga o'tgani yoki server qayta deploy bo'lgani uchun ham
 * uziladi — bularning HECH BIRI haydovchining ishlamoqchi emasligini
 * bildirmaydi. Qayta ulanish esa holatni tiklamasdi, joylashuv paketi ham
 * qutqara olmasdi (u `is_online` ga bog'liq edi), ya'ni haydovchi
 * tugmani QO'LDA o'chirib-yoqmaguncha matching uchun ko'rinmas bo'lib
 * qolardi — ilovasi esa "onlayn" deb ko'rsatib turardi.
 *
 * Endi:
 *   `is_online`  = haydovchining NIYATI. Uni faqat haydovchi (yoki manfiy
 *                  balans kabi qoida) o'zgartiradi.
 *   presence key = HOZIR yetib borish mumkinmi. O'zi eskiradi, shuning
 *                  uchun telefoni o'chgan haydovchi taklif olishdan
 *                  avtomatik to'xtaydi.
 *
 * Buyurtma faqat IKKALASI ham rost bo'lganda taklif qilinadi.
 * Kalitlar — `driver-presence.keys.ts`.
 */

/**
 * Mavjudlik kalitining umri.
 *
 * ⚠️ Yangilash manbai IKKITA va TTL ikkalasidan ham uzoq bo'lishi shart,
 * aks holda tirik haydovchi vaqti-vaqti bilan tushib qolardi:
 *   1. Har joylashuv paketi (`updateLocation`).
 *   2. Gateway'ning davriy yurak urishi — ulangan socketlar uchun.
 *
 * ⚠️ NEGA yolg'iz joylashuv paketi YETMAYDI: mobil tomon joylashuvni
 * masofa filtri (10 m) bilan oladi, ya'ni buyurtma kutib QIMIRLAMAY
 * turgan haydovchi umuman paket yubormaydi. Faqat paketga tayansak,
 * aynan bo'sh turgan — ya'ni buyurtmaga eng tayyor — haydovchi tushib
 * qolardi.
 */
const DRIVER_PRESENCE_TTL_SECONDS = 150;

// Chaqiruvchiga qaytariladigan eng ko'p nomzod soni.
const CANDIDATE_LIMIT = 10;
// Imkoniyat filtri yoqilganda Redis'dan olinadigan kengaytirilgan oyna —
// filtrdan keyin ham CANDIDATE_LIMIT ta nomzod qolishi uchun zaxira.
const WIDE_GEO_FETCH_LIMIT = 50;

@Injectable()
export class DriversService implements OnModuleInit {
  private readonly logger = new Logger(DriversService.name);

  constructor(
    @InjectRepository(Driver)
    private readonly driverRepository: Repository<Driver>,
    @InjectRepository(Transaction)
    private readonly transactionRepository: Repository<Transaction>,
    @Inject(REDIS_CLIENT)
    private readonly redis: Redis,
    private readonly usersService: UsersService,
    private readonly roadSpeedService: RoadSpeedService,
    // Davriy tekshiruv darvozabon sifatida: `setOnlineStatus` dan boshqa
    // joyda ishlatilmaydi. Bog'liqlik bir tomonlama — bu servis
    // `DriversService` ni olmaydi, shuning uchun `forwardRef` kerak emas.
    private readonly verificationService: DriverVerificationService,
    // Taksometr izi. Ixtiyoriy faqat izolyatsiyadagi unit testlar uchun —
    // ilovada `TaximeterModule` har doim ulangan.
    @Optional() private readonly taximeterService?: TaximeterService,
    // VMQ 200 / PQ-247 darvozasi (faqat taksi). Ixtiyoriy — qo'lda
    // yig'iladigan unit spec'lar uchun; ilovada har doim ulangan.
    @Optional() private readonly legalGate?: DriverLegalService,
    // Haydovchi ofertasi roziligi (migratsiya 048). Ixtiyoriy — qo'lda
    // yig'iladigan unit spec'lar uchun; ilovada `LegalModule` ulangan.
    @Optional() private readonly termsGate?: LegalAcceptanceService,
    // Vaqtincha to'xtatish (migratsiya 050). Ixtiyoriy — qo'lda yig'iladigan spec'lar.
    @Optional() private readonly suspensionGate?: SuspensionGate,
    // Kuryer minimal yoshi (migr 059). Ixtiyoriy — qo'lda yig'iladigan spec'lar.
    @Optional() private readonly settingsService?: SettingsService,
  ) {}

  onModuleInit(): void {
    // Bloklangan haydovchi darhol oflayn — aks holda u geo-to'plamda qolib
    // taklif olishda davom etardi (UsersService.blockUser).
    this.usersService.onUserBlocked?.((userId) => this.forceOffline(userId));
  }

  /**
   * Takes a driver out of matching regardless of their intent (block):
   * `is_online=false`, out of the geo set, presence cleared. No-op for a
   * user without a driver profile.
   */
  async forceOffline(userId: string): Promise<void> {
    const driver = await this.findByUserId(userId);
    if (!driver) return;
    await this.markOffline(driver.id);
    this.logger.log(`Driver ${driver.id} forced offline (user ${userId} blocked)`);
  }

  private async markOffline(driverId: string): Promise<void> {
    await this.driverRepository.update(driverId, { isOnline: false });
    await this.redis.zrem(DRIVERS_ONLINE_KEY, driverId);
    await this.clearPresence(driverId);
  }

  async createProfile(userId: string, dto: CreateDriverDto): Promise<Driver> {
    const existing = await this.driverRepository.findOne({ where: { userId } });
    if (existing) {
      throw new ConflictException('Driver profile already exists for this user');
    }

    // Staff/vendor accounts are single-purpose (see UsersService.createWithRole)
    // and can't also apply as a driver. Passengers (the common case) and
    // existing drivers (re-applying after a manual role fix) are allowed.
    const user = await this.usersService.findByIdOrThrow(userId);
    const blockedRoles = [UserRole.MANAGER, UserRole.ADMIN, UserRole.MARKET, UserRole.RESTAURANT];
    if (blockedRoles.includes(user.role)) {
      throw new BadRequestException('This account type cannot apply to become a driver');
    }

    const courierTransport = dto.courierTransport ?? null;
    if (courierTransport) {
      await this.assertCourierAge(dto.birthDate);
    }

    const driver = await this.driverRepository.save({
      userId,
      courierTransport,
      ...(dto.birthDate && { birthDate: dto.birthDate }),
      carModel: dto.carModel ?? null,
      carNumber: dto.carNumber ?? null,
      licensePlate: dto.licensePlate ?? null,
      carYear: dto.carYear ?? null,
      vehicleType: dto.vehicleType ?? null,
      // Yangi profil DOIM `['taxi']` dan boshlanadi va ariza beruvchi buni
      // tanlay olmaydi (`CreateDriverDto` dagi izohga qarang): xizmat turini
      // yoqish tasdiqlangan material talab qiladi, material esa faqat mavjud
      // profilga yuklanadi. Keyingi o'zgarish `PATCH /drivers/me/services`
      // orqali, tekshiruv darvozasidan o'tib bo'ladi.
      // Kuryer esa talab yo'q yetkazish xizmatlaridan (posilka, market)
      // boshlaydi; ovqat termosumka rasmidan keyin yoqiladi.
      serviceTypes: courierTransport ? [...COURIER_START_SERVICES] : [...DEFAULT_DRIVER_SERVICE_TYPES],
      rating: 5.0,
      isOnline: false,
      currentLocation: null,
      // New drivers start on the lowest tariff tier (Start) until a manager
      // reviews the car and raises it — see setApprovedTariffTier.
      approvedTariffTier: 1,
    });

    // Self-service driver application: promote the account to the driver role
    // and put it in PENDING status until an admin/manager approves it.
    if (user.role !== UserRole.DRIVER) {
      await this.usersService.updateRole(userId, UserRole.DRIVER);
    }
    await this.usersService.updateStatus(userId, UserStatus.PENDING);

    return driver;
  }

  /** Kuryer arizasi: tug'ilgan sana majburiy va yosh chegarasidan kam emas. */
  private async assertCourierAge(birthDate: string | undefined): Promise<void> {
    if (!birthDate) {
      throw new BadRequestException("Tug'ilgan sanangizni kiriting");
    }
    const minAge = (await this.settingsService?.getCourierSettings())?.courierMinAge ?? 18;
    const age = fullYearsBetween(birthDate, new Date());
    if (age === null || age < minAge) {
      throw codedBadRequest(
        ERROR_CODES.courierTooYoung,
        `Kuryer bo'lib ishlash uchun kamida ${minAge} yoshda bo'lishingiz kerak`,
        { details: { minAge } },
      );
    }
  }

  async findByUserId(userId: string): Promise<Driver | null> {
    return this.driverRepository.findOne({ where: { userId } });
  }

  async findByUserIdOrThrow(userId: string): Promise<Driver> {
    const driver = await this.findByUserId(userId);
    if (!driver) {
      throw new NotFoundException('Driver profile not found');
    }
    return driver;
  }

  async findById(id: string): Promise<Driver | null> {
    const driver = await this.driverRepository.findOne({ where: { id }, relations: ['user'] });
    if (!driver) return null;
    const [enriched] = await this.attachDisplayFields([driver]);
    return enriched;
  }

  async findByIdOrThrow(id: string): Promise<Driver> {
    const driver = await this.findById(id);
    if (!driver) throw new NotFoundException(`Driver ${id} not found`);
    return driver;
  }

  // The `user` relation only carries phone/firstName/lastName — the web panels
  // expect those flattened onto the driver plus a completed-trip count, which
  // has no dedicated column, so we compute both here rather than in every caller.
  private async attachDisplayFields(drivers: Driver[]): Promise<Driver[]> {
    if (drivers.length === 0) return drivers;

    const userIds = drivers.map((d) => d.userId);
    const rows: Array<{ driver_id: string; cnt: string }> = await this.driverRepository.query(
      `SELECT driver_id, COUNT(*)::int as cnt FROM orders
       WHERE driver_id = ANY($1) AND status = 'completed'
       GROUP BY driver_id`,
      [userIds],
    );
    const tripCountByUserId = new Map(rows.map((r) => [r.driver_id, Number(r.cnt)]));

    const walletByUserId = await this.walletBalancesFor(userIds);

    for (const driver of drivers) {
      const flat = driver as unknown as Record<string, unknown>;
      if (driver.user) {
        flat.firstName = driver.user.firstName;
        flat.lastName = driver.user.lastName;
        flat.phone = driver.user.phone;
        flat.status = driver.user.status;
        flat.blockReason = driver.user.blockReason;
      }
      flat.totalTrips = tripCountByUserId.get(driver.userId) ?? 0;
      flat.walletBalance = walletByUserId.get(driver.userId) ?? 0;
    }

    return drivers;
  }

  /**
   * Bir nechta haydovchining daftar qoldig'i — BITTA guruhlangan so'rovda.
   *
   * ⚠️ NEGA `drivers.balance` ustuni yetmaydi. Ustun yechib olingan pulni
   * hisobga olmaydi (yechish faqat daftarni debetlaydi), ya'ni birinchi
   * yechishdan keyin u haqiqiy qoldiqdan ajralib ketadi. Admin panelida
   * o'sha ustunni ko'rsatish operator bilan haydovchiga IKKI XIL raqam
   * beradi — pul masalasida bu eng yomon holat.
   *
   * ⚠️ NEGA halqa ichida `computeWalletBalance` emas: 50 ta haydovchili
   * sahifa 50 ta alohida agregat so'rov bo'lardi. Formula
   * `wallet-balance.util.ts` dagining O'ZI (`computeWalletBalances`) —
   * ikki joyda ikki xil hisob ikki xil javob beradi.
   */
  private async walletBalancesFor(userIds: string[]): Promise<Map<string, number>> {
    if (userIds.length === 0) return new Map();
    return computeWalletBalances(this.driverRepository, userIds);
  }

  async getProfile(userId: string): Promise<Driver> {
    return this.findByUserIdOrThrow(userId);
  }

  async updateProfile(userId: string, dto: UpdateDriverDto): Promise<Driver> {
    const driver = await this.findByUserIdOrThrow(userId);

    // Tasdiqlangan haydovchining mashinasi faqat so'rov orqali o'zgaradi
    // (VehicleChangeService): yo'lovchiga "shu raqamni kuting" deb aytiladigan
    // qiymat tekshiruvsiz almashtirilsa, pickup'ga boshqa mashina keladi.
    // Ariza hali ko'rilmagan (PENDING) haydovchi esa onboarding davomida
    // bemalol tuzata oladi.
    const touchesVehicle = [
      dto.carModel,
      dto.carNumber,
      dto.licensePlate,
      dto.carYear,
      dto.vehicleType,
    ].some((value) => value !== undefined);
    if (touchesVehicle) {
      const user = await this.usersService.findById(userId);
      if (user && user.status !== UserStatus.PENDING) {
        throw new ForbiddenException(
          "Tasdiqlangan haydovchi mashinani faqat o'zgartirish so'rovi orqali almashtira oladi " +
            '(POST /drivers/me/vehicle-change)',
        );
      }
    }

    const updated = {
      ...driver,
      ...(dto.carModel !== undefined && { carModel: dto.carModel }),
      ...(dto.carNumber !== undefined && { carNumber: dto.carNumber }),
      ...(dto.licensePlate !== undefined && { licensePlate: dto.licensePlate }),
      ...(dto.carYear !== undefined && { carYear: dto.carYear }),
      ...(dto.vehicleType !== undefined && { vehicleType: dto.vehicleType }),
      // ⚠️ `serviceTypes` bu yerda O'ZGARMAYDI — u faqat
      // `DriverServicesService` orqali, tekshiruv darvozasidan o'tib
      // yangilanadi. Aks holda shu endpoint darvozaning yonidagi ochiq
      // eshik bo'lib qolardi.
    };

    return this.driverRepository.save(updated);
  }

  /**
   * What the driver can offer (child seat, pets, ...). Self-declared and not
   * reviewed — it only narrows which offers reach them, it grants nothing.
   */
  async updateAmenities(userId: string, amenities: readonly string[]): Promise<Driver> {
    const driver = await this.findByUserIdOrThrow(userId);
    return this.driverRepository.save({ ...driver, amenities: normalizeTripOptions(amenities) });
  }

  // Manager/admin action: sets the highest Tariff.tier this driver may be
  // matched against, after reviewing their car (year, photos, condition) —
  // there's no automatic year-based approval, matching Yandex Pro's
  // "check with your partner manager" model rather than a hard cutoff.
  async setApprovedTariffTier(driverId: string, tier: number): Promise<Driver> {
    const driver = await this.findById(driverId);
    if (!driver) {
      throw new NotFoundException('Driver not found');
    }
    await this.driverRepository.update(driverId, { approvedTariffTier: tier });
    return { ...driver, approvedTariffTier: tier };
  }

  async updateLocation(userId: string, lat: number, lng: number): Promise<void> {
    const driver = await this.findByUserIdOrThrow(userId);

    // Update PostGIS geometry
    await this.driverRepository.query(
      // `location_updated_at` — "kuryer joylashuvi eski" signali (INCIDENT-POLICY §2).
      `UPDATE drivers SET current_location = ST_SetSRID(ST_MakePoint($1, $2), 4326),
              location_updated_at = now() WHERE user_id = $3`,
      [lng, lat, userId],
    );

    // Update Redis geo index if driver is online
    if (driver.isOnline) {
      await this.redis.geoadd(DRIVERS_ONLINE_KEY, lng, lat, driver.id);
      await this.markPresent(driver.id);
    }

    // Yo'l tezligi profili — ATAYLAB eng oxirida va ATAYLAB "yiqilsa ham
    // mayli" tarzda. Joylashuv yangilash dispetcherlik uchun kritik: haydovchi
    // xaritada qayerdaligi va unga buyurtma tushishi shunga bog'liq. Analitika
    // yozuvidagi xato (Redis uzildi, jadval hali migratsiya qilinmagan) uni
    // hech qachon buzmasligi kerak — shuning uchun xato log'ga yozilib,
    // metod baribir muvaffaqiyatli tugaydi.
    // Taksometr izi — tezlik profili bilan bir xil sababga ko'ra "yiqilsa
    // ham mayli": dispetcherlik uchun joylashuv muhimroq. Bitta tushib
    // qolgan nuqta masofani deyarli o'zgartirmaydi (keyingisi bilan
    // to'g'ri chiziq bo'lib qoladi).
    try {
      await this.taximeterService?.recordForDriver(userId, lat, lng);
    } catch (err) {
      this.logger.warn(`Taksometr nuqtasini yozib bo'lmadi (user ${userId}): ${(err as Error).message}`);
    }

    try {
      await this.roadSpeedService.recordPing(driver.id, lat, lng);
    } catch (err) {
      this.logger.warn(
        `Tezlik namunasini yozib bo'lmadi (driver ${driver.id}): ${(err as Error).message}`,
      );
    }
  }

  /**
   * Haydovchining oxirgi saqlangan joyi (foydalanuvchi id bo'yicha) yoki
   * hali hech qachon yubormagan bo'lsa `null`.
   */
  async getLastLocationByUserId(userId: string): Promise<{ lat: number; lng: number } | null> {
    const rows = (await this.driverRepository.query(
      `SELECT ST_Y(current_location::geometry) AS lat, ST_X(current_location::geometry) AS lng
         FROM drivers WHERE user_id = $1 AND current_location IS NOT NULL`,
      [userId],
    )) as Array<{ lat: number | string; lng: number | string }>;
    if (rows.length === 0) return null;
    return { lat: Number(rows[0].lat), lng: Number(rows[0].lng) };
  }

  async setOnlineStatus(userId: string, isOnline: boolean): Promise<Driver> {
    const driver = await this.findByUserIdOrThrow(userId);

    if (isOnline && driver.user?.status === UserStatus.BLOCKED) {
      throw new ForbiddenException('Your account is blocked');
    }

    // To'xtatilgan haydovchi onlayn chiqmaydi — sabab va muddat xabarda (§3).
    if (isOnline) await this.suspensionGate?.assertMay(userId, 'go_online');

    // Bitta raqam bilan ikkala ilova: o'zi taksi kutayotgan/ketayotgan
    // haydovchi liniyaga chiqmaydi (o'z buyurtmasini olish sxemasi; teskarisi —
    // `assertDriverMayOrderAsPassenger`).
    if (isOnline) await this.assertNoLivePassengerOrder(userId);

    if (isOnline && driver.user?.status === UserStatus.PENDING) {
      throw new BadRequestException(
        'Your account is awaiting admin approval before you can go online',
      );
    }

    // ⚠️ Qarz DAFTARDAN o'qiladi, `drivers.balance` ustunidan emas.
    //
    // Ikkalasi bir xil raqam emas edi: ustun yechib olingan pulni hisobga
    // olmasdi (yechish faqat daftarni debetlaydi), ya'ni ular birinchi
    // yechishdan keyin butunlay ajralib ketardi. Endi haydovchining pul
    // holati bo'yicha yagona haqiqat manbai — daftar.
    if (isOnline) {
      const walletBalance = await computeWalletBalance(
        this.transactionRepository,
        userId,
      );

      if (walletBalance < 0) {
        throw codedBadRequest(
          ERROR_CODES.walletNegativeBalance,
          `Hisobingiz manfiy (${walletBalance.toLocaleString('uz-UZ')} so'm). ` +
            "Onlayn bo'lish uchun qarzni yoping.",
          { details: { balance: walletBalance } },
        );
      }
    }

    // Davriy tekshiruv. Faqat ONLAYN chiqishda tekshiriladi: oflayn
    // bo'lishga hech qachon to'sqinlik qilinmaydi, aks holda muddati o'tgan
    // haydovchi onlayn holatda qamalib qolardi.
    //
    // Bloklash faqat majburiy element muddati O'TGAN va ustiga `graceDays`
    // ham tugagan holatda ishlaydi. Qoida sozlanmagan bo'lsa hech kim
    // bloklanmaydi — `DriverVerificationService#getSummaryForDriver` dagi
    // HIMOYA (a) va (b) izohlariga qarang.
    if (isOnline) {
      await this.verificationService.assertCanGoOnline(driver);
      // Huquqiy talablar: `legalComplianceEnforcedFrom` o'chiq bo'lsa hech
      // narsa qilmaydi (docs/LEGAL-COMPLIANCE.md).
      await this.legalGate?.assertCanGoOnline(driver);
      // Oferta: faqat OFLAYN → ONLAYN o'tishda. Allaqachon onlayn haydovchi
      // (ilova qayta ishga tushib holatni qayta yuborsa, safar o'rtasida)
      // to'silmaydi — yangi tahrir keyingi onlayn chiqishda so'raladi.
      if (!driver.isOnline) await this.termsGate?.assertDriverTermsAccepted(userId);
    }

    if (!isOnline) {
      await this.markOffline(driver.id);
      this.logger.log(`Driver ${driver.id} went offline, removed from Redis`);
    } else {
      await this.driverRepository.update(driver.id, { isOnline });
      // Add to Redis geo if we have a location
      const updatedDriver = await this.driverRepository.findOne({
        where: { id: driver.id },
      });

      if (updatedDriver?.currentLocation) {
        const result = await this.driverRepository.query(
          `SELECT ST_X(current_location::geometry) as lng, ST_Y(current_location::geometry) as lat FROM drivers WHERE id = $1`,
          [driver.id],
        );
        if (result.length > 0) {
          const { lng, lat } = result[0] as { lng: number; lat: number };
          await this.redis.geoadd(DRIVERS_ONLINE_KEY, lng, lat, driver.id);
          await this.markPresent(driver.id);
        }
      }
    }

    return { ...driver, isOnline };
  }

  /** Mavjudlik kalitini yozadi/uzaytiradi. */
  private async markPresent(driverId: string): Promise<void> {
    await this.redis.set(
      `${DRIVER_PRESENCE_PREFIX}${driverId}`,
      '1',
      'EX',
      DRIVER_PRESENCE_TTL_SECONDS,
    );
  }

  private async clearPresence(driverId: string): Promise<void> {
    await this.redis.del(`${DRIVER_PRESENCE_PREFIX}${driverId}`);
  }

  /**
   * Socket qayta ulanganda mavjudlikni tiklaydi.
   *
   * ⚠️ Bu metod `is_online` ni O'ZGARTIRMAYDI — u haydovchining niyati va
   * uni faqat haydovchining o'zi qo'yadi. Bu yerda faqat "yetib borish
   * mumkin" belgisi tiklanadi: uzilish paytida geo-to'plamdan tushib
   * qolgan haydovchi qayta ulangach yana nomzod bo'ladi.
   *
   * Oflayn haydovchi uchun ATAYLAB hech narsa qilinmaydi: qayta ulanish
   * "ishlamoqchiman" degani emas.
   */
  async restorePresence(userId: string): Promise<boolean> {
    const driver = await this.driverRepository.findOne({ where: { userId } });
    if (!driver || !driver.isOnline) return false;

    const result = await this.driverRepository.query(
      `SELECT ST_X(current_location::geometry) as lng, ST_Y(current_location::geometry) as lat
         FROM drivers WHERE id = $1 AND current_location IS NOT NULL`,
      [driver.id],
    );

    // Joylashuvi umuman yo'q haydovchini geo-to'plamga qo'ya olmaymiz —
    // birinchi paketigacha kutamiz. Mavjudlik belgisi baribir qo'yiladi,
    // aks holda paket kelgunicha u "o'lik" hisoblanardi.
    const rows = result as Array<{ lng: number; lat: number }>;
    if (rows.length > 0) {
      await this.redis.geoadd(DRIVERS_ONLINE_KEY, rows[0].lng, rows[0].lat, driver.id);
    }
    await this.markPresent(driver.id);
    return true;
  }

  /**
   * Ulangan socketlar uchun davriy yurak urishi (gateway chaqiradi).
   *
   * Qimirlamay turgan haydovchi joylashuv paketi yubormaydi, lekin uning
   * socketi ulangan — ya'ni u yetib borish mumkin. Shu yo'l bo'lmasa
   * bo'sh turgan haydovchi TTL tugashi bilan tushib qolardi.
   */
  async touchPresence(userIds: string[]): Promise<void> {
    if (userIds.length === 0) return;

    // ⚠️ Faqat ACTIVE foydalanuvchilar: bloklangan haydovchining ulanib
    // qolgan socketi yurak urishi bilan uni qayta "tirik" qila olmasin.
    const drivers = await this.driverRepository.find({
      where: { userId: In(userIds), isOnline: true, user: { status: UserStatus.ACTIVE } },
      select: ['id'],
    });

    await Promise.all(drivers.map((driver) => this.markPresent(driver.id)));
  }

  /**
   * Berilgan haydovchilardan HOZIR yetib borish mumkin bo'lganlari.
   *
   * Mavjudlik kaliti tugagan a'zo geo-to'plamdan ham chiqariladi: aks
   * holda telefoni o'chgan haydovchi to'plamda abadiy qolib, har qidiruvda
   * nomzod bo'lib chiqar va o'z navbatini 15 soniya taklif kutib
   * yeb qo'yardi.
   */
  private async filterPresent(driverIds: string[]): Promise<Set<string>> {
    if (driverIds.length === 0) return new Set();

    const flags = await this.redis.mget(
      ...driverIds.map((id) => `${DRIVER_PRESENCE_PREFIX}${id}`),
    );

    const present = new Set<string>();
    const stale: string[] = [];
    driverIds.forEach((id, index) => {
      if (flags[index] === null) stale.push(id);
      else present.add(id);
    });

    if (stale.length > 0) {
      await this.redis.zrem(DRIVERS_ONLINE_KEY, ...stale);
      this.logger.log(
        `Mavjudligi tugagan ${stale.length} ta haydovchi geo-to'plamdan tozalandi`,
      );
    }

    return present;
  }

  async getNearbyDrivers(
    lat: number,
    lng: number,
    radiusKm: number = 3,
    // Order's Tariff.tier, if the caller wants matching restricted to drivers
    // approved for at least that tier (e.g. a Biznes ride shouldn't offer a
    // Start-tier driver). Omitted entirely by callers that don't care
    // (existing manager/dispatch tooling), so this stays opt-in.
    minTariffTier?: number,
    // Buyurtmaning xizmat turi va (berilgan bo'lsa) talab qilinadigan
    // transport turi. Ixtiyoriy — imkoniyatga qaramaydigan chaqiruvchilar
    // (dispetcher paneli) uchun xulq o'zgarmaydi.
    capabilities?: DriverCapabilityFilter,
  ): Promise<NearbyDriver[]> {
    try {
      // Redis geo to'plami imkoniyat bo'yicha bo'lingan EMAS — u faqat
      // "onlayn haydovchilar" ni biladi. Shuning uchun imkoniyat filtri
      // bo'lganda kengroq oynadan olamiz: aks holda taksi haydovchilariga
      // to'la shaharda eng yaqin 10 ta nomzodning hammasi filtrdan tushib,
      // 500 m naridagi yagona furgon KO'RINMAY qolardi.
      //
      // Qaytariladigan nomzodlar soni baribir CANDIDATE_LIMIT bilan
      // cheklanadi, ya'ni chaqiruvchi (va uning ETA so'rovi) avvalgidek
      // ko'pi bilan 10 ta haydovchi bilan ishlaydi.
      const geoFetchLimit = capabilities ? WIDE_GEO_FETCH_LIMIT : CANDIDATE_LIMIT;

      const results = await this.redis.georadius(
        DRIVERS_ONLINE_KEY,
        lng,
        lat,
        radiusKm,
        'km',
        'WITHCOORD',
        'WITHDIST',
        'ASC',
        'COUNT',
        geoFetchLimit,
      );

      if (!results || results.length === 0) {
        return [];
      }

      const hits = results.map((result) => {
        const [driverId, distStr, coords] = result as [string, string, [string, string]];
        return {
          driverId,
          distanceKm: parseFloat(distStr),
          lng: parseFloat(coords[0]),
          lat: parseFloat(coords[1]),
        };
      });

      // One query for the whole candidate set. This used to call findById()
      // inside the loop — 10 round-trips (each with its own `user` join and
      // display-field enrichment) on the latency-critical dispatch path.
      //
      // Imkoniyat filtri ham SHU YERDA, bitta so'rov natijasi ustida
      // bajariladi: GEORADIUS faqat ID qaytaradi, ya'ni haydovchi turlarini
      // Redis bilmaydi. Har bir nomzod uchun alohida so'rov N+1 bo'lardi.
      // Faqat ACTIVE foydalanuvchilar — bloklangan (yoki tasdiq kutayotgan)
      // haydovchi geo-to'plamda qolib ketgan bo'lsa ham nomzod bo'lmaydi.
      const drivers = await this.driverRepository.find({
        where: { id: In(hits.map((h) => h.driverId)), user: { status: UserStatus.ACTIVE } },
        select: [
          'id',
          'userId',
          'approvedTariffTier',
          'serviceTypes',
          'vehicleType',
          'amenities',
          'taxiLicenceRegion',
          'courierTransport',
        ],
      });
      const byId = new Map(drivers.map((d) => [d.id, d]));

      // ⚠️ Mavjudlik tekshiruvi — geo-to'plamdagi a'zolik o'zi YETARLI EMAS.
      // Unda haydovchi oxirgi marta qachon xabar berganini bildiradigan
      // hech narsa yo'q, ya'ni telefoni o'chgan haydovchi ham nomzod bo'lib
      // chiqaveradi.
      const present = await this.filterPresent(hits.map((h) => h.driverId));
      // Safardagi haydovchi onlayn bo'lib qoladi (geo-to'plamda turadi),
      // lekin unga taklif yuborish yo'lovchining 15 soniyasini bekorga
      // yeydi. Qabul qilish ham band haydovchini rad etadi
      // (`OrderStatusTransitionService.acceptForDriver`), bu esa — taklifni
      // umuman yubormaslik.
      const busy = await this.findBusyUserIds(drivers.map((d) => d.userId));

      // Redis returned these already sorted by distance; preserve that order.
      return hits
        .flatMap((hit) => {
          const driver = byId.get(hit.driverId);
          if (!driver) return [];
          if (!present.has(hit.driverId)) return [];
          if (busy.has(driver.userId)) return [];
          if (minTariffTier !== undefined && driver.approvedTariffTier < minTariffTier) {
            return [];
          }
          if (!driverMatchesCapabilities(driver, capabilities)) {
            return [];
          }
          // Piyoda kuryerga 4 km narida turgan restoran yoki katta posilka
          // taklif qilinmaydi (`courier-transport.ts`).
          if (
            capabilities?.serviceType !== undefined &&
            !courierCanCarry(
              effectiveTransport(driver.courierTransport),
              capabilities.serviceType,
              hit.distanceKm,
              capabilities.delivery,
            )
          ) {
            return [];
          }
          return [
            {
              driverId: driver.id,
              userId: driver.userId,
              distanceKm: hit.distanceKm,
              lng: hit.lng,
              lat: hit.lat,
              courierTransport: driver.courierTransport ?? null,
            },
          ];
        })
        .slice(0, CANDIDATE_LIMIT);
    } catch (err) {
      this.logger.error(`Redis georadius error: ${(err as Error).message}`);
      return [];
    }
  }

  /** User ids (orders.driver_id) among [userIds] that currently hold an active order. */
  /**
   * Nuqta atrofidagi BO'SH (onlayn, tirik, safarda emas, faol) haydovchilar
   * soni — matching nomzodlari bilan bir xil filtr. `CANDIDATE_LIMIT` bilan
   * cheklangan (ilova "10+" ko'rsatadi). Redis xatosida `getNearbyDrivers`
   * bo'sh ro'yxat qaytaradi, ya'ni 0 — ilova ogohlantirish ko'rsatadi, lekin
   * buyurtmani hech qachon to'smaydi.
   */
  async countFreeDriversNear(lat: number, lng: number, radiusKm: number): Promise<number> {
    return (await this.getNearbyDrivers(lat, lng, radiusKm)).length;
  }

  /**
   * Partiyadagi 2-/3-haydovchi taklif PAYTIDA hali ham bo'shmi: onlayn
   * (geo-to'plamda), mavjudligi yangi va safarda emas. Partiya ~30 s oldin
   * tuzilgan bo'ladi — shu orada oflayn bo'lgan yoki boshqa safar olgan
   * haydovchiga taklif yuborish yo'lovchining 15 soniyasini yeydi.
   *
   * Tekshiruv xato bersa `true`: dispetcherlik Redis/DB xatosidan to'xtamasin,
   * qabul qilishdagi tekshiruvlar baribir himoya qiladi.
   */
  async isStillOfferable(driverRowId: string, driverUserId: string): Promise<boolean> {
    try {
      const inGeoSet = await this.redis.zscore(DRIVERS_ONLINE_KEY, driverRowId);
      if (inGeoSet === null) return false;
      if (!(await this.filterPresent([driverRowId])).has(driverRowId)) return false;
      return !(await this.findBusyUserIds([driverUserId])).has(driverUserId);
    } catch (err) {
      this.logger.warn(`Offer re-check failed for ${driverUserId}: ${(err as Error).message}`);
      return true;
    }
  }

  private async assertNoLivePassengerOrder(userId: string): Promise<void> {
    const rows: Array<{ hasLive?: boolean }> = await this.driverRepository.query(
      `SELECT EXISTS (SELECT 1 FROM orders WHERE passenger_id = $1 AND status = ANY($2)) AS "hasLive"`,
      [userId, [...PASSENGER_LIVE_ORDER_STATUSES]],
    );
    if (rows[0]?.hasLive === true) {
      throw new ConflictException(PASSENGER_ORDER_ACTIVE_MESSAGE);
    }
  }

  private async findBusyUserIds(userIds: string[]): Promise<Set<string>> {
    if (userIds.length === 0) return new Set();
    const rows: Array<{ driver_id: string }> = await this.driverRepository.query(
      `SELECT DISTINCT driver_id FROM orders WHERE driver_id = ANY($1) AND status = ANY($2)`,
      [userIds, [...DRIVER_ACTIVE_ORDER_STATUSES]],
    );
    return new Set(rows.map((row) => row.driver_id));
  }

  /**
   * How many drivers are online within [radiusKm] of a point.
   *
   * Used as the supply side of the surge ratio. Deliberately counts every
   * online driver, not just idle ones: a driver finishing a trip two streets
   * away is real, imminent supply, and treating them as absent would surge a
   * zone that is about to be served.
   */
  async countOnlineDriversNear(
    lat: number,
    lng: number,
    radiusKm: number,
  ): Promise<number> {
    try {
      const ids = await this.redis.georadius(
        DRIVERS_ONLINE_KEY,
        lng,
        lat,
        radiusKm,
        'km',
      );
      return ids?.length ?? 0;
    } catch (err) {
      this.logger.error(`Redis georadius (count) error: ${(err as Error).message}`);
      // Treated as "unknown", and the caller reads 0 supply as maximum surge —
      // so report a failure as no data rather than as an empty city.
      throw err;
    }
  }

  async updateRating(driverId: string, newRating: number): Promise<void> {
    await this.driverRepository.update(driverId, { rating: newRating });
  }

  async getOnlineDriversList(): Promise<OnlineDriverSummary[]> {
    const rows: OnlineDriverRow[] = await this.driverRepository.query(
      `SELECT d.id, d.user_id, d.car_model, d.car_number, d.rating, d.updated_at,
              u.first_name, u.last_name, u.phone,
              active_order.id as current_order_id
       FROM drivers d
       JOIN users u ON u.id = d.user_id
       LEFT JOIN LATERAL (
         SELECT id FROM orders
         WHERE driver_id = d.user_id
           AND status IN ('accepted', 'arrived', 'in_progress')
         ORDER BY created_at DESC
         LIMIT 1
       ) active_order ON true
       WHERE d.is_online = true
       ORDER BY d.updated_at DESC`,
    );

    if (rows.length === 0) {
      return [];
    }

    // ⚠️ `is_online` endi haydovchining NIYATI: socket uzilishi uni
    // o'chirmaydi (izohi `DRIVER_PRESENCE_PREFIX` da). Ya'ni bu ro'yxatni
    // faqat shu ustun bo'yicha qursak, dispetcher taxtasi telefonini
    // o'chirib qo'ygan haydovchini ham "onlayn" deb ko'rsatardi va
    // dispetcher unga buyurtma bermoqchi bo'lardi.
    //
    // Taxta HOZIR ish bera oladigan haydovchini ko'rsatishi kerak, ya'ni
    // matching ishlatadigan aynan shu filtr.
    const reachable = await this.filterPresent(rows.map((row) => row.id));
    const visibleRows = rows.filter((row) => reachable.has(row.id));

    if (visibleRows.length === 0) {
      return [];
    }

    const positions = await this.redis.geopos(
      DRIVERS_ONLINE_KEY,
      ...visibleRows.map((row) => row.id),
    );

    return visibleRows.map((row, index) => {
      const pos = positions[index];
      const name = [row.first_name, row.last_name].filter(Boolean).join(' ').trim() || 'Driver';

      return {
        id: row.id,
        name,
        phone: row.phone,
        carModel: row.car_model ?? '',
        carNumber: row.car_number ?? '',
        rating: parseFloat(row.rating),
        status: row.current_order_id ? 'busy' : 'online',
        currentOrderId: row.current_order_id,
        lastSeen: row.updated_at,
        location: pos ? { lat: parseFloat(pos[1]), lng: parseFloat(pos[0]) } : undefined,
      };
    });
  }

  /**
   * `drivers.balance` ustunini chaqiruvchining tranzaksiyasi ichida DAFTARDAN
   * qayta yozadi (`syncDriverBalanceColumn`). Daftar qatorlari (safar,
   * komissiya, soliq, smena, chaqiq, to'ldirish) shu chaqiruvdan OLDIN
   * yozilgan bo'lishi kerak.
   *
   * ⚠️ `delta` endi FAQAT log/izoh uchun: ilgari `balance = balance + delta`
   * edi va daftarga tegib, ustunga tegmaydigan harakatlar (yechish, sotuvchiga
   * hamyon o'tkazmasi) ikkalasini ajratib yuborardi. Oflayn qilish ham daftar
   * bo'yicha — onlayn darvoza (`setOnlineStatus`) bilan aynan bir qoida.
   *
   * Redis'ga tegmaydi — chaqiruvchi commit'dan keyin `wentOffline` bo'yicha
   * {@link takeOfflineInRedis} ni chaqiradi.
   */
  async adjustBalanceWithin(
    manager: EntityManager,
    userId: string,
    delta: number,
  ): Promise<{ driverId: string; newBalance: number; wentOffline: boolean }> {
    const driver = await manager.findOne(Driver, { where: { userId } });

    if (!driver) {
      throw new NotFoundException(`Driver for user ${userId} not found`);
    }

    const synced = await syncDriverBalanceColumn(manager, userId);
    this.logger.debug(
      `Driver ${driver.id} balance synced from ledger: ${synced.balance} (movement ${delta})`,
    );

    return { driverId: driver.id, newBalance: synced.balance, wentOffline: synced.wentOffline };
  }

  /**
   * Drops a driver from the online geo set. Split out of the balance update so
   * it can be deferred until after the caller's transaction commits.
   */
  async takeOfflineInRedis(driverId: string, reason: string): Promise<void> {
    await this.redis.zrem(DRIVERS_ONLINE_KEY, driverId);
    this.logger.log(`Driver ${driverId} taken offline: ${reason}`);
  }

  async adjustBalance(userId: string, delta: number): Promise<{ driver: Driver; wentOffline: boolean }> {
    const driver = await this.findByUserIdOrThrow(userId);
    const { newBalance, wentOffline } = await this.adjustBalanceWithin(
      this.driverRepository.manager,
      userId,
      delta,
    );

    if (wentOffline) {
      await this.takeOfflineInRedis(driver.id, `balance went negative (${newBalance})`);
    }

    return {
      driver: { ...driver, balance: newBalance, isOnline: wentOffline ? false : driver.isOnline },
      wentOffline,
    };
  }

  async setCommissionRate(driverId: string, commissionRate: number | null): Promise<Driver> {
    await this.findByIdOrThrow(driverId);
    await this.driverRepository.update(driverId, { commissionRate });
    return this.findByIdOrThrow(driverId);
  }

  async countAll(): Promise<number> {
    return this.driverRepository.count();
  }

  async countOnline(): Promise<number> {
    return this.driverRepository.count({ where: { isOnline: true } });
  }

  async countPending(): Promise<number> {
    return this.driverRepository
      .createQueryBuilder('d')
      .innerJoin('d.user', 'u')
      .where('u.status = :status', { status: UserStatus.PENDING })
      .getCount();
  }

  async findAll(
    page = 1,
    limit = 20,
    filters: { status?: string; isOnline?: boolean; search?: string } = {},
  ): Promise<{ drivers: Driver[]; total: number; page: number; limit: number }> {
    const qb = this.driverRepository
      .createQueryBuilder('d')
      .innerJoinAndSelect('d.user', 'u')
      .orderBy('d.updatedAt', 'DESC')
      .skip((page - 1) * limit)
      .take(limit);

    if (filters.isOnline !== undefined) {
      qb.andWhere('d.isOnline = :isOnline', { isOnline: filters.isOnline });
    }
    if (filters.status) {
      qb.andWhere('u.status = :status', { status: filters.status });
    }
    if (filters.search) {
      qb.andWhere(
        '(u.first_name ILIKE :search OR u.last_name ILIKE :search OR u.phone ILIKE :search OR d.car_number ILIKE :search)',
        { search: `%${filters.search}%` },
      );
    }

    const [drivers, total] = await qb.getManyAndCount();
    const enriched = await this.attachDisplayFields(drivers);
    return { drivers: await this.attachLegalBriefs(enriched), total, page, limit };
  }

  /**
   * Ro'yxatdagi har haydovchiga `legal: { eligible, blocking, issueCount }`
   * (VMQ 200) — bitta guruhlangan hisob (`DriverLegalService.summarizeMany`),
   * N+1 emas. Hisob xato bersa ro'yxat buzilmaydi: `legal: null`.
   */
  private async attachLegalBriefs(drivers: Driver[]): Promise<Driver[]> {
    let briefs = new Map<string, DriverLegalBrief>();
    try {
      briefs = (await this.legalGate?.summarizeMany(drivers)) ?? briefs;
    } catch (err) {
      this.logger.warn(`Haydovchilar huquqiy xulosasi hisoblanmadi: ${(err as Error).message}`);
    }
    return drivers.map((driver) =>
      Object.assign(driver, { legal: briefs.get(driver.id) ?? null }),
    );
  }
}
