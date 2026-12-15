'use client';

import { useCallback, useEffect, useState } from 'react';
import { Save } from 'lucide-react';
import { Button, Card, CardBody, CardHeader, ErrorState, Input, SkeletonForm, useToast } from '@/components/ui';
import api, { type ApiResponse } from '@/lib/api';
import { apiErrorMessage, apiErrorTitle } from '@/lib/api-error';
import { COURIER_LIMITS, validateCourierSettings, type CourierSettings } from '@/lib/courier';
import { t } from '@/locales';

/** Mashinasiz kuryerlar (migr 059, 061): transport bo'yicha masofa, minimal yosh va ETA tezligi. */
export function CourierSettingsCard() {
  const m = t();
  const cm = m.drivers.courier;
  const { toast } = useToast();
  const [form, setForm] = useState<CourierSettings | null>(null);
  const [saved, setSaved] = useState<CourierSettings | null>(null);
  const [loadError, setLoadError] = useState<string | null>(null);
  const [errors, setErrors] = useState<Partial<Record<keyof CourierSettings, string>>>({});
  const [saving, setSaving] = useState(false);

  const load = useCallback(async () => {
    setLoadError(null);
    try {
      const res = await api.get<ApiResponse<CourierSettings>>('/settings/couriers');
      setForm(res.data.data);
      setSaved(res.data.data);
    } catch {
      setLoadError(t().drivers.courier.loadError);
    }
  }, []);

  useEffect(() => {
    void load();
  }, [load]);

  if (loadError && !form) {
    return (
      <Card padding="none">
        <ErrorState message={loadError} onRetry={load} />
      </Card>
    );
  }
  if (!form || !saved) {
    return (
      <Card padding="lg">
        <SkeletonForm fields={7} />
      </Card>
    );
  }

  type Field = { key: keyof CourierSettings; label: string; hint?: string };
  const limitFields: Field[] = [
    { key: 'courierFootMaxKm', label: cm.footLabel },
    { key: 'courierBicycleMaxKm', label: cm.bicycleLabel },
    { key: 'courierMotoMaxKm', label: cm.motoLabel },
    { key: 'courierMinAge', label: cm.minAgeLabel, hint: cm.minAgeHint },
  ];
  const speedFields: Field[] = [
    { key: 'courierFootSpeedKmh', label: cm.footSpeedLabel },
    { key: 'courierBicycleSpeedKmh', label: cm.bicycleSpeedLabel },
    { key: 'courierMotoSpeedKmh', label: cm.motoSpeedLabel },
  ];
  const isDirty = [...limitFields, ...speedFields].some(({ key }) => form[key] !== saved[key]);

  const renderFields = (fields: Field[]) => (
    <div className="grid gap-4 sm:grid-cols-2">
      {fields.map(({ key, label, hint }) => (
        <Input
          key={key}
          label={label}
          type="number"
          inputMode="decimal"
          min={COURIER_LIMITS[key].min}
          max={COURIER_LIMITS[key].max}
          step={COURIER_LIMITS[key].step}
          value={String(form[key])}
          error={errors[key]}
          hint={hint}
          onChange={(e) => setForm({ ...form, [key]: Number(e.target.value) })}
        />
      ))}
    </div>
  );

  const save = async () => {
    const found = validateCourierSettings(form);
    setErrors(found);
    if (Object.keys(found).length > 0) return;
    setSaving(true);
    try {
      const res = await api.patch<ApiResponse<CourierSettings>>('/settings/couriers', form);
      setForm(res.data.data);
      setSaved(res.data.data);
      toast({ title: cm.saved, description: cm.savedDescription, variant: 'success' });
    } catch (err) {
      toast({
        title: apiErrorTitle(err, m.common.error),
        description: apiErrorMessage(err, m.common.saveError),
        variant: 'error',
      });
    } finally {
      setSaving(false);
    }
  };

  return (
    <Card padding="none">
      <CardHeader title={cm.settingsTitle} divider />
      <CardBody className="space-y-4 pt-4">
        <p className="text-xs text-muted">{cm.settingsHint}</p>
        {renderFields(limitFields)}
        <div className="space-y-2 border-t border-line pt-4">
          <h3 className="text-sm font-medium">{cm.speedTitle}</h3>
          <p className="text-xs text-muted">{cm.speedHint}</p>
        </div>
        {renderFields(speedFields)}
        <div className="flex items-center justify-end gap-2 border-t border-line pt-4">
          <Button
            variant="secondary"
            disabled={!isDirty || saving}
            onClick={() => {
              setForm(saved);
              setErrors({});
            }}
          >
            {m.common.cancel}
          </Button>
          <Button
            onClick={save}
            isLoading={saving}
            disabled={!isDirty}
            leftIcon={<Save size={14} aria-hidden="true" />}
          >
            {m.common.save}
          </Button>
        </div>
      </CardBody>
    </Card>
  );
}
