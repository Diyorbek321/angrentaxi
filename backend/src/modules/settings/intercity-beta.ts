import { AsyncLocalStorage } from 'node:async_hooks';

/**
 * Shaharlararo YOPIQ SINOV konteksti (migr 058).
 *
 * `intercity_enabled = false` bo'lsa ham `intercity_beta_phones` dagi
 * foydalanuvchi xizmatni to'liq ko'rishi kerak. Lekin "yoqilganmi"
 * tekshiruvi o'nlab joyda (`settings.isIntercityEnabled()`) va ularning
 * hech biri foydalanuvchini bilmaydi. Har biriga foydalanuvchini uzatish
 * o'rniga so'rov `IntercityBetaInterceptor` da shu kontekstda bajariladi va
 * `SettingsService` bayroqni KONTEKSTGA qarab qaytaradi.
 *
 * ⚠️ Kontekst faqat AUTENTIFIKATSIYA qilingan, ro'yxatdagi foydalanuvchi
 * so'rovida yoqiladi. Cron va ommaviy `/settings/public` unga tushmaydi —
 * ular haqiqiy bayroqni ko'radi.
 */
const storage = new AsyncLocalStorage<{ beta: true }>();

export function runAsIntercityBeta<T>(fn: () => T): T {
  return storage.run({ beta: true }, fn);
}

export function intercityBetaActive(): boolean {
  return storage.getStore()?.beta === true;
}

/**
 * Raqamni `users.phone` yozuviga keltiradi: faqat raqamlar, `+` bilan.
 * "+998 90 123-45-67", "998901234567" → "+998901234567". 9 xonali mahalliy
 * raqamga 998 qo'shiladi.
 */
export function normalizeBetaPhone(raw: string): string | null {
  const digits = raw.replace(/\D/g, '');
  if (digits.length === 9) return `+998${digits}`;
  if (digits.length === 12 && digits.startsWith('998')) return `+${digits}`;
  return null;
}
