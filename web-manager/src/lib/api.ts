import axios, { AxiosInstance, AxiosRequestConfig } from 'axios';
import { OrderStatus, PaymentMethod } from './constants';
import { attachAuthInterceptor } from './session';
import type { TripOptionFees } from './trip-option-fees';
import type { DeliveryFailureReason, PendingRefund, StuckDelivery } from './delivery-incident';
export type { DeliveryFailureReason, PendingRefund, StuckDelivery } from './delivery-incident';
import { getLocale } from './i18n/core';
import { t } from '@/locales';

// ─── Entity Types ───────────────────────────────────────────────────────────

export interface Coordinates {
  lat: number;
  lng: number;
}

export interface Passenger {
  id: string;
  name: string;
  phone: string;
  createdAt: string;
}

export interface Driver {
  id: string;
  name: string;
  phone: string;
  carNumber: string;
  carModel: string;
  rating: number;
  status: string;
  currentOrderId: string | null;
  lastSeen: string;
  location?: Coordinates;
}

export interface Tariff {
  id: string;
  name: string;
  basePrice: number;
  pricePerKm: number;
  /** Taksometr km narxi; `null` — oddiy [pricePerKm] ishlatiladi. */
  meteredPricePerKm: number | null;
  pricePerMin: number;
  minPrice: number;
  maxPrice: number | null;
  surgeMultiplier: number;
  isActive: boolean;
}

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

export interface ProposeTariffChangePayload {
  action: TariffChangeAction;
  tariffId?: string;
  proposedChanges: Record<string, unknown>;
}

export type BonusRuleType = 'trip_count' | 'weekly_goal';
export type BonusRuleStatus = 'active' | 'inactive';

export interface DriverBonusRule {
  id: string;
  name: string;
  ruleType: BonusRuleType;
  tripThreshold: number;
  bonusAmount: number;
  serviceType: string | null;
  status: BonusRuleStatus;
  createdAt: string;
}

export interface DriverBonusProgress {
  ruleId: string;
  name: string;
  ruleType: BonusRuleType;
  tripThreshold: number;
  bonusAmount: number;
  currentCount: number;
}

export interface GeoPoint {
  type: 'Point';
  coordinates: [number, number]; // [lng, lat]
}

export interface Order {
  id: string;
  passengerId: string;
  passenger: Passenger;
  driverId: string | null;
  driver: Driver | null;
  tariffId: string;
  tariff: Tariff;
  status: OrderStatus;
  paymentMethod: PaymentMethod;
  pickupAddress: string | null;
  dropoffAddress: string | null;
  pickupLocation: GeoPoint;
  dropoffLocation: GeoPoint;
  estimatedPrice: number;
  finalPrice: number | null;
  note: string | null;
  // 'taxi' | 'cargo' | 'food' | 'market' | 'parcel' | 'intercity'; details carry the
  // vertical's payload (for a parcel: recipient and item — see lib/parcel.ts).
  serviceType?: string;
  details?: Record<string, unknown> | null;
  createdAt: string;
  updatedAt: string;
  // Not tracked as separate columns on the backend today — always absent;
  // consumers must treat these as optional and fall back to createdAt/status.
  acceptedAt?: string | null;
  startedAt?: string | null;
  completedAt?: string | null;
  cancelledAt?: string | null;
  // Yetkazish hodisalari (INCIDENT-POLICY §2) — holatni lib/delivery-incident.ts chiqaradi.
  dropoffArrivedAt?: string | null;
  deliveryFailedAt?: string | null;
  deliveryFailureReason?: DeliveryFailureReason | null;
  deliveryOutcome?: 'returned' | null;
  returnedAt?: string | null;
  // Taksi: bekor qilish, kelmaslik, uzilish (INCIDENT-POLICY §5, migratsiya 052).
  cancelReason?: string | null;
  cancelledBy?: 'passenger' | 'driver' | 'manager' | 'system' | null;
  cancellationFee?: number | null;
  tripOutcome?: 'interrupted' | null;
  interruptReason?: 'accident' | 'breakdown' | 'other' | null;
}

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

export interface LoginResponse {
  /**
   * No `token` field any more — it is set as an httpOnly cookie by
   * /api/auth/login and is intentionally not visible to this code.
   */
  user: {
    id: string;
    phone: string;
    firstName: string | null;
    lastName: string | null;
    role: string;
  };
}

export interface CreateOrderPayload {
  passengerPhone: string;
  passengerName?: string;
  pickupAddress?: string;
  pickupLat: number;
  pickupLng: number;
  dropoffAddress?: string;
  dropoffLat: number;
  dropoffLng: number;
  tariffId: string;
  paymentMethod: PaymentMethod;
  note?: string;
}

export interface CalculatePricePayload {
  tariffId: string;
  distanceKm: number;
  durationMin: number;
}

export interface CalculatePriceResponse {
  price: number;
  tariffId: string;
  distanceKm: number;
  durationMin: number;
}

export interface OrderFilters {
  status?: OrderStatus | OrderStatus[];
  page?: number;
  limit?: number;
  search?: string;
  dateFrom?: string;
  dateTo?: string;
}

// ─── Axios Instance ──────────────────────────────────────────────────────────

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

export function createApiClient(config: AxiosRequestConfig = {}): AxiosInstance {
  const client = axios.create({
    baseURL: API_PROXY_BASE_URL,
    timeout: 15000,
    headers: {
      'Content-Type': 'application/json',
    },
    // Same-origin now, so the session cookie rides along automatically.
    withCredentials: true,
    ...config,
  });

  // Server xatolari panel tilida keladi (brauzer tilidan qat'i nazar) —
  // til har so'rovda o'qiladi, chunki foydalanuvchi uni sahifada almashtiradi.
  client.interceptors.request.use((request) => {
    request.headers.set('Accept-Language', getLocale());
    return request;
  });
  attachAuthInterceptor(client);

  return client;
}

export const apiClient = createApiClient();

// ─── Auth ────────────────────────────────────────────────────────────────────

export async function sendOtp(phone: string): Promise<{ message: string; code?: string }> {
  const res = await apiClient.post<ApiResponse<{ message: string; code?: string }>>('/auth/send-otp', { phone });
  return res.data.data;
}

/**
 * Verifies the OTP through our own route handler rather than the backend.
 *
 * That handler is where the tokens are turned into httpOnly cookies; sending the
 * code straight to the backend from here would hand the response — tokens and all
 * — back to page JS, which is exactly what we are trying to avoid.
 */
export async function verifyOtp(phone: string, code: string): Promise<LoginResponse> {
  const res = await fetch('/api/auth/login', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ phone, code }),
    credentials: 'same-origin',
  });

  const payload = (await res.json().catch(() => null)) as
    | { data?: { user?: LoginResponse['user'] }; message?: string }
    | null;

  if (!res.ok || !payload?.data?.user) {
    throw new Error(payload?.message || t().lib.invalidCode);
  }

  return { user: payload.data.user };
}

// ─── Orders ─────────────────────────────────────────────────────────────────

export async function getActiveOrders(): Promise<Order[]> {
  const res = await apiClient.get<ApiResponse<Order[]>>('/orders/active');
  return res.data.data;
}

export async function getOrders(
  filters: OrderFilters = {}
): Promise<PaginatedResponse<Order>> {
  const params: Record<string, unknown> = {};
  if (filters.status) {
    params.status = Array.isArray(filters.status)
      ? filters.status.join(',')
      : filters.status;
  }
  if (filters.page) params.page = filters.page;
  if (filters.limit) params.limit = filters.limit;
  if (filters.search) params.search = filters.search;
  if (filters.dateFrom) params.dateFrom = filters.dateFrom;
  if (filters.dateTo) params.dateTo = filters.dateTo;

  const res = await apiClient.get<
    ApiResponse<{ orders: Order[]; total: number; page: number; limit: number }>
  >('/orders', { params });
  const { orders, total, page, limit } = res.data.data;
  return { data: orders, total, page, limit, totalPages: Math.ceil(total / limit) };
}

export async function getOrderById(id: string): Promise<Order> {
  const res = await apiClient.get<ApiResponse<Order>>(`/orders/${id}`);
  return res.data.data;
}

export async function createOrder(payload: CreateOrderPayload): Promise<Order> {
  const res = await apiClient.post<ApiResponse<Order>>('/orders/dispatch', payload);
  return res.data.data;
}

export async function calculatePrice(
  payload: CalculatePricePayload
): Promise<CalculatePriceResponse> {
  const res = await apiClient.post<ApiResponse<CalculatePriceResponse>>(
    '/orders/calculate-price',
    payload
  );
  return res.data.data;
}

// The backend's `/accept` route is for a driver to accept their own offered
// order via their JWT — a manager assigning a specific driver (first time or
// reassigning) always goes through `/reassign`, which handles both cases.
// This is now an exception path (MatchingService assigns drivers
// automatically in the normal case) — `reason` is required and recorded in
// the backend's dispatch_overrides audit log.
export async function assignDriver(orderId: string, driverId: string, reason: string): Promise<Order> {
  return reassignDriver(orderId, driverId, reason);
}

export async function cancelOrder(orderId: string, reason?: string): Promise<Order> {
  const res = await apiClient.patch<ApiResponse<Order>>(`/orders/${orderId}/cancel`, {
    reason,
  });
  return res.data.data;
}

export async function completeOrder(orderId: string): Promise<Order> {
  // `/complete` is the driver's own route (403 for a dispatcher); this one
  // completes on the assigned driver's behalf, parcel PIN included.
  const res = await apiClient.patch<ApiResponse<Order>>(`/orders/${orderId}/force-complete`);
  return res.data.data;
}

export async function reassignDriver(orderId: string, driverId: string, reason: string): Promise<Order> {
  const res = await apiClient.patch<ApiResponse<Order>>(`/orders/${orderId}/reassign`, {
    driverId,
    reason,
  });
  return res.data.data;
}

/** Dispetcher: yetkazib bo'lmadi → kuryer tovarni qaytaradi. Izoh majburiy (audit). */
export async function markDeliveryFailed(
  orderId: string,
  reason: DeliveryFailureReason,
  note: string,
): Promise<Order> {
  const res = await apiClient.patch<ApiResponse<Order>>(`/orders/${orderId}/manager/delivery-failed`, {
    reason,
    note: note.trim(),
  });
  return res.data.data;
}

/** Dispetcher: tovar jo'natuvchiga qaytib keldi. Izoh majburiy (audit). */
export async function confirmDeliveryReturned(orderId: string, note: string): Promise<Order> {
  const res = await apiClient.patch<ApiResponse<Order>>(`/orders/${orderId}/manager/confirm-returned`, {
    note: note.trim(),
  });
  return res.data.data;
}

export async function getStuckDeliveries(): Promise<StuckDelivery[]> {
  const res = await apiClient.get<ApiResponse<StuckDelivery[]>>('/orders/exceptions/stuck-deliveries');
  return res.data.data;
}

export async function getPendingRefunds(): Promise<PendingRefund[]> {
  const res = await apiClient.get<ApiResponse<PendingRefund[]>>('/delivery/refunds-pending');
  return res.data.data;
}

/** Kartali qaytarish summasi mijozga qo'lda qaytarildi — navbatdan chiqadi. */
export async function markRefundDone(
  kind: PendingRefund['kind'],
  vendorOrderId: string,
  note?: string,
): Promise<void> {
  const text = note?.trim();
  await apiClient.post(`/delivery/refunds/${kind}/${vendorOrderId}/done`, text ? { note: text } : {});
}

export interface DispatchOverride {
  id: string;
  orderId: string;
  performedByUserId: string;
  previousDriverId: string | null;
  newDriverId: string;
  reason: string;
  createdAt: string;
}

export async function getDispatchOverrides(
  page = 1,
  limit = 20
): Promise<{ overrides: DispatchOverride[]; total: number; page: number; limit: number }> {
  const res = await apiClient.get<ApiResponse<{
    overrides: DispatchOverride[];
    total: number;
    page: number;
    limit: number;
  }>>('/orders/dispatch-overrides', { params: { page, limit } });
  return res.data.data;
}

// Orders MatchingService auto-cancelled after its search window (see
// MatchingService.NO_DRIVER_TIMEOUT_MS) — read-only: a cancelled order can't
// be reassigned, the remedy is a fresh manual order via Create Order.
export async function getNoDriversFoundExceptions(
  page = 1,
  limit = 20
): Promise<PaginatedResponse<Order>> {
  const res = await apiClient.get<
    ApiResponse<{ orders: Order[]; total: number; page: number; limit: number }>
  >('/orders/exceptions/no-drivers-found', { params: { page, limit } });
  const { orders, total, page: p, limit: l } = res.data.data;
  return { data: orders, total, page: p, limit: l, totalPages: Math.ceil(total / l) };
}

// ─── Safety / SOS ────────────────────────────────────────────────────────────

/** `system` — safar xavfsizligi monitori: yoʻlovchi soʻrovga javob bermadi. */
export type SosReporterRole = 'passenger' | 'driver' | 'system';
export type SosAlertStatus = 'active' | 'resolved';

export interface SosAlert {
  id: string;
  orderId: string;
  reportedByUserId: string;
  reportedByRole: SosReporterRole;
  lat: number;
  lng: number;
  status: SosAlertStatus;
  createdAt: string;
  resolvedAt: string | null;
  /** Kim yopdi va izoh (INCIDENT-POLICY §4, migratsiya 051). */
  resolvedBy?: string | null;
  resolutionNote?: string | null;
}

export async function getActiveSosAlerts(): Promise<SosAlert[]> {
  const res = await apiClient.get<ApiResponse<SosAlert[]>>('/sos/active');
  return res.data.data;
}

/** Izoh MAJBURIY (backend 3..500 belgi) — `lib/safety.ts#sosNoteError`. */
export async function resolveSosAlert(id: string, note: string): Promise<SosAlert> {
  const res = await apiClient.patch<ApiResponse<SosAlert>>(`/sos/${id}/resolve`, { note: note.trim() });
  return res.data.data;
}

export async function getSosTodaySummary(): Promise<{ resolvedToday: number; stillOpen: number }> {
  const res = await apiClient.get<ApiResponse<{ resolvedToday: number; stillOpen: number }>>(
    '/sos/today-summary'
  );
  return res.data.data;
}

// ─── Dashboard stats (Manager Overview) ─────────────────────────────────────

export interface DashboardStats {
  totalUsers: number;
  totalOrders: number;
  ordersToday: number;
  completedToday: number;
  revenueToday: number;
  avgTripPriceToday: number;
  cancellationRateToday: number;
  newCustomersToday: number;
  activeDrivers: number;
  onlineDrivers: number;
  pendingDriverApprovals: number;
}

export async function getDashboardStats(): Promise<DashboardStats> {
  const res = await apiClient.get<ApiResponse<DashboardStats>>('/orders/stats');
  return res.data.data;
}

// ─── Driver roster (full profile, not the live-status shape above) ─────────

export interface DriverProfile {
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
  createdAt: string;
  // Only meaningful when the caller has the drivers_finance permission —
  // present on the API response regardless, but the UI only shows/edits
  // these when that permission is granted (see getCurrentUserProfile).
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
  // Self-reported at application time; null until the driver enters it.
  carYear?: number | null;
  // Highest Tariff.tier (1 = Start ... 5 = Biznes) this driver may be
  // matched against — set by a manager/admin after reviewing the car.
  approvedTariffTier: number;
  /**
   * Huquqiy talablar qisqa xulosasi (`GET /drivers`, §22). `null` — backend
   * hisoblay olmadi. Boshqa endpointlar (approve, balance…) qaytarmasligi mumkin.
   */
  legal?: DriverLegalBrief | null;
}

// Keep in sync with backend Tariff.tier (1-5) and the seed data in
// 020_tariff_tiers.ts.
export const TARIFF_TIERS = [
  { tier: 1, label: 'Start' },
  { tier: 2, label: 'Standart' },
  { tier: 3, label: 'Komfort' },
  { tier: 4, label: "Komfort+" },
  { tier: 5, label: 'Biznes' },
] as const;

export async function getDriverRoster(filters: {
  page?: number;
  limit?: number;
  status?: string;
  search?: string;
} = {}): Promise<{ drivers: DriverProfile[]; total: number; page: number; limit: number }> {
  const res = await apiClient.get<
    ApiResponse<{ drivers: DriverProfile[]; total: number; page: number; limit: number }>
  >('/drivers', { params: filters });
  return res.data.data;
}

export async function approveDriverProfile(id: string): Promise<DriverProfile> {
  const res = await apiClient.patch<ApiResponse<DriverProfile>>(`/drivers/${id}/approve`);
  return res.data.data;
}

// Requires the drivers_finance permission (see getCurrentUserProfile) — the
// backend rejects this for a manager who wasn't granted it, ADMIN always
// allowed.
export async function addDriverFunds(
  id: string,
  amount: number,
  note: string
): Promise<DriverProfile> {
  const res = await apiClient.patch<ApiResponse<DriverProfile>>(`/drivers/${id}/balance`, {
    amount,
    note,
  });
  return res.data.data;
}

export async function setDriverCommissionRate(
  id: string,
  commissionRate: number | null
): Promise<DriverProfile> {
  const res = await apiClient.patch<ApiResponse<DriverProfile>>(`/drivers/${id}/commission-rate`, {
    commissionRate,
  });
  return res.data.data;
}

// Requires the drivers_approve permission — same gate as approveDriverProfile,
// since setting how high a tariff a driver may serve is the same "vet this
// driver's car" judgment call.
export async function setDriverTariffTier(id: string, tier: number): Promise<DriverProfile> {
  const res = await apiClient.patch<ApiResponse<DriverProfile>>(`/drivers/${id}/tariff-tier`, {
    tier,
  });
  return res.data.data;
}

// ─── Current user / RBAC ────────────────────────────────────────────────────

export interface CurrentUserProfile {
  id: string;
  role: string;
  permissions: string[];
}

export async function getCurrentUserProfile(): Promise<CurrentUserProfile> {
  const res = await apiClient.get<ApiResponse<CurrentUserProfile>>('/users/me');
  return res.data.data;
}

// ─── Finance (view: withdrawals_view; decide/pay: withdrawals_approve) ─────

export type WithdrawalStatus = 'pending' | 'approved' | 'rejected' | 'paid';

export interface WithdrawalRequest {
  id: string;
  amount: number;
  ownerType: 'driver' | 'vendor' | 'restaurant';
  payoutDestination: string;
  status: WithdrawalStatus;
  requestedAt: string;
  adminNote?: string | null;
  driver?: { firstName: string | null; lastName: string | null; phone: string } | null;
}

export type WithdrawalDecision = Exclude<WithdrawalStatus, 'pending'>;

// Requires withdrawals_approve (ADMIN always allowed). Every call is written
// to the audit log server-side under the acting staff member.
export async function processWithdrawal(
  id: string,
  status: WithdrawalDecision,
  adminNote?: string
): Promise<WithdrawalRequest> {
  const res = await apiClient.patch<ApiResponse<WithdrawalRequest>>(`/payments/wallet/withdrawals/${id}`, {
    status,
    adminNote,
  });
  return res.data.data;
}

export async function getAllWithdrawals(
  page = 1,
  limit = 20,
  status?: WithdrawalStatus
): Promise<{ withdrawals: WithdrawalRequest[]; total: number; page: number; limit: number }> {
  const res = await apiClient.get<
    ApiResponse<{ withdrawals: WithdrawalRequest[]; total: number; page: number; limit: number }>
  >('/payments/withdrawals', { params: { page, limit, status } });
  return res.data.data;
}

// ─── Drivers ─────────────────────────────────────────────────────────────────

export async function getOnlineDrivers(): Promise<Driver[]> {
  const res = await apiClient.get<ApiResponse<Driver[]>>('/drivers/online');
  return res.data.data;
}

export async function getDriverById(id: string): Promise<Driver> {
  const res = await apiClient.get<ApiResponse<Driver>>(`/drivers/${id}`);
  return res.data.data;
}

// ─── Tariffs ─────────────────────────────────────────────────────────────────

export async function getTariffs(): Promise<Tariff[]> {
  const res = await apiClient.get<ApiResponse<Tariff[]>>('/tariffs');
  return res.data.data;
}

// ─── Support Chat ────────────────────────────────────────────────────────────

export type SupportThreadStatus = 'open' | 'closed';

export interface SupportThread {
  id: string;
  userId: string;
  userRole: 'passenger' | 'driver';
  orderId: string | null;
  status: SupportThreadStatus;
  assignedManagerId: string | null;
  lastMessageAt: string | null;
  createdAt: string;
}

export interface SupportThreadListItem extends SupportThread {
  userName: string;
  userPhone: string;
  unreadCount: number;
}

export interface SupportMessage {
  id: string;
  threadId: string;
  senderId: string;
  senderRole: 'passenger' | 'driver' | 'manager' | 'admin';
  body: string;
  createdAt: string;
}

export async function getSupportThreads(
  status?: SupportThreadStatus
): Promise<SupportThreadListItem[]> {
  const res = await apiClient.get<ApiResponse<{ threads: SupportThreadListItem[]; total: number }>>(
    '/support/threads',
    { params: status ? { status } : undefined }
  );
  return res.data.data.threads;
}

export async function getSupportMessages(
  threadId: string
): Promise<{ messages: SupportMessage[]; total: number }> {
  const res = await apiClient.get<ApiResponse<{ messages: SupportMessage[]; total: number }>>(
    `/support/threads/${threadId}/messages`,
    { params: { limit: 100 } }
  );
  return res.data.data;
}

export async function sendSupportMessage(threadId: string, body: string): Promise<SupportMessage> {
  const res = await apiClient.post<ApiResponse<SupportMessage>>(
    `/support/threads/${threadId}/messages`,
    { body }
  );
  return res.data.data;
}

export async function markSupportThreadRead(threadId: string): Promise<void> {
  await apiClient.patch(`/support/threads/${threadId}/read`);
}

export async function setSupportThreadStatus(
  threadId: string,
  status: SupportThreadStatus
): Promise<SupportThread> {
  const res = await apiClient.patch<ApiResponse<SupportThread>>(
    `/support/threads/${threadId}/status`,
    { status }
  );
  return res.data.data;
}

// ─── Trip Option Fees ────────────────────────────────────────────────────────

export async function getTripOptionFees(): Promise<TripOptionFees> {
  const res = await apiClient.get<ApiResponse<TripOptionFees>>('/settings/trip-option-fees');
  return res.data.data;
}

export async function updateTripOptionFees(changes: TripOptionFees): Promise<TripOptionFees> {
  const res = await apiClient.patch<ApiResponse<TripOptionFees>>(
    '/settings/trip-option-fees',
    changes
  );
  return res.data.data;
}

// ─── Tariff Change Requests ──────────────────────────────────────────────────

export async function proposeTariffChange(
  payload: ProposeTariffChangePayload
): Promise<TariffChangeRequest> {
  const res = await apiClient.post<ApiResponse<TariffChangeRequest>>(
    '/tariff-change-requests',
    payload
  );
  return res.data.data;
}

export async function getTariffChangeRequests(
  status?: TariffChangeRequestStatus
): Promise<TariffChangeRequest[]> {
  const res = await apiClient.get<ApiResponse<TariffChangeRequest[]>>(
    '/tariff-change-requests',
    { params: status ? { status } : undefined }
  );
  return res.data.data;
}

// ─── Promo Codes ──────────────────────────────────────────────────────────────

export async function getPromoCodes(): Promise<PromoCode[]> {
  const res = await apiClient.get<ApiResponse<PromoCode[]>>('/promo-codes');
  return res.data.data;
}

export async function createPromoCode(
  payload: CreatePromoCodePayload
): Promise<PromoCode> {
  const res = await apiClient.post<ApiResponse<PromoCode>>('/promo-codes', payload);
  return res.data.data;
}

// ─── Driver Bonus Rules ────────────────────────────────────────────────────────

export async function getBonusRules(): Promise<DriverBonusRule[]> {
  const res = await apiClient.get<ApiResponse<DriverBonusRule[]>>('/driver-bonus-rules');
  return res.data.data;
}

export async function getDriverBonusProgress(
  driverId: string
): Promise<DriverBonusProgress[]> {
  const res = await apiClient.get<ApiResponse<DriverBonusProgress[]>>(
    `/driver-bonus-rules/driver/${driverId}/progress`
  );
  return res.data.data;
}

// ─── Lost items (passenger left something in the car) ─────────────────────

export type LostItemStatus = 'open' | 'found' | 'not_found' | 'returned' | 'closed';

export interface LostItemReport {
  id: string;
  orderId: string;
  description: string;
  status: LostItemStatus;
  driverNote: string | null;
  operatorNote: string | null;
  passengerPhone: string | null;
  passengerName: string | null;
  driverPhone: string | null;
  driverName: string | null;
  createdAt: string;
  updatedAt: string;
}

export async function getLostItems(status?: LostItemStatus): Promise<LostItemReport[]> {
  const res = await apiClient.get<ApiResponse<LostItemReport[]>>('/lost-items', {
    params: status ? { status } : undefined,
  });
  return res.data.data;
}

export async function closeLostItem(
  id: string,
  status: 'returned' | 'closed',
  note?: string
): Promise<LostItemReport> {
  const res = await apiClient.patch<ApiResponse<LostItemReport>>(`/lost-items/${id}`, { status, note });
  return res.data.data;
}

// ─── Site leads (driver / courier / partner applications) ───────────────

export type LeadType = 'driver' | 'courier' | 'partner';
export type LeadStatus = 'new' | 'contacted' | 'accepted' | 'rejected';

export interface LeadDetails {
  carModel?: string;
  carYear?: number;
  vehicle?: string;
  businessName?: string;
  businessType?: string;
  address?: string;
  comment?: string;
}

export interface Lead {
  id: string;
  type: LeadType;
  name: string;
  phone: string;
  details: LeadDetails;
  lang: string;
  status: LeadStatus;
  note: string | null;
  createdAt: string;
}

export interface LeadsPage {
  items: Lead[];
  total: number;
  page: number;
  limit: number;
}

export async function getLeads(params: {
  type?: LeadType;
  status?: LeadStatus;
  page?: number;
  limit?: number;
}): Promise<LeadsPage> {
  const res = await apiClient.get<ApiResponse<LeadsPage>>('/leads', { params });
  return res.data.data;
}

export async function updateLead(id: string, status: LeadStatus, note?: string): Promise<Lead> {
  const res = await apiClient.patch<ApiResponse<Lead>>(`/leads/${id}`, { status, note });
  return res.data.data;
}

// ─── Driver periodic checks (vehicle inspection, selfie) ─────────

export type VerificationKind = 'document' | 'vehicle_photo' | 'selfie';

export interface PendingVerification {
  id: string;
  driverId: string;
  driverName: string | null;
  driverPhone: string | null;
  code: string;
  label: string;
  kind: VerificationKind;
  submittedAt: string;
  /** Selfie only: the previous approved selfie (or passport) to compare against. */
  referenceSubmissionId: string | null;
}

export async function getPendingVerifications(): Promise<PendingVerification[]> {
  const res = await apiClient.get<ApiResponse<PendingVerification[]>>('/drivers/verification/pending');
  return res.data.data;
}

export async function reviewVerification(
  id: string,
  /** `validUntil` (YYYY-MM-DD) — hujjatda yozilgan muddat; faqat tasdiqlashda. */
  body: { approved: boolean; rejectionReason?: string; validUntil?: string }
): Promise<void> {
  await apiClient.patch(`/drivers/verification/${id}/review`, body);
}

/** Binary file through the proxy; the backend checks the reviewer's role. */
export async function getVerificationFile(id: string): Promise<Blob> {
  const res = await apiClient.get<Blob>(`/drivers/verification/${id}/file`, { responseType: 'blob' });
  return res.data;
}

// ─── Self-order (fraud) review ───────────────────────────────────

export type FraudSignal =
  | 'same_device'
  | 'repeated_pair'
  | 'new_passenger_one_driver'
  | 'driver_at_pickup'
  | 'too_short';

export interface FraudReviewEntry {
  orderId: string;
  completedAt: string | null;
  finalPrice: number | null;
  pickupAddress: string | null;
  dropoffAddress: string | null;
  distanceKm: number | null;
  durationMin: number | null;
  signals: FraudSignal[];
  passengerName: string | null;
  passengerPhone: string | null;
  driverName: string | null;
  driverPhone: string | null;
  pairTripsTotal: number;
}

export async function getFraudReviewQueue(): Promise<FraudReviewEntry[]> {
  const res = await apiClient.get<ApiResponse<FraudReviewEntry[]>>('/orders/fraud-review');
  return res.data.data;
}

export async function reviewFraud(orderId: string, approved: boolean, note?: string): Promise<void> {
  await apiClient.patch(`/orders/${orderId}/fraud-review`, { approved, note });
}

// ─── Cash disputes (courier ↔ vendor) ────────────────────────────

/** Sotuvchi "kuryerdan tovar pulini olmadim" degan naqd buyurtma. */
export interface CashDispute {
  kind: 'food' | 'market';
  vendorOrderId: string;
  vendorName: string;
  vendorPhone: string | null;
  amount: number;
  courierPaidAt: string | null;
  disputedAt: string;
  deliveryOrderId: string | null;
}

export async function getCashDisputes(): Promise<CashDispute[]> {
  const res = await apiClient.get<ApiResponse<CashDispute[]>>('/delivery/cash-disputes');
  return res.data.data;
}

/** Nizoni yopadi — navbatdan chiqadi, sotuvchiga izoh bilan xabar boradi. */
export async function resolveCashDispute(
  kind: CashDispute['kind'],
  vendorOrderId: string,
  resolution: string,
): Promise<void> {
  await apiClient.post(`/delivery/cash-disputes/${kind}/${vendorOrderId}/resolve`, {
    resolution: resolution.trim(),
  });
}

// ─── Driver legal profile (VMQ 200 / PQ-247) — docs/LEGAL-COMPLIANCE.md §1, §5 ───

export type DriverTaxStatus = 'self_employed' | 'individual_entrepreneur';

export interface DriverLegalProfile {
  taxStatus: DriverTaxStatus | null;
  pinfl: string | null;
  tin: string | null;
  /** YYYY-MM-DD */
  birthDate: string | null;
  /** YYYY-MM-DD */
  drivingLicenceIssuedAt: string | null;
  taxiLicenceNumber: string | null;
  taxiLicenceRegion: string | null;
  citizenship: string;
}

export interface DriverLegalReason {
  code: string;
  message: string;
}

export interface DriverLegalEligibility {
  eligible: boolean;
  /** Majburlash sanasi o'tganmi (`legalComplianceEnforcedFrom`). */
  enforced: boolean;
  enforcedFrom: string | null;
  /** Haydovchida taksi xizmati bormi — darvoza faqat taksiga tegishli. */
  appliesToTaxi: boolean;
  /** Hozir taksi uchun onlayn chiqishi to'silganmi. */
  blocking: boolean;
  reasons: DriverLegalReason[];
}

/** `GET /drivers` qatoridagi qisqa xulosa; to'liq ro'yxat — `GET /drivers/:id/legal`. */
export interface DriverLegalBrief {
  eligible: boolean;
  blocking: boolean;
  /** `reasons` soni. */
  issueCount: number;
}

export interface DriverLegalSummary {
  profile: DriverLegalProfile;
  eligibility: DriverLegalEligibility;
}

export type DriverLegalPatch = Partial<{
  taxStatus: DriverTaxStatus | null;
  pinfl: string | null;
  tin: string | null;
  birthDate: string | null;
  drivingLicenceIssuedAt: string | null;
  taxiLicenceNumber: string | null;
  taxiLicenceRegion: string | null;
  citizenship: string;
}>;

/** drivers_view ruxsati. */
export async function getDriverLegal(driverId: string): Promise<DriverLegalSummary> {
  const res = await apiClient.get<ApiResponse<DriverLegalSummary>>(`/drivers/${driverId}/legal`);
  return res.data.data;
}

/** drivers_approve ruxsati. Faqat yuborilgan maydonlar o'zgaradi; `null` — tozalaydi. */
export async function updateDriverLegal(
  driverId: string,
  patch: DriverLegalPatch
): Promise<DriverLegalSummary> {
  const res = await apiClient.patch<ApiResponse<DriverLegalSummary>>(`/drivers/${driverId}/legal`, patch);
  return res.data.data;
}

// ─── Audit log (manual money actions) — §12, drivers_finance ───

export interface AuditLogActor {
  id: string;
  name: string | null;
  phone: string | null;
  role: string;
}

export interface AuditLogEntry {
  id: string;
  actorUserId: string | null;
  /** `null` — tizim amali yoki o'chirilgan foydalanuvchi (§22). */
  actor?: AuditLogActor | null;
  action: string;
  targetType: string;
  targetId: string | null;
  amount: number | null;
  note: string | null;
  metadata: Record<string, unknown>;
  createdAt: string;
}

export interface AuditLogPage {
  items: AuditLogEntry[];
  total: number;
  page: number;
  limit: number;
}

export async function getAuditLog(params: {
  action?: string;
  targetType?: string;
  targetId?: string;
  page?: number;
  limit?: number;
}): Promise<AuditLogPage> {
  const res = await apiClient.get<ApiResponse<AuditLogPage>>('/admin/audit-log', { params });
  return res.data.data;
}
