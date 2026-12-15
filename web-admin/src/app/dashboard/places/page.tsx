'use client';

import { useCallback, useEffect, useRef, useState } from 'react';
import { ExternalLink, MapPin, Pencil, Plus, Trash2 } from 'lucide-react';
import {
  Badge,
  Button,
  ConfirmDialog,
  DataTable,
  FilterBar,
  IconButton,
  PageHeader,
  SegmentedControl,
  Switch,
  useToast,
  type DataTableColumn,
} from '@/components/ui';
import type { FilterChip } from '@/components/ui/FilterChips';
import { PlaceFormModal } from '@/components/places/PlaceFormModal';
import { usePagination } from '@/hooks/usePagination';
import { apiErrorMessage, apiErrorTitle } from '@/lib/api-error';
import { formatNumber } from '@/lib/format';
import { placesApi } from '@/lib/places-api';
import { mapUrl, placeKindLabel, type ManagedPlace } from '@/lib/places';
import { debounce } from '@/lib/utils';
import { t } from '@/locales';

type StatusFilter = 'all' | 'active' | 'hidden';

/**
 * Yo'lovchi manzil qidiruviga admin qo'shadigan joylar (OSM'da yo'qlari).
 * Qidiruv statik OSM ro'yxati + shu jadvalning faollari bo'yicha ishlaydi.
 * Yashirish — vaqtincha olib tashlash; o'chirish — xato/takror qator uchun.
 */
export default function PlacesPage() {
  const m = t();
  const pm = m.places;
  const { toast } = useToast();
  const pagination = usePagination(20);
  const [places, setPlaces] = useState<ManagedPlace[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [searchInput, setSearchInput] = useState('');
  const [search, setSearch] = useState('');
  const [status, setStatus] = useState<StatusFilter>('all');
  const [togglingId, setTogglingId] = useState<string | null>(null);
  const [form, setForm] = useState<{ open: boolean; place: ManagedPlace | null }>({ open: false, place: null });
  const [deleteTarget, setDeleteTarget] = useState<ManagedPlace | null>(null);
  const [deleting, setDeleting] = useState(false);

  const fetchPlaces = useCallback(async () => {
    setIsLoading(true);
    try {
      const res = await placesApi.list({
        page: pagination.page,
        limit: pagination.limit,
        q: search || undefined,
        status: status === 'all' ? undefined : status,
      });
      const payload = res.data.data;
      setPlaces(payload.items);
      pagination.setTotal(payload.total, Math.max(1, Math.ceil(payload.total / pagination.limit)));
      setError(null);
    } catch {
      setError(t().places.loadError);
    } finally {
      setIsLoading(false);
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [pagination.page, pagination.limit, search, status]);

  useEffect(() => {
    void fetchPlaces();
  }, [fetchPlaces]);

  const paginationReset = pagination.reset;
  const debouncedSearch = useRef(
    debounce((value: string) => {
      setSearch(value.trim());
      paginationReset();
    }, 400)
  ).current;

  const handleSearchChange = (value: string) => {
    setSearchInput(value);
    debouncedSearch(value);
  };

  const clearAll = () => {
    setSearchInput('');
    setSearch('');
    setStatus('all');
    pagination.reset();
  };

  const statusLabel = (s: StatusFilter) =>
    s === 'active' ? pm.statusActive : s === 'hidden' ? pm.statusHidden : pm.statusAll;

  const chips: FilterChip[] = [];
  if (search) {
    chips.push({
      key: 'search',
      label: pm.chipSearch(search),
      onRemove: () => {
        setSearchInput('');
        setSearch('');
        pagination.reset();
      },
    });
  }
  if (status !== 'all') {
    chips.push({
      key: 'status',
      label: pm.chipStatus(statusLabel(status)),
      onRemove: () => {
        setStatus('all');
        pagination.reset();
      },
    });
  }

  const toggleActive = async (place: ManagedPlace) => {
    setTogglingId(place.id);
    try {
      const res = await placesApi.update(place.id, { isActive: !place.isActive });
      setPlaces((prev) => prev.map((p) => (p.id === place.id ? res.data.data : p)));
      toast({ title: res.data.data.isActive ? pm.shown : pm.hiddenToast, variant: 'success' });
    } catch (err) {
      toast({
        title: apiErrorTitle(err, m.common.error),
        description: apiErrorMessage(err, m.common.statusChangeFailedAlt),
        variant: 'error',
      });
    } finally {
      setTogglingId(null);
    }
  };

  const confirmDelete = async () => {
    if (!deleteTarget) return;
    setDeleting(true);
    try {
      await placesApi.remove(deleteTarget.id);
      toast({ title: pm.deleted, variant: 'success' });
      setDeleteTarget(null);
      await fetchPlaces();
    } catch (err) {
      toast({
        title: apiErrorTitle(err, m.common.error),
        description: apiErrorMessage(err, pm.deleteFailed),
        variant: 'error',
      });
    } finally {
      setDeleting(false);
    }
  };

  const columns: DataTableColumn<ManagedPlace>[] = [
    {
      key: 'name',
      header: pm.col.name,
      cell: (p) => (
        <div className="min-w-0 leading-tight">
          <p className={p.isActive ? 'font-medium text-ink' : 'font-medium text-muted'}>{p.name}</p>
          {p.altNames.length > 0 && (
            <p className="mt-0.5 max-w-md truncate text-xs text-muted">{p.altNames.join(', ')}</p>
          )}
        </div>
      ),
    },
    {
      key: 'kind',
      header: pm.col.kind,
      cell: (p) => <span className="whitespace-nowrap">{placeKindLabel(p.kind)}</span>,
    },
    {
      key: 'street',
      header: pm.col.street,
      hideBelow: 'md',
      cell: (p) => <span className="text-muted">{p.street || '—'}</span>,
    },
    {
      key: 'coords',
      header: pm.col.coords,
      hideBelow: 'lg',
      cell: (p) => (
        <a
          href={mapUrl(p.lat, p.lng)}
          target="_blank"
          rel="noopener noreferrer"
          className="num inline-flex items-center gap-1 whitespace-nowrap text-xs text-primary-text hover:underline"
          title={pm.openMap}
        >
          {p.lat.toFixed(5)}, {p.lng.toFixed(5)}
          <ExternalLink className="h-3 w-3" aria-hidden />
        </a>
      ),
    },
    {
      key: 'active',
      header: pm.col.active,
      cell: (p) => (
        <div className="flex items-center gap-2">
          <Switch
            size="sm"
            checked={p.isActive}
            disabled={togglingId === p.id}
            onCheckedChange={() => void toggleActive(p)}
            aria-label={p.isActive ? pm.hide(p.name) : pm.show(p.name)}
          />
          <Badge variant={p.isActive ? 'success' : 'neutral'}>{p.isActive ? pm.visible : pm.hidden}</Badge>
        </div>
      ),
    },
    {
      key: 'actions',
      header: pm.col.actions,
      align: 'right',
      cell: (p) => (
        <div className="flex justify-end gap-1">
          <IconButton size="sm" aria-label={pm.edit(p.name)} onClick={() => setForm({ open: true, place: p })}>
            <Pencil aria-hidden />
          </IconButton>
          <IconButton size="sm" aria-label={pm.remove(p.name)} onClick={() => setDeleteTarget(p)}>
            <Trash2 aria-hidden />
          </IconButton>
        </div>
      ),
    },
  ];

  const isFiltered = search !== '' || status !== 'all';

  return (
    <div className="px-4 sm:px-6 py-5">
      <PageHeader
        title={pm.title}
        description={pm.description}
        icon={<MapPin aria-hidden />}
        actions={
          <Button
            onClick={() => setForm({ open: true, place: null })}
            leftIcon={<Plus className="h-4 w-4" aria-hidden />}
          >
            {pm.add}
          </Button>
        }
      />

      <DataTable
        ariaLabel={pm.title}
        columns={columns}
        rows={places}
        rowKey={(p) => p.id}
        loading={isLoading}
        error={error}
        onRetry={fetchPlaces}
        description={pm.total(formatNumber(pagination.total))}
        toolbar={
          <FilterBar
            search={searchInput}
            onSearchChange={handleSearchChange}
            searchPlaceholder={pm.searchPlaceholder}
            searchAriaLabel={pm.searchAria}
            chips={chips}
            onClearAll={clearAll}
          >
            <SegmentedControl
              items={[
                { value: 'all', label: pm.statusAll },
                { value: 'active', label: pm.statusActive },
                { value: 'hidden', label: pm.statusHidden },
              ]}
              value={status}
              onChange={(v) => {
                setStatus(v as StatusFilter);
                pagination.reset();
              }}
              ariaLabel={pm.statusFilter}
            />
          </FilterBar>
        }
        isFiltered={isFiltered}
        onClearFilters={clearAll}
        emptyFiltered={{ title: pm.noMatchTitle, description: pm.noMatchDesc }}
        empty={{
          variant: 'first-use',
          icon: <MapPin aria-hidden />,
          title: pm.emptyTitle,
          description: pm.emptyDesc,
        }}
        pagination={{
          page: pagination.page,
          limit: pagination.limit,
          total: pagination.total,
          totalPages: pagination.totalPages,
          pageRange: pagination.pageRange,
          canGoPrev: pagination.canGoPrev,
          canGoNext: pagination.canGoNext,
          onPageChange: pagination.goToPage,
          onLimitChange: pagination.setLimit,
        }}
      />

      <PlaceFormModal
        open={form.open}
        place={form.place}
        onClose={() => setForm((prev) => ({ ...prev, open: false }))}
        onSaved={fetchPlaces}
      />

      <ConfirmDialog
        isOpen={deleteTarget !== null}
        onClose={() => setDeleteTarget(null)}
        onConfirm={confirmDelete}
        tone="danger"
        title={pm.deleteTitle}
        description={deleteTarget ? pm.deleteBody(deleteTarget.name) : undefined}
        confirmLabel={m.common.deleteApos}
        isPending={deleting}
      />
    </div>
  );
}
