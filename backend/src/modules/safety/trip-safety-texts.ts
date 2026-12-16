import type { AppLanguage } from '../../common/i18n/error-messages';
import type { PushText } from '../notifications/push-text';
import { TripSafetyCheckKind } from '../../database/entities/trip-safety-check.entity';

const BODIES: Record<TripSafetyCheckKind, Record<AppLanguage, string>> = {
  [TripSafetyCheckKind.LONG_STOP]: {
    uz: "Mashina uzoq vaqtdan beri to'xtab turibdi. Yordam kerakmi?",
    ru: 'Машина долго стоит на месте. Нужна помощь?',
  },
  [TripSafetyCheckKind.ROUTE_DEVIATION]: {
    uz: 'Mashina manzildan uzoqlashmoqda. Yordam kerakmi?',
    ru: 'Машина удаляется от пункта назначения. Нужна помощь?',
  },
  [TripSafetyCheckKind.SIGNAL_LOST]: {
    uz: "Haydovchi bilan aloqa uzildi. Yordam kerakmi?",
    ru: 'Связь с водителем потеряна. Нужна помощь?',
  },
};

/** "Hammasi joyidami?" push matni — yo'lovchi tilida. */
export function tripSafetyCheckText(kind: TripSafetyCheckKind, language: AppLanguage = 'uz'): PushText {
  const title = language === 'ru' ? 'Всё в порядке?' : 'Hammasi joyidami?';
  const body = (BODIES[kind] ?? BODIES[TripSafetyCheckKind.LONG_STOP])[language] ?? BODIES[kind].uz;
  return { title, body };
}
