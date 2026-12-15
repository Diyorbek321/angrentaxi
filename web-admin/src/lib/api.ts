import axios from 'axios';
import type { IncidentSettingsValues } from './incident-settings';
import type { ComplaintSettingsValues } from './complaint-settings';
import type { SafetyPolicyValues } from './safety-policy-settings';
import { attachAuthInterceptor } from './session';
import { t } from '@/locales';
import { getLocale } from '@/lib/i18n/core';
import type { DriverLegalBrief } from './compliance-api';
import type { FunnelReport } from './funnel';

/**
 * Requests go to this app's own /api/proxy, not to the backend directly. The
 * route handler there reads the httpOnly session cookie and adds the Bearer
 * header server-side, which is what keeps the token out of reach of page scripts.
 *
 * The backend host is therefore a *server* setting now (API_URL /
 * NEXT_PUBLIC_API_URL, resolved in lib/server/api-config.ts) and no longer needs
 * to be baked into the browser bundle.
 */
export const API_PROXY_BASE_URL = '/api/proxy';

const api = axios.create({
  baseURL: API_PROXY_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
  // Same-origin now, so the session cookie rides along automatically.
  withCredentials: true,
});

// Server xatolari panel tilida keladi (brauzer tilidan qat'i nazar) —
// til har so'rovda o'qiladi, chunki foydalanuvchi uni sahifada almashtiradi.
api.interceptors.request.use((request) => {
  request.headers.set('Accept-Language', getLocale());
  return request;
});

// Handles 401 → single-flight refresh → retry. See lib/session.ts for why the
// refresh must never run more than once at a time.
attachAuthInterceptor(api);

export default api;

// ─── Type-safe API helpers ─────────────────────────────────────────

export interface PaginatedResponse<T> {
  data: T[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
}

export interface ApiResponse<T> {
  success: boolean;
  data: T;
  message?: string;
}

// ─── Auth ──────────────────────────────────────────────────────────

export const authApi = {
  sendOtp: (phone: string) =>
    api.post<ApiResponse<{ message: string; code?: string }>>('/auth/send-otp', { phone }),

  /**
   * Verified through our own route handler, not the backend.
   *
   * That handler turns the token pair into httpOnly cookies; calling the backend
   * from here would hand the tokens back to page JS, which is precisely what we
   * are removing. Only the profile comes back.
   */
  verifyOtp: async (phone: string, code: string): Promise<AdminUser> => {
    const res = await fetch('/api/auth/login', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ phone, code }),
      credentials: 'same-origin',
    });

    const payload = (await res.json().catch(() => null)) as
      | { data?: { user?: AdminUser }; message?: string }
      | null;

    if (!res.ok || !payload?.data?.user) {
      throw new Error(payload?.message || t().shell.wrongCode);
    }

    return payload.data.user;
  },

  getMe: () => api.get<ApiResponse<AdminUser>>('/users/me'),

  /**
   * Revokes the refresh token server-side and clears the cookies. The refresh
   * token is not readable here, so this cannot be a plain backend call any more.
   */
  logout: () =>
    fetch('/api/auth/logout', { method: 'POST', credentials: 'same-origin' }).catch(() => {}),
};

// ─── Users ────────────────────────────────────────────────────────

export type Permission =
  | 'dispatch'
  | 'drivers_view'
  | 'drivers_approve'
  | 'drivers_finance'
  | 'tariffs_manage'
  | 'promo_manage'
  | 'bonuses_view'
  | 'support_manage'
  | 'withdrawals_view'
  | 'withdrawals_approve'
  | 'users_view';

export const ALL_PERMISSIONS: Permission[] = [
  'dispatch',
  'drivers_view',
  'drivers_approve',
  'drivers_finance',
  'tariffs_manage',
  'promo_manage',
  'bonuses_view',
  'support_manage',
  'withdrawals_view',
  'withdrawals_approve',
  'users_view',
];

export const PERMISSION_LABELS: Record<Permission, string> = {
  dispatch: 'Dispatch (live monitor, exceptions, override, audit log)',
  drivers_view: 'View driver roster',
  drivers_approve: 'Approve driver KYC',
  drivers_finance: "Adjust driver balance / commission rate",
  tariffs_manage: 'Propose tariff changes, surge, view commission setting',
  promo_manage: 'View & create promo codes',
  bonuses_view: 'View bonus rules/progress',
  support_manage: 'Support threads',
  withdrawals_view: 'View withdrawal payout queue',
  withdrawals_approve: 'Approve / reject / mark paid withdrawals (money out)',
  users_view: 'View general user list',
};

export interface User {
  id: string;
  phone: string;
  firstName: string;
  lastName: string;
  role: string;
  status: 'active' | 'blocked';
  blockReason?: string | null;
  createdAt: string;
  totalOrders?: number;
  permissions?: Permission[];
}

export interface AdminUser {
  id: string;
  phone: string;
  firstName: string;
  lastName: string;
  role: string;
}

export const usersApi = {
  getAll: (params: { page?: number; limit?: number; search?: string; role?: string }) =>
    api.get<ApiResponse<{ users: User[]; total: number; page: number; limit: number }>>('/users', { params }),

  getById: (id: string) => api.get<ApiResponse<User>>(`/users/${id}`),

  block: (id: string, reason: string) => api.patch<ApiResponse<User>>(`/users/${id}/block`, { reason }),

  unblock: (id: string) => api.patch<ApiResponse<User>>(`/users/${id}/unblock`),

  updatePermissions: (id: string, permissions: Permission[]) =>
    api.patch<ApiResponse<User>>(`/users/${id}/permissions`, { permissions }),
};

// ─── Drivers ──────────────────────────────────────────────────────

export interface Driver {
  id: string;
  userId: string;
  phone: string;
  firstName: string;
  lastName: string;
  status: string;
  blockReason?: string | null;
  isOnline: boolean;
  rating: number;
  totalTrips: number;
  carModel: string;
  carNumber: string;
  carColor?: string;
  licenseNumber?: string;
  /** Kuryer transporti (migr 059): foot | bicycle | moto | car. `null` — taksi haydovchi. */
  courierTransport?: CourierTransport | null;
  /**
   * NOT returned by GET /drivers or /drivers/:id — the driver profile entity
   * has no createdAt. Registration date lives on the nested `user`; read it
   * with `driverRegisteredAt()` (lib/driver.ts).
   */
  createdAt?: string;
  /** Nested account row the backend embeds; only what the panel reads. */
  user?: { createdAt?: string | null } | null;
  /** @deprecated Qaror va ko'rsatish uchun `walletBalance` ishlating. */
  balance?: number;
  /**
   * Haydovchining HAQIQIY pul holati — tranzaksiyalar daftaridan
   * hisoblanadi. Manfiy bo'lishi mumkin: bu haydovchining platformaga
   * qarzi (asosan naqd safarlar komissiyasi).
   *
   * ⚠️ `balance` ustunidan FARQ QILADI va aynan shuni ko'rsatish kerak.
   * Ustun yechib olingan pulni hisobga olmaydi (yechish faqat daftarni
   * debetlaydi), ya'ni birinchi yechishdan keyin u haqiqiy qoldiqdan
   * ajralib ketadi. Ustunni ko'rsatish operator bilan haydovchiga ikki
   * xil raqam berardi.
   */
  walletBalance?: number;
  commissionRate?: number | null;
  /** Huquqiy talablar qisqa xulosasi (`GET /drivers`, §22); `null` — hisoblab bo'lmadi. */
  legal?: DriverLegalBrief | null;
}

export interface DriverTrip {
  id: string;
  pickupAddress: string | null;
  dropoffAddress: string | null;
  estimatedPrice: number;
  finalPrice: number | null;
  status: string;
  createdAt: string;
}

export const driversApi = {
  getAll: (params: {
    page?: number;
    limit?: number;
    search?: string;
    status?: string;
    isOnline?: boolean;
  }) => api.get<ApiResponse<{ drivers: Driver[]; total: number; page: number; limit: number }>>('/drivers', { params }),

  getById: (id: string) => api.get<ApiResponse<Driver>>(`/drivers/${id}`),

  getTrips: (id: string, params: { page?: number; limit?: number }) =>
    api.get<ApiResponse<{ orders: Order[]; total: number; page: number; limit: number }>>(`/orders/history`, { params }),

  approve: (id: string) => api.patch<ApiResponse<Driver>>(`/drivers/${id}/approve`),

  // Note: takes the driver's userId, not the driver profile id — blocking is
  // a User-level action (/users/:id/block), a different id than /drivers/:id.
  block: (userId: string, reason: string) => api.patch<ApiResponse<User>>(`/users/${userId}/block`, { reason }),

  unblock: (userId: string) => api.patch<ApiResponse<User>>(`/users/${userId}/unblock`),

  // amount may be negative for a manual correction; positive tops up the balance.
  addFunds: (id: string, amount: number, note: string) =>
    api.patch<ApiResponse<Driver>>(`/drivers/${id}/balance`, { amount, note }),

  setCommissionRate: (id: string, commissionRate: number | null) =>
    api.patch<ApiResponse<Driver>>(`/drivers/${id}/commission-rate`, { commissionRate }),
};

// ─── Withdrawals (payout queue — driver, Market vendor, Eats restaurant) ──

export type WithdrawalStatus = 'pending' | 'approved' | 'rejected' | 'paid';
export type WithdrawalOwnerType = 'driver' | 'vendor' | 'restaurant';

export interface WithdrawalRequest {
  id: string;
  driverId: string;
  driver: User;
  ownerType: WithdrawalOwnerType;
  amount: number;
  status: WithdrawalStatus;
  payoutDestination: string;
  requestedAt: string;
  processedAt: string | null;
  adminNote: string | null;
}

export const withdrawalsApi = {
  getAll: (params: { page?: number; limit?: number; status?: WithdrawalStatus } = {}) =>
    api.get<
      ApiResponse<{ withdrawals: WithdrawalRequest[]; total: number; page: number; limit: number }>
    >('/payments/withdrawals', { params }),

  process: (id: string, status: WithdrawalStatus, adminNote?: string) =>
    api.patch<ApiResponse<WithdrawalRequest>>(`/payments/wallet/withdrawals/${id}`, {
      status,
      adminNote,
    }),
};

// ─── Settings ─────────────────────────────────────────────────────

/** Hodisa siyosati raqamlari — lib/incident-settings.ts (INCIDENT-POLICY §1–§2). */
export interface GlobalSettings extends IncidentSettingsValues, ComplaintSettingsValues, SafetyPolicyValues {
  platformName: string;
  supportPhone: string;
  supportEmail: string;
  maintenanceMode: boolean;
  /** Naqd ovqat/market buyurtmasi chegarasi, so'm. 0 — cheklanmagan. */
  maxCashVendorOrder: number;
  /** Ovqat/market yetkazish haqi, so'm. */
  deliveryFee: number;
  /** Bepul yetkazish chegarasi, so'm (aksiyadan keyingi tovar summasi); 0 — o'chiq. */
  freeDeliveryFrom: number;
  /** Yetkazish vaqti oralig'i, daqiqa (5–240, eng kami ≤ eng ko'pi). */
  deliveryEtaMinMinutes: number;
  deliveryEtaMaxMinutes: number;
}

export const settingsApi = {
  getCommission: () => api.get<ApiResponse<{ defaultCommissionRate: number }>>('/settings/commission'),
  setCommission: (defaultCommissionRate: number) =>
    api.patch<ApiResponse<{ defaultCommissionRate: number }>>('/settings/commission', { defaultCommissionRate }),
  getGlobal: () => api.get<ApiResponse<GlobalSettings>>('/settings/global'),
  updateGlobal: (dto: Partial<GlobalSettings>) =>
    api.patch<ApiResponse<GlobalSettings>>('/settings/global', dto),
};

// ─── Push notifications (broadcast) ────────────────────────────────

export type BroadcastAudience = 'all' | 'customers' | 'drivers';

export interface PushBroadcast {
  id: string;
  title: string;
  body: string;
  titleRu: string | null;
  bodyRu: string | null;
  audience: BroadcastAudience;
  sentCount: number;
  createdAt: string;
}

/** Ruscha maydonlar bo'sh bo'lsa, ruscha foydalanuvchilar o'zbekcha matnni oladi. */
export interface BroadcastInput {
  title: string;
  body: string;
  titleRu?: string;
  bodyRu?: string;
  audience: BroadcastAudience;
}

export const broadcastApi = {
  send: (input: BroadcastInput) =>
    api.post<ApiResponse<PushBroadcast>>('/notifications/broadcast', input),
  getHistory: (page = 1, limit = 20) =>
    api.get<ApiResponse<{ broadcasts: PushBroadcast[]; total: number; page: number; limit: number }>>(
      '/notifications/broadcast/history',
      { params: { page, limit } }
    ),
};

// ─── Content moderation ─────────────────────────────────────────────

export interface ModeratedProduct {
  id: string;
  name: string;
  price: number;
  status: string;
  imageKey?: string | null;
  store?: { name: string };
}

export interface ModeratedDish {
  id: string;
  name: string;
  price: number;
  isAvailable: boolean;
  imageKey?: string | null;
  restaurant?: { name: string };
}

export interface ModerationQuery {
  page: number;
  limit: number;
  search?: string;
}

export const moderationApi = {
  /** Server sahifalaydi va qidiradi (nomi yoki do'kon nomi). */
  getProducts: (params: ModerationQuery) =>
    api.get<ApiResponse<{ products: ModeratedProduct[]; total: number; page: number; limit: number }>>(
      '/market/admin/products',
      { params }
    ),
  deleteProduct: (id: string) =>
    api.delete<ApiResponse<{ deleted: boolean; hidden: boolean }>>(`/market/admin/products/${id}`),
  getDishes: (params: ModerationQuery) =>
    api.get<ApiResponse<{ dishes: ModeratedDish[]; total: number; page: number; limit: number }>>(
      '/food/admin/dishes',
      { params }
    ),
  deleteDish: (id: string) => api.delete<ApiResponse<void>>(`/food/admin/dishes/${id}`),
};

// ─── Driver documents & periodic verification ─────────────────────

export interface PendingKycDocument {
  id: string;
  driverId: string;
  driverName: string | null;
  driverPhone: string | null;
  documentType: string;
  uploadedAt: string;
}

export interface PendingVerification {
  id: string;
  driverId: string;
  driverName: string | null;
  driverPhone: string | null;
  code: string;
  label: string;
  kind: 'document' | 'photo';
  submittedAt: string;
}

export interface VehicleFields {
  carModel: string | null;
  carNumber: string | null;
  licensePlate: string | null;
  carYear: number | null;
  vehicleType: string | null;
}

export interface PendingVehicleChange {
  id: string;
  driverId: string;
  driverName: string | null;
  driverPhone: string | null;
  previous: VehicleFields;
  proposed: VehicleFields;
  createdAt: string;
}

export const driverReviewApi = {
  pendingVehicleChanges: () =>
    api.get<ApiResponse<PendingVehicleChange[]>>('/drivers/vehicle-changes/pending'),
  reviewVehicleChange: (id: string, body: { approved: boolean; note?: string }) =>
    api.patch<ApiResponse<unknown>>(`/drivers/vehicle-changes/${id}/review`, body),
  pendingDocuments: () => api.get<ApiResponse<PendingKycDocument[]>>('/drivers/documents/pending'),
  reviewDocument: (id: string, body: { status: 'approved' | 'rejected'; reason?: string }) =>
    api.patch<ApiResponse<unknown>>(`/drivers/documents/${id}/review`, body),
  pendingVerifications: () => api.get<ApiResponse<PendingVerification[]>>('/drivers/verification/pending'),
  reviewVerification: (
    id: string,
    body: { approved: boolean; rejectionReason?: string; validUntil?: string }
  ) => api.patch<ApiResponse<unknown>>(`/drivers/verification/${id}/review`, body),
  /** Binary file through the proxy; the backend checks the reviewer's role. */
  documentFile: (id: string) =>
    api.get<Blob>(`/drivers/documents/${id}/file`, { responseType: 'blob' }),
  verificationFile: (id: string) =>
    api.get<Blob>(`/drivers/verification/${id}/file`, { responseType: 'blob' }),
};

// ─── Orders ───────────────────────────────────────────────────────

export interface GeoPoint {
  type: 'Point';
  coordinates: [number, number]; // [lng, lat]
}

export interface Order {
  id: string;
  passenger: {
    id: string;
    phone: string;
    firstName: string;
    lastName: string;
  };
  driver?: {
    id: string;
    phone: string;
    firstName: string;
    lastName: string;
    carModel: string;
    carNumber: string;
    rating?: number;
  };
  pickupAddress: string | null;
  dropoffAddress: string | null;
  pickupLocation: GeoPoint;
  dropoffLocation: GeoPoint;
  status: string;
  estimatedPrice: number;
  finalPrice: number | null;
  paymentMethod: string;
  tariff: {
    id: string;
    name: string;
  };
  createdAt: string;
  completedAt?: string;
  cancelReason?: string;
}

export const ordersApi = {
  getAll: (params: {
    page?: number;
    limit?: number;
    status?: string;
    search?: string;
    from?: string;
    to?: string;
  }) => api.get<ApiResponse<{ orders: Order[]; total: number; page: number; limit: number }>>('/orders', { params }),

  getById: (id: string) => api.get<ApiResponse<Order>>(`/orders/${id}`),

  cancel: (id: string, reason: string) =>
    api.patch<ApiResponse<Order>>(`/orders/${id}/cancel`, { reason }),
};

// ─── Tariffs ──────────────────────────────────────────────────────

export interface Tariff {
  id: string;
  name: string;
  description?: string;
  basePrice: number;
  pricePerKm: number;
  /** Taksometr km narxi; `null` — oddiy [pricePerKm] ishlatiladi. */
  meteredPricePerKm: number | null;
  pricePerMin: number;
  minPrice: number;
  maxPrice: number | null;
  surgeMultiplier: number;
  isActive: boolean;
  createdAt: string;
  updatedAt: string;
}

export interface TariffCreateInput {
  name: string;
  description?: string;
  basePrice: number;
  pricePerKm: number;
  meteredPricePerKm: number | null;
  pricePerMin: number;
  minPrice: number;
  maxPrice?: number;
  isActive?: boolean;
}

export const tariffsApi = {
  // Admin needs inactive and non-taxi tariffs too — '/tariffs' is the public, active-taxi list.
  getAll: () => api.get<ApiResponse<Tariff[]>>('/tariffs/all'),

  getById: (id: string) => api.get<ApiResponse<Tariff>>(`/tariffs/${id}`),

  create: (data: TariffCreateInput) => api.post<ApiResponse<Tariff>>('/tariffs', data),

  update: (id: string, data: Partial<TariffCreateInput>) =>
    api.patch<ApiResponse<Tariff>>(`/tariffs/${id}`, data),

  toggleActive: (id: string, isActive: boolean) =>
    api.patch<ApiResponse<Tariff>>(`/tariffs/${id}`, { isActive }),

  setSurge: (id: string, multiplier: number) =>
    api.patch<ApiResponse<Tariff>>(`/tariffs/${id}/surge`, { multiplier }),

  delete: (id: string) => api.delete<ApiResponse<void>>(`/tariffs/${id}`),
};

// ─── Reports ──────────────────────────────────────────────────────

export interface ReportStats {
  totalRevenue: number;
  totalOrders: number;
  avgOrderValue: number;
  totalDrivers: number;
  activeDrivers: number;
  newUsers: number;
}

export interface RevenueDataPoint {
  date: string;
  revenue: number;
  orders: number;
}

export interface TopDriver {
  id: string;
  firstName: string;
  lastName: string;
  phone: string;
  totalTrips: number;
  totalRevenue: number;
  rating: number;
}

export interface ReportData {
  stats: ReportStats;
  revenueChart: RevenueDataPoint[];
  topDrivers: TopDriver[];
}

export const reportsApi = {
  getData: (params: { from: string; to: string }) =>
    api.get<ApiResponse<ReportData>>('/orders/reports', { params }),

  exportCsv: (params: { from: string; to: string }) =>
    api.get('/orders/reports', { params, responseType: 'blob' }),
};

export const funnelApi = {
  get: (params: { from: string; to: string }) =>
    api.get<ApiResponse<FunnelReport>>('/analytics/funnel', { params }),
};

// ─── Dashboard ────────────────────────────────────────────────────

export interface DashboardStats {
  totalUsers: number;
  activeDrivers: number;
  ordersToday: number;
  revenueToday: number;
  pendingDriverApprovals: number;
  onlineDrivers: number;
}

export const dashboardApi = {
  getStats: () => api.get<ApiResponse<DashboardStats>>('/orders/stats'),
};

// ─── Promo Codes ──────────────────────────────────────────────────

export interface PromoCode {
  id: string;
  code: string;
  discountPercent: number | null;
  discountFixed: number | null;
  maxUses: number | null;
  usedCount: number;
  minOrderAmount: number;
  expiresAt: string | null;
  isActive: boolean;
  createdAt: string;
  /** Spec v5 §2: qaysi xizmatlarda amal qiladi; `null`/yo'q = hammasi. */
  serviceTypes?: string[] | null;
}

export interface CreatePromoCodePayload {
  code: string;
  discountPercent?: number;
  discountFixed?: number;
  maxUses?: number;
  minOrderAmount?: number;
  expiresAt?: string;
  /** Faqat tanlov bo'lsa yuboriladi — lib/promo-service-types.ts `serviceTypesPayload`. */
  serviceTypes?: string[];
}

export const promoCodesApi = {
  getAll: () => api.get<ApiResponse<PromoCode[]>>('/promo-codes'),

  create: (payload: CreatePromoCodePayload) => api.post<ApiResponse<PromoCode>>('/promo-codes', payload),

  deactivate: (id: string) => api.delete<ApiResponse<PromoCode>>(`/promo-codes/${id}`),
};

// ─── Tariff Change Requests ───────────────────────────────────────

export type TariffChangeAction = 'create' | 'update';
export type TariffChangeRequestStatus = 'pending' | 'approved' | 'rejected';

export interface TariffChangeRequest {
  id: string;
  action: TariffChangeAction;
  tariffId: string | null;
  proposedChanges: Record<string, unknown>;
  previousValues: Record<string, unknown> | null;
  status: TariffChangeRequestStatus;
  proposedBy: string;
  reviewNote: string | null;
  createdAt: string;
}

export const tariffChangeRequestsApi = {
  getAll: (status?: TariffChangeRequestStatus) =>
    api.get<ApiResponse<TariffChangeRequest[]>>('/tariff-change-requests', {
      params: status ? { status } : undefined,
    }),

  getById: (id: string) =>
    api.get<ApiResponse<TariffChangeRequest>>(`/tariff-change-requests/${id}`),

  approve: (id: string, reviewNote?: string) =>
    api.patch<ApiResponse<TariffChangeRequest>>(`/tariff-change-requests/${id}/approve`, {
      reviewNote,
    }),

  reject: (id: string, reviewNote?: string) =>
    api.patch<ApiResponse<TariffChangeRequest>>(`/tariff-change-requests/${id}/reject`, {
      reviewNote,
    }),
};

// ─── Driver Bonus Rules ───────────────────────────────────────────

export type BonusRuleType = 'trip_count' | 'weekly_goal';
export type BonusRuleStatus = 'active' | 'inactive';

export interface BonusRule {
  id: string;
  name: string;
  ruleType: BonusRuleType;
  tripThreshold: number;
  bonusAmount: number;
  serviceType: string | null;
  status: BonusRuleStatus;
  createdAt: string;
}

export interface BonusRuleCreateInput {
  name: string;
  ruleType: BonusRuleType;
  tripThreshold: number;
  bonusAmount: number;
  serviceType?: string;
}

export const bonusRulesApi = {
  getAll: () => api.get<ApiResponse<BonusRule[]>>('/driver-bonus-rules'),

  create: (data: BonusRuleCreateInput) =>
    api.post<ApiResponse<BonusRule>>('/driver-bonus-rules', data),

  update: (id: string, data: Partial<BonusRuleCreateInput & { status: BonusRuleStatus }>) =>
    api.patch<ApiResponse<BonusRule>>(`/driver-bonus-rules/${id}`, data),
};

// ─── Vendors (Market stores + Restaurants) ───────────────────────

export interface StoreVendor {
  id: string;
  name: string;
  phone: string | null;
  address: string | null;
  lat: number | null;
  lng: number | null;
  status: 'active' | 'closed';
  owner: { phone: string; firstName: string | null; lastName: string | null };
  /** Sotuvchining STIR'i (9 raqam) — fiskal chek komitenti. Sotuvchi o'zi kiritadi. */
  tin?: string | null;
  createdAt: string;
}

export interface RestaurantVendor {
  id: string;
  name: string;
  phone: string | null;
  address: string | null;
  lat: number | null;
  lng: number | null;
  status: 'active' | 'closed';
  owner: { phone: string; firstName: string | null; lastName: string | null };
  /** Sotuvchining STIR'i (9 raqam) — fiskal chek komitenti. Sotuvchi o'zi kiritadi. */
  tin?: string | null;
  createdAt: string;
}

export interface CreateStoreVendorInput {
  phone: string;
  firstName?: string;
  lastName?: string;
  storeName: string;
  storeAddress?: string;
  storePhone?: string;
  lat?: number;
  lng?: number;
}

export interface CreateRestaurantVendorInput {
  phone: string;
  firstName?: string;
  lastName?: string;
  restaurantName: string;
  restaurantAddress?: string;
  restaurantPhone?: string;
  lat?: number;
  lng?: number;
}

export const marketAdminApi = {
  getAll: () => api.get<ApiResponse<StoreVendor[]>>('/market/admin/stores'),
  create: (data: CreateStoreVendorInput) =>
    api.post<ApiResponse<StoreVendor>>('/market/admin/stores', data),
  setStatus: (id: string, status: 'active' | 'closed') =>
    api.patch<ApiResponse<StoreVendor>>(`/market/admin/stores/${id}/status`, { status }),
  /** Admin: STIR (9 raqam) yoki `null` — tozalash. Audit `vendor.tin_update` (§23). */
  setTin: (id: string, tin: string | null) =>
    api.patch<ApiResponse<StoreVendor>>(`/market/admin/stores/${id}/tin`, { tin }),
};

export const foodAdminApi = {
  getAll: () => api.get<ApiResponse<RestaurantVendor[]>>('/food/admin/restaurants'),
  create: (data: CreateRestaurantVendorInput) =>
    api.post<ApiResponse<RestaurantVendor>>('/food/admin/restaurants', data),
  setStatus: (id: string, status: 'active' | 'closed') =>
    api.patch<ApiResponse<RestaurantVendor>>(`/food/admin/restaurants/${id}/status`, { status }),
  /** Admin: STIR (9 raqam) yoki `null` — tozalash. Audit `vendor.tin_update` (§23). */
  setTin: (id: string, tin: string | null) =>
    api.patch<ApiResponse<RestaurantVendor>>(`/food/admin/restaurants/${id}/tin`, { tin }),
};

// ─── Ads (home-screen banners) ────────────────────────────────────

export type AdLinkType = 'none' | 'restaurant' | 'store' | 'url';

export interface AdBanner {
  id: string;
  title: string;
  linkType: AdLinkType;
  linkTarget: string | null;
  startsAt: string | null;
  endsAt: string | null;
  isActive: boolean;
  sortOrder: number;
  impressions: number;
  clicks: number;
  createdAt: string;
  updatedAt: string;
}

/** Bannerning bir kuni (Toshkent sanasi, `YYYY-MM-DD`). */
export interface AdDailyRow {
  day: string;
  impressions: number;
  clicks: number;
}

export type UpdateAdBannerInput = Partial<
  Pick<AdBanner, 'title' | 'linkType' | 'linkTarget' | 'startsAt' | 'endsAt' | 'isActive' | 'sortOrder'>
>;

export const adsApi = {
  getAll: () => api.get<ApiResponse<AdBanner[]>>('/ads'),

  /**
   * Multipart. Content-Type ATAYLAB `multipart/form-data`: instansiyaning
   * standart `application/json` sarlavhasi bilan axios FormData'ni JSON'ga
   * aylantirib yuborardi. Brauzer boundary'ni o'zi qo'shadi.
   */
  create: (form: FormData) =>
    api.post<ApiResponse<AdBanner>>('/ads', form, {
      headers: { 'Content-Type': 'multipart/form-data' },
    }),

  update: (id: string, data: UpdateAdBannerInput) =>
    api.patch<ApiResponse<AdBanner>>(`/ads/${id}`, data),

  remove: (id: string) => api.delete(`/ads/${id}`),

  /** Oxirgi [days] kun, eskisidan boshlab; jim kunlar 0 bilan keladi. */
  daily: (id: string, days = 30) =>
    api.get<ApiResponse<AdDailyRow[]>>(`/ads/${id}/daily`, { params: { days } }),

  /** `<img src>` uchun — backend'da ochiq, proksi orqali shu origin'dan. */
  imageUrl: (id: string) => `${API_PROXY_BASE_URL}/ads/${id}/image`,
};

export type CourierTransport = 'foot' | 'bicycle' | 'moto' | 'car';
