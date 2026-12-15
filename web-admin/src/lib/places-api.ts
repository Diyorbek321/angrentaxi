/**
 * Manzil qidiruvi joylari API'si (backend/src/modules/routing). `lib/api.ts`
 * katta — yangi bo'limlar alohida faylda, o'sha axios instansiyasi orqali.
 */
import api, { type ApiResponse } from './api';
import type { ManagedPlace, ManagedPlacePage, PlaceForm } from './places';

export interface PlacesListParams {
  page?: number;
  limit?: number;
  q?: string;
  status?: 'active' | 'hidden';
}

export const placesApi = {
  list: (params: PlacesListParams) =>
    api.get<ApiResponse<ManagedPlacePage>>('/routing/places/manage', { params }),
  create: (dto: PlaceForm) => api.post<ApiResponse<ManagedPlace>>('/routing/places', dto),
  update: (id: string, dto: Partial<PlaceForm>) =>
    api.patch<ApiResponse<ManagedPlace>>(`/routing/places/${id}`, dto),
  remove: (id: string) => api.delete(`/routing/places/${id}`),
};
