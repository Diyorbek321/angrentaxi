'use client';

import { useEffect, useState } from 'react';
import { Button, Input, Modal, Select, Switch, useToast } from '@/components/ui';
import { apiErrorMessage, apiErrorTitle } from '@/lib/api-error';
import { placesApi } from '@/lib/places-api';
import {
  PLACE_KINDS,
  parseAltNames,
  parseCoordinate,
  parseCoordinatePair,
  placeKindLabel,
  validatePlaceForm,
  type ManagedPlace,
  type PlaceForm,
  type PlaceFormErrors,
} from '@/lib/places';
import { t } from '@/locales';

interface PlaceFormModalProps {
  open: boolean;
  /** `null` = yangi joy. */
  place: ManagedPlace | null;
  onClose: () => void;
  onSaved: () => void | Promise<void>;
}

/** Maydonlar satr holida — "41," yozilayotganda son NaN ga aylanib ketmasin. */
interface Draft {
  name: string;
  altNames: string;
  kind: string;
  street: string;
  lat: string;
  lng: string;
  isActive: boolean;
}

const EMPTY: Draft = { name: '', altNames: '', kind: '', street: '', lat: '', lng: '', isActive: true };

const toForm = (draft: Draft): PlaceForm => ({
  name: draft.name.trim(),
  altNames: parseAltNames(draft.altNames),
  kind: draft.kind,
  street: draft.street.trim() === '' ? null : draft.street.trim(),
  lat: parseCoordinate(draft.lat),
  lng: parseCoordinate(draft.lng),
  isActive: draft.isActive,
});

export function PlaceFormModal({ open, place, onClose, onSaved }: PlaceFormModalProps) {
  const m = t();
  const fm = m.places.form;
  const { toast } = useToast();
  const [draft, setDraft] = useState<Draft>(EMPTY);
  const [errors, setErrors] = useState<PlaceFormErrors>({});
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    if (!open) return;
    setErrors({});
    setDraft(
      place
        ? {
            name: place.name,
            altNames: place.altNames.join(', '),
            kind: place.kind,
            street: place.street ?? '',
            lat: String(place.lat),
            lng: String(place.lng),
            isActive: place.isActive,
          }
        : EMPTY
    );
  }, [open, place]);

  const apply = (next: Draft) => {
    setDraft(next);
    // Xato ko'rsatilgan bo'lsa — tuzatilayotganda darhol qayta tekshiriladi.
    if (Object.keys(errors).length > 0) setErrors(validatePlaceForm(toForm(next)));
  };

  const update = <K extends keyof Draft>(key: K, value: Draft[K]) => apply({ ...draft, [key]: value });

  /** Kenglik maydoniga "41.0105, 70.0795" yopishtirilsa — ikkala maydon to'ladi. */
  const updateLat = (value: string) => {
    const pair = parseCoordinatePair(value);
    if (pair) apply({ ...draft, lat: String(pair.lat), lng: String(pair.lng) });
    else update('lat', value);
  };

  const save = async (event: React.FormEvent) => {
    event.preventDefault();
    const form = toForm(draft);
    const found = validatePlaceForm(form);
    setErrors(found);
    if (Object.keys(found).length > 0) return;
    setSaving(true);
    try {
      if (place) {
        await placesApi.update(place.id, form);
        toast({ title: fm.updated, variant: 'success' });
      } else {
        await placesApi.create(form);
        toast({ title: fm.added, variant: 'success' });
      }
      onClose();
      await onSaved();
    } catch (err) {
      toast({
        title: apiErrorTitle(err, fm.saveFailed),
        description: apiErrorMessage(err, fm.saveError),
        variant: 'error',
      });
    } finally {
      setSaving(false);
    }
  };

  const kindOptions = PLACE_KINDS.map((kind) => ({ value: kind, label: placeKindLabel(kind) }));

  return (
    <Modal
      isOpen={open}
      onClose={onClose}
      title={place ? fm.editTitle : fm.newTitle}
      description={fm.description}
      footer={
        <>
          <Button type="button" variant="secondary" onClick={onClose}>
            {m.common.cancel}
          </Button>
          <Button type="submit" form="place-form" isLoading={saving}>
            {place ? m.common.save : m.common.add}
          </Button>
        </>
      }
    >
      <form id="place-form" onSubmit={save} className="space-y-4" noValidate>
        <Input
          label={fm.name}
          placeholder={fm.namePlaceholder}
          value={draft.name}
          error={errors.name}
          onChange={(e) => update('name', e.target.value)}
        />
        <Input
          label={fm.altNames}
          placeholder={fm.altNamesPlaceholder}
          value={draft.altNames}
          error={errors.altNames}
          hint={fm.altNamesHint}
          onChange={(e) => update('altNames', e.target.value)}
        />
        <Select
          label={fm.kind}
          placeholder={fm.kindPlaceholder}
          options={kindOptions}
          value={draft.kind}
          error={errors.kind}
          onChange={(e) => update('kind', e.target.value)}
        />
        <Input
          label={fm.street}
          placeholder={fm.streetPlaceholder}
          value={draft.street}
          error={errors.street}
          hint={fm.streetHint}
          onChange={(e) => update('street', e.target.value)}
        />
        <div className="space-y-1.5">
          <div className="grid grid-cols-2 gap-3">
            <Input
              label={fm.lat}
              inputMode="decimal"
              className="num"
              placeholder="41.0105"
              value={draft.lat}
              error={errors.lat}
              onChange={(e) => updateLat(e.target.value)}
            />
            <Input
              label={fm.lng}
              inputMode="decimal"
              className="num"
              placeholder="70.0795"
              value={draft.lng}
              error={errors.lng}
              onChange={(e) => update('lng', e.target.value)}
            />
          </div>
          <p className="text-xs text-muted">{fm.coordsHint}</p>
        </div>
        <Switch
          checked={draft.isActive}
          onCheckedChange={(checked) => update('isActive', checked)}
          label={fm.active}
        />
      </form>
    </Modal>
  );
}
