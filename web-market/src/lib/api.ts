import axios from 'axios';
import { attachAuthInterceptor } from './session';
import { getLocale } from './i18n/core';
import type { DeliveryInfo } from './courier';
import type { VendorWalletSettlement } from './vendor-cash';
import type { OrderV5Fields } from './order-extras';
import type { DiscountType, Promotion, PromotionPayload } from './promotions';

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
  // Server xatolari panel tilida (brauzer tilida emas) — pastdagi interceptor
  // har so'rovda joriy panel tilini qo'yadi.
  headers: { 'Content-Type': 'application/json', 'Accept-Language': 'uz' },
  // Same-origin now, so the session cookie rides along automatically.
  withCredentials: true,
});

// Handles 401 -> single-flight refresh -> retry. See lib/session.ts for why the
// refresh must never run more than once at a time.
attachAuthInterceptor(api);

api.interceptors.request.use((config) => {
  config.headers.set('Accept-Language', getLocale());
  return config;
});

export default api;

export interface ApiResponse<T> {
  success: boolean;
  data: T;
  message?: string;
}

// ─── Auth ──────────────────────────────────────────────────────────

export interface VendorUser {
  id: string;
  phone: string;
  firstName: string | null;
  lastName: string | null;
  role: string;
}

export const authApi = {
  sendOtp: (phone: string) =>
    api.post<ApiResponse<{ message: string; code?: string }>>('/auth/send-otp', { phone }),

  /**
   * Verified through our own route handler, not the backend.
   *
   * That handler turns the token pair into httpOnly cookies (and applies the
   * role gate before writing them); calling the backend from here would hand the
   * tokens back to page JS, which is precisely what we are removing. Only the
   * profile comes back.
   */
  verifyOtp: async (phone: string, code: string): Promise<VendorUser> => {
    const res = await fetch('/api/auth/login', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ phone, code }),
      credentials: 'same-origin',
    });

    const payload = (await res.json().catch(() => null)) as
      | { data?: { user?: VendorUser }; message?: string }
      | null;

    if (!res.ok || !payload?.data?.user) {
      throw new Error(payload?.message || "Noto'g'ri kod");
    }

    return payload.data.user;
  },

  /**
   * Revokes the refresh token server-side and clears the cookies. The refresh
   * token is not readable here, so this cannot be a plain backend call any more.
   */
  logout: () =>
    fetch('/api/auth/logout', { method: 'POST', credentials: 'same-origin' }).catch(() => {}),
};

// ─── Market domain types ──────────────────────────────────────────

export type DeliveryMode = 'self' | 'platform';
export type ProductUnit = 'dona' | 'kg' | 'litr';
export type ProductStatus = 'active' | 'out' | 'hidden';
/** `returning`/`returned` — kuryer yetkaza olmadi, tovar qaytarildi (INCIDENT-POLICY §2). */
export type MarketOrderStatus = 'new' | 'packing' | 'shipped' | 'delivered' | 'cancelled' | 'returning' | 'returned';

export interface Store {
  id: string;
  ownerUserId: string;
  name: string;
  phone: string | null;
  address: string | null;
  lat: number | null;
  lng: number | null;
  workingHoursStart: string;
  workingHoursEnd: string;
  deliveryMode: DeliveryMode;
  lowStockThreshold: number;
  status: 'active' | 'closed';
  /** STIR (9 raqam) — fiskal chekda komitent sifatida (docs/LEGAL-COMPLIANCE.md §3). */
  tin?: string | null;
  /** Platforma komissiyasi, % — faqat o'qish. */
  commissionRate?: number;
  /** Muqova rasmi kaliti (`lib/catalog-image.ts`); faqat o'qish — rasm alohida endpoint orqali. */
  imageKey?: string | null;
}

export interface MarketCategory {
  id: string;
  storeId: string;
  name: string;
  emoji: string;
  sortOrder: number;
  isActive: boolean;
  /** Faqat sotuvchi ro'yxatida (`GET /market/vendor/categories`) — bazada sanalgan. */
  productCount?: number;
}

/** `GET /market/vendor/stock/summary` — sanash bazada, katalog to'liq yuklanmaydi. */
export interface StockSummary {
  threshold: number;
  totalCount: number;
  outCount: number;
  lowCount: number;
  /** `outCount + lowCount`; `restock` ko'pi bilan 100 ta (eng kamlari). */
  restockTotal: number;
  restock: Product[];
}

export interface Product {
  id: string;
  storeId: string;
  categoryId: string | null;
  name: string;
  sku: string | null;
  price: number;
  stock: number;
  unit: ProductUnit;
  status: ProductStatus;
  emoji: string;
  hue: number;
  /**
   * Rasm kaliti (`catalog/<uuid>.jpg`), `catalogImageSrc` bilan manzilga
   * aylanadi. Faqat O'QISH — PATCH/POST tanasiga qo'shmang (`forbidNonWhitelisted`).
   */
  imageKey?: string | null;
  /** Faol aksiya qo'llangandagi narx (spec v5 §4) — API qaytarsa. Faqat O'QISH. */
  finalPrice?: number | null;
  discount?: { title: string; discountType: DiscountType; discountValue: number } | null;
}

export interface ProductBrowseQuery {
  page: number;
  limit: number;
  search?: string;
  status?: ProductStatus;
  categoryId?: string;
}

/** Server sahifasi; `counts` — tab sonlari (qidiruv/kategoriya hisobga olingan, holat emas). */
export interface ProductPage {
  products: Product[];
  total: number;
  page: number;
  limit: number;
  counts: Record<'all' | ProductStatus, number>;
}

export interface OrderItem {
  productId: string;
  name: string;
  qty: number;
  price: number;
  packed: boolean;
  /** v5: asl narx va aksiya chegirmasi (birlik uchun), bo'lsa. */
  unitPrice?: number | null;
  discountAmount?: number | null;
}

/** v5: manzil tafsilotlari, promokod/aksiya chegirmasi, mijoz bekor qilgani — lib/order-extras.ts. */
export interface MarketOrder extends OrderV5Fields {
  id: string;
  storeId: string;
  customerId: string;
  status: MarketOrderStatus;
  items: OrderItem[];
  deliveryMode: DeliveryMode;
  deliveryAddress: string;
  customerPhone: string | null;
  totalPrice: number;
  note: string | null;
  createdAt: string;
  updatedAt: string;
  customer?: { firstName: string | null; lastName: string | null; phone: string };
  /** Courier ride for platform delivery, once shipped. See lib/courier.ts. */
  /** Platforma kuryeri safari — bo'lsa "yetkazildi"ni faqat kuryer qiladi. */
  deliveryOrderId?: string | null;
  delivery?: DeliveryInfo | null;
  paymentMethod: 'cash' | 'card';
  /** Naqd buyurtma: kuryer tovar pulini toʻladi / sotuvchi qarori (lib/vendor-cash.ts). */
  vendorCashPaidAt?: string | null;
  vendorCashConfirmedAt?: string | null;
  vendorCashDisputedAt?: string | null;
  vendorCashDisputeResolvedAt?: string | null;
  vendorCashDisputeResolution?: string | null;
  /** Hamyon rejimi: kuryer hamyonidan o'tkazilgan payt (lib/vendor-cash.ts). */
  vendorWalletSettledAt?: string | null;
  /** O'tkazma summalari, o'tkazma PAYTIDA saqlangan (§22); `null` — hamyon orqali o'tkazilmagan. */
  vendorWalletSettlement?: VendorWalletSettlement | null;
  vendorWalletReversalCount?: number;
  /** Qaytarish (INCIDENT-POLICY §2): qachon qaytdi, mijoz to'laydigan haq, kartali qaytarish. */
  returnedAt?: string | null;
  returnCharge?: number | null;
  refundDue?: number | null;
  refundStatus?: 'pending' | 'done' | null;
}

export interface StockMovement {
  id: string;
  productId: string;
  delta: number;
  note: string | null;
  createdAt: string;
  product: { name: string; emoji: string; hue: number; unit: ProductUnit };
}

export interface DashboardData {
  storeName: string;
  lowStockThreshold: number;
  todayOrdersCount: number;
  todayRevenue: number;
  outOfStockCount: number;
  activeProductsCount: number;
  hiddenProductsCount: number;
  lowStock: Array<{ id: string; name: string; stock: number; unit: ProductUnit }>;
  recentOrders: Array<{
    id: string;
    customer: string;
    status: MarketOrderStatus;
    itemsCount: number;
    totalPrice: number;
    createdAt: string;
  }>;
  bestSellers: Array<{ name: string; sold: number }>;
}

export interface ReportsData {
  weeklyRevenue: Array<{ day: string; total: number }>;
  categoryBreakdown: Array<{ name: string; total: number; pct: number }>;
  bestSellers: Array<{ name: string; sold: number }>;
  stockTurnover: number;
}

// ─── Platforma sozlamalari ─────────────────────────────────────────

export const settingsApi = {
  /** Hisob-kitob rejimi (amaldagi) va hamyonga o'tish sanasi — lib/vendor-settlement.ts. */
  getPublic: () => api.get<ApiResponse<unknown>>('/settings/public'),
};

// ─── Vendor API ────────────────────────────────────────────────────

export const marketApi = {
  getStore: () => api.get<ApiResponse<Store>>('/market/vendor/store'),

  /**
   * Rasmlar — multipart. Content-Type ATAYLAB `multipart/form-data`:
   * instansiyaning standart `application/json` sarlavhasi bilan axios
   * FormData'ni JSON'ga aylantirib yuborardi. Brauzer boundary'ni o'zi qo'shadi.
   * Almashtirilganda eski rasm serverda o'chadi.
   */
  uploadStoreImage: (form: FormData) =>
    api.put<ApiResponse<Store>>('/market/vendor/store/image', form, {
      headers: { 'Content-Type': 'multipart/form-data' },
    }),
  removeStoreImage: () => api.delete<ApiResponse<Store>>('/market/vendor/store/image'),
  updateStore: (data: Partial<Pick<Store, 'name' | 'phone' | 'address' | 'lat' | 'lng' | 'workingHoursStart' | 'workingHoursEnd' | 'deliveryMode' | 'lowStockThreshold' | 'tin'>>) =>
    api.patch<ApiResponse<Store>>('/market/vendor/store', data),

  getDashboard: () => api.get<ApiResponse<DashboardData>>('/market/vendor/dashboard'),
  getReports: () => api.get<ApiResponse<ReportsData>>('/market/vendor/reports'),

  getCategories: () => api.get<ApiResponse<MarketCategory[]>>('/market/vendor/categories'),
  createCategory: (data: { name: string; emoji?: string; sortOrder?: number }) =>
    api.post<ApiResponse<MarketCategory>>('/market/vendor/categories', data),
  updateCategory: (id: string, data: Partial<{ name: string; emoji: string; sortOrder: number; isActive: boolean }>) =>
    api.patch<ApiResponse<MarketCategory>>(`/market/vendor/categories/${id}`, data),
  deleteCategory: (id: string) => api.delete<ApiResponse<{ deleted: boolean }>>(`/market/vendor/categories/${id}`),

  getProducts: () => api.get<ApiResponse<Product[]>>('/market/vendor/products'),
  browseProducts: (params: ProductBrowseQuery) =>
    api.get<ApiResponse<ProductPage>>('/market/vendor/products/browse', { params }),
  createProduct: (data: {
    name: string;
    sku?: string;
    price: number;
    stock: number;
    unit: ProductUnit;
    categoryId?: string;
    emoji?: string;
  }) => api.post<ApiResponse<Product>>('/market/vendor/products', data),
  updateProduct: (
    id: string,
    data: Partial<{
      name: string;
      sku: string;
      price: number;
      stock: number;
      unit: ProductUnit;
      status: ProductStatus;
      categoryId: string;
      emoji: string;
    }>
  ) => api.patch<ApiResponse<Product>>(`/market/vendor/products/${id}`, data),
  bulkUpdateProducts: (productIds: string[], status: ProductStatus) =>
    api.patch<ApiResponse<{ updated: number }>>('/market/vendor/products/bulk-status', { productIds, status }),
  deleteProduct: (id: string) => api.delete<ApiResponse<{ deleted: boolean; hidden: boolean }>>(`/market/vendor/products/${id}`),
  uploadProductImage: (id: string, form: FormData) =>
    api.put<ApiResponse<Product>>(`/market/vendor/products/${id}/image`, form, {
      headers: { 'Content-Type': 'multipart/form-data' },
    }),
  removeProductImage: (id: string) => api.delete<ApiResponse<Product>>(`/market/vendor/products/${id}/image`),

  getStockSummary: () => api.get<ApiResponse<StockSummary>>('/market/vendor/stock/summary'),
  getStockMovements: () => api.get<ApiResponse<StockMovement[]>>('/market/vendor/stock/movements'),

  getOrders: (status?: MarketOrderStatus) =>
    api.get<ApiResponse<MarketOrder[]>>('/market/vendor/orders', { params: status ? { status } : undefined }),
  getOrder: (id: string) => api.get<ApiResponse<MarketOrder>>(`/market/vendor/orders/${id}`),
  togglePackItem: (orderId: string, index: number) =>
    api.patch<ApiResponse<MarketOrder>>(`/market/vendor/orders/${orderId}/items/${index}/toggle-pack`),
  advanceOrder: (orderId: string) =>
    api.patch<ApiResponse<MarketOrder>>(`/market/vendor/orders/${orderId}/advance`),
  redispatchOrder: (orderId: string) =>
    api.post<ApiResponse<MarketOrder>>(`/market/vendor/orders/${orderId}/redispatch`),
  /** Naqd: kuryerdan tovar puli olindimi. `false` — dispetcherga nizo. */
  cashReceived: (orderId: string, received: boolean) =>
    api.patch<ApiResponse<{ ok: true }>>(`/market/vendor/orders/${orderId}/cash-received`, { received }),
  /** Kuryer qaytargan tovar do'konga yetib keldi — faqat `returning` holatida. */
  confirmReturned: (orderId: string) =>
    api.post<ApiResponse<MarketOrder>>(`/market/vendor/orders/${orderId}/confirm-returned`),
};

// ─── Aksiyalar (spec v5 §4) ────────────────────────────────────────

export const promotionsApi = {
  list: () => api.get<ApiResponse<Promotion[]>>('/market/vendor/promotions'),
  create: (data: PromotionPayload) => api.post<ApiResponse<Promotion>>('/market/vendor/promotions', data),
  update: (id: string, data: Partial<PromotionPayload>) =>
    api.patch<ApiResponse<Promotion>>(`/market/vendor/promotions/${id}`, data),
  remove: (id: string) => api.delete<ApiResponse<{ deleted: boolean }>>(`/market/vendor/promotions/${id}`),
};
