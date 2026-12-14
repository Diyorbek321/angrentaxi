/**
 * Server xato xabarlarining tarjima lug'ati (biznes qarori, 2026-10-09:
 * ilova tiliga qarab UZ yoki RU).
 *
 * NEGA LUG'AT, KALIT EMAS: 260+ `throw` joyini bittalab kalitga o'tkazish
 * katta va xavfli o'zgarish bo'lardi. Buning o'rniga xabar matnining o'zi
 * kalit: `HttpExceptionFilter` javob berishdan oldin uni shu yerdan qidiradi.
 * Lug'atda yo'q xabar O'ZGARMAY qaytadi — ya'ni yangi xabar qo'shilsa hech
 * narsa buzilmaydi, faqat tarjima qilinmay qoladi.
 *
 * `source` — kodda turgan matn; `${...}` o'rnida `{0}`, `{1}`... Tarjimada
 * shu belgilar qiymat bilan almashtiriladi.
 * `uz` yo'q — manba allaqachon o'zbekcha.
 *
 * ⚠️ Matn kodda o'zgarsa, `error-messages.spec.ts` yiqiladi — lug'atni ham
 * yangilang.
 */
import { LEGAL_DOCUMENT_TEXTS } from '../../modules/drivers/legal-document-texts';

export interface ErrorCatalogueEntry {
  source: string;
  uz?: string;
  ru: string;
}

export const ERROR_CATALOGUE: readonly ErrorCatalogueEntry[] = [
  // ─── Kirish va huquq ─────────────────────────────────────────────────
  { source: 'Invalid OTP code', uz: "SMS kod noto'g'ri", ru: 'Неверный код из SMS' },
  { source: 'OTP code has expired', uz: "SMS kodning muddati o'tgan — yangisini so'rang", ru: 'Срок действия кода истёк — запросите новый' },
  {
    source: 'Too many invalid attempts. This code has been cancelled — request a new one.',
    uz: "Juda ko'p noto'g'ri urinish. Kod bekor qilindi — yangisini so'rang.",
    ru: 'Слишком много неверных попыток. Код отменён — запросите новый.',
  },
  { source: 'Invalid or expired refresh token', uz: 'Sessiya tugagan — qaytadan kiring', ru: 'Сессия истекла — войдите снова' },
  { source: 'Account is blocked', uz: 'Hisobingiz bloklangan', ru: 'Ваш аккаунт заблокирован' },
  { source: 'Authentication required', uz: 'Avval tizimga kiring', ru: 'Сначала войдите в систему' },
  { source: 'User not found', uz: 'Foydalanuvchi topilmadi', ru: 'Пользователь не найден' },
  { source: 'Invalid token type', uz: 'Sessiya yaroqsiz — qaytadan kiring', ru: 'Сессия недействительна — войдите снова' },
  {
    source: "Xizmat vaqtincha texnik ishlar tufayli to'xtatilgan. Iltimos, keyinroq urinib ko'ring.",
    ru: 'Сервис временно приостановлен из-за технических работ. Пожалуйста, попробуйте позже.',
  },

  // ─── DTO'dagi o'z xabarlarimiz (class-validator `message`) ───────────
  { source: 'OTP code must be exactly 6 digits', uz: "SMS kod 6 ta raqamdan iborat bo'lishi kerak", ru: 'Код из SMS должен состоять из 6 цифр' },
  { source: 'Invalid phone number', uz: "Telefon raqami noto'g'ri", ru: 'Неверный номер телефона' },
  { source: '{0} must be HH:mm', uz: "«{0}» SS:dd formatida bo'lishi kerak", ru: '«{0}» — в формате ЧЧ:мм' },

  // ─── Buyurtma berish ─────────────────────────────────────────────────
  { source: "Bu hududda hozircha xizmat ko'rsatilmaymiz", ru: 'В этом районе мы пока не работаем' },
  { source: "Rejalashtirilgan vaqt formati noto'g'ri", ru: 'Неверный формат запланированного времени' },
  {
    source: "Rejalashtirilgan safar hozirdan kamida {0} daqiqa keyin bo'lishi kerak",
    ru: 'Запланированная поездка должна быть не раньше чем через {0} мин',
  },
  {
    source: "Safarni ko'pi bilan {0} kun oldin rejalashtirish mumkin",
    ru: 'Поездку можно запланировать не более чем за {0} дн.',
  },
  {
    source: 'Manzilning ikkala koordinatasi ham kerak (yoki hech biri — taksometr)',
    ru: 'Нужны обе координаты адреса (или ни одной — таксометр)',
  },
  { source: 'Manzilsiz (taksometr) buyurtma faqat taksi uchun', ru: 'Заказ без адреса (таксометр) — только для такси' },
  { source: "Oraliq bekat bilan manzil ham ko'rsatilishi kerak", ru: 'С промежуточной остановкой нужно указать и адрес назначения' },
  { source: 'Selected tariff is not available', uz: 'Tanlangan tarif hozir mavjud emas', ru: 'Выбранный тариф сейчас недоступен' },
  { source: "Posilka faqat 'Posilka' tarifi bilan beriladi", ru: 'Посылку можно отправить только по тарифу «Посылка»' },
  { source: 'Bu tarif faqat posilka uchun', ru: 'Этот тариф только для посылок' },
  {
    source: "You have an unpaid balance of {0} so'm from a previous trip. Please top up your wallet before ordering again.",
    uz: "Oldingi safardan {0} so'm to'lanmagan qarzingiz bor. Yangi buyurtmadan oldin hamyonni to'ldiring.",
    ru: 'У вас неоплаченный долг {0} сум за прошлую поездку. Пополните кошелёк перед новым заказом.',
  },
  { source: "Sabab majburiy: qarz nima uchun yopilayotganini yozing", ru: 'Укажите причину: почему закрывается долг' },
  { source: "O'z qarzingizni o'zingiz yopa olmaysiz. Boshqa xodimga murojaat qiling.", ru: 'Нельзя закрыть собственный долг. Обратитесь к другому сотруднику.' },
  {
    source: "Menejer bir martada ko'pi bilan {0} so'm qarz yopishi mumkin. Kattaroq summa uchun adminga murojaat qiling.",
    ru: 'Менеджер может закрыть не более {0} сум долга за раз. Для большей суммы обратитесь к администратору.',
  },
  { source: "Posilka ma'lumoti noto'g'ri: {0}", ru: 'Неверные данные посылки: {0}' },
  {
    source: "Naqd to'lov {0} so'mgacha. Bu buyurtmani karta bilan to'lang.",
    ru: 'Наличными — до {0} сум. Оплатите этот заказ картой.',
  },
  // Kartali buyurtma — to'lovdan oldin sotuvchiga ketmaydi (INCIDENT-POLICY §1).
  {
    source: "Karta orqali to'lov hozircha mavjud emas — naqd to'lovni tanlang",
    ru: 'Оплата картой пока недоступна — выберите оплату наличными',
  },
  {
    source: "Naqd to'lov {0} so'mgacha, karta orqali to'lov esa hozircha mavjud emas — savatni kamaytiring.",
    ru: 'Наличными — до {0} сум, а оплата картой пока недоступна — уменьшите корзину.',
  },
  {
    source: "Mijoz karta to'lovini hali tugatmagan — to'lov kelguncha buyurtmani qabul qilib bo'lmaydi",
    ru: 'Клиент ещё не завершил оплату картой — до оплаты заказ принять нельзя',
  },

  // Yetkazish hodisalari (INCIDENT-POLICY §2).
  {
    source: "Buyurtmani topshirish uchun mijozdan ilovadagi 4 xonali kodni so'rang.",
    ru: 'Чтобы передать заказ, спросите у клиента 4-значный код из приложения.',
  },
  { source: "Bu buyurtmada topshirish manzilida kutish yo'q", ru: 'Для этого заказа нет ожидания на адресе доставки' },
  {
    source: 'Manzilga yetib kelganingizni faqat yetkazish davomida belgilash mumkin',
    ru: 'Отметить прибытие на адрес можно только во время доставки',
  },
  {
    source: "Sababni tanlang: mijoz yo'q, rad etdi yoki bog'lanib bo'lmadi",
    ru: 'Выберите причину: клиента нет, отказался или недоступен',
  },
  { source: "Bu buyurtmani qaytarish yo'li bilan yopib bo'lmaydi", ru: 'Этот заказ нельзя закрыть возвратом' },
  {
    source: "Yetkazib bo'lmadi deb faqat yetkazish davomida belgilash mumkin",
    ru: 'Отметить «Не удалось доставить» можно только во время доставки',
  },
  { source: 'Bu yetkazish allaqachon qaytarilmoqda', ru: 'Эта доставка уже возвращается' },
  {
    source: 'Avval manzilga yetib kelganingizni belgilang va mijozni kuting',
    ru: 'Сначала отметьте прибытие на адрес и подождите клиента',
  },
  { source: 'Mijozni yana {0} daqiqa kuting', ru: 'Подождите клиента ещё {0} мин' },
  {
    source:
      'Bu yetkazish qaytarilmoqda — tovar qaytib kelgach sotuvchi yoki yuboruvchi qaytarishni tasdiqlaydi',
    ru: 'Эта доставка возвращается — после возврата товара продавец или отправитель подтвердит возврат',
  },
  {
    source: "Yetkazish muvaffaqiyatsiz deb belgilanmagan — qaytarishni tasdiqlab bo'lmaydi",
    ru: 'Доставка не отмечена как неудачная — подтвердить возврат нельзя',
  },
  { source: 'Izoh majburiy — nima bo‘lganini yozing', ru: 'Комментарий обязателен — опишите, что произошло' },
  { source: "Bu buyurtmada qaytarish yo'q", ru: 'У этого заказа нет возврата' },
  { source: 'Qaytarishni faqat posilka yuboruvchisi tasdiqlaydi', ru: 'Возврат подтверждает только отправитель посылки' },
  { source: 'Bu buyurtma sotuvchiniki emas', ru: 'Этот заказ не принадлежит продавцу' },
  { source: 'Bu buyurtma qaytarilmayapti', ru: 'Этот заказ не возвращается' },
  {
    source: "Manzilga {0} m dan yaqin bo'lishingiz kerak (hozir {1} m)",
    ru: 'Нужно быть ближе {0} м к адресу (сейчас {1} м)',
  },
  {
    source:
      "So'nggi {0} kunda {1} marta yetkazishni qabul qilmadingiz — ovqat va market buyurtmasini faqat karta bilan to'lash mumkin",
    ru: 'За последние {0} дн. вы {1} раз не приняли доставку — заказы еды и маркета можно оплатить только картой',
  },
  { source: "Yuk ma'lumoti noto'g'ri: {0}", ru: 'Неверные данные груза: {0}' },
  { source: 'Qaytarish allaqachon bajarilgan yoki kutilmayapti', ru: 'Возврат уже выполнен или не ожидается' },

  // ─── Buyurtma holati ─────────────────────────────────────────────────
  { source: 'Order not found', uz: 'Buyurtma topilmadi', ru: 'Заказ не найден' },
  { source: 'Order {0} not found', uz: 'Buyurtma topilmadi', ru: 'Заказ не найден' },
  { source: 'Buyurtma topilmadi', ru: 'Заказ не найден' },
  { source: 'You are not authorized to view this order', uz: "Bu buyurtmani ko'rishga ruxsatingiz yo'q", ru: 'У вас нет доступа к этому заказу' },
  { source: 'You are not authorized to cancel this order', uz: 'Bu buyurtmani bekor qila olmaysiz', ru: 'Вы не можете отменить этот заказ' },
  { source: 'Cannot cancel order with status {0}', uz: "Buyurtmani hozirgi holatida bekor qilib bo'lmaydi", ru: 'Заказ в текущем статусе отменить нельзя' },
  {
    source: 'Order is no longer in the expected state',
    uz: "Buyurtma holati o'zgargan — sahifani yangilang",
    ru: 'Статус заказа изменился — обновите страницу',
  },
  { source: 'Driver already has an active order', uz: 'Sizda allaqachon faol buyurtma bor', ru: 'У вас уже есть активный заказ' },
  {
    source: 'This order is not (or no longer) offered to you',
    uz: "Bu buyurtma sizga endi taklif qilinmayapti",
    ru: 'Этот заказ вам больше не предлагается',
  },
  {
    source: 'Sizda faol taksi buyurtmasi bor — avval uni yakunlang yoki bekor qiling',
    ru: 'У вас уже есть активный заказ такси — сначала завершите или отмените его',
  },
  { source: 'Order already has a driver', uz: 'Buyurtmani boshqa haydovchi oldi', ru: 'Заказ уже взял другой водитель' },
  { source: 'Cannot accept order with status {0}', uz: "Bu buyurtmani endi qabul qilib bo'lmaydi", ru: 'Этот заказ уже нельзя принять' },
  { source: 'Cannot mark arrived for order with status {0}', uz: "Hozir \"Yetib keldim\" deb belgilab bo'lmaydi", ru: 'Сейчас нельзя отметить «Я на месте»' },
  {
    source: 'You must be within 500m of the pickup location (currently {0}m away)',
    uz: "Olish nuqtasiga 500 m dan yaqin bo'lishingiz kerak (hozir {0} m uzoqda)",
    ru: 'Нужно быть в пределах 500 м от точки подачи (сейчас {0} м)',
  },
  { source: 'Cannot start trip for order with status {0}', uz: "Safarni hozir boshlab bo'lmaydi", ru: 'Сейчас нельзя начать поездку' },
  { source: 'Cannot complete order with status {0}', uz: "Safarni hozir yakunlab bo'lmaydi", ru: 'Сейчас нельзя завершить поездку' },
  { source: 'You are not the driver for this order', uz: 'Bu buyurtma sizga biriktirilmagan', ru: 'Этот заказ не назначен вам' },
  { source: 'Order has no driver to complete it for', uz: 'Buyurtmaga haydovchi biriktirilmagan', ru: 'К заказу не назначен водитель' },
  { source: 'Chek faqat tugagan safar uchun mavjud', ru: 'Чек доступен только для завершённой поездки' },
  { source: 'Bu buyurtma taksometrli emas', ru: 'Этот заказ не по таксометру' },
  { source: 'Taksometr faqat safar davomida ishlaydi', ru: 'Таксометр работает только во время поездки' },
  {
    source: "Posilkani topshirish uchun qabul qiluvchidan 4 xonali PIN kodni so'rang.",
    ru: 'Чтобы передать посылку, спросите у получателя 4-значный PIN-код.',
  },
  {
    source: "PIN urinishlari tugadi. Dispetcherga qo'ng'iroq qiling — u qabul qiluvchi bilan gaplashib, safarni yakunlaydi.",
    ru: 'Попытки ввода PIN закончились. Позвоните диспетчеру — он свяжется с получателем и завершит поездку.',
  },
  { source: "PIN noto'g'ri. Qolgan urinishlar: {0}.", ru: 'Неверный PIN. Осталось попыток: {0}.' },

  // ─── Chaqim, baho, topilgan buyum ────────────────────────────────────
  { source: 'Bu safar sizga tegishli emas', ru: 'Эта поездка не ваша' },
  { source: 'Chaqim faqat tugagan safar uchun beriladi', ru: 'Чаевые можно оставить только после завершения поездки' },
  { source: 'Bu buyurtmaga haydovchi biriktirilmagan', ru: 'К этому заказу не назначен водитель' },
  { source: 'Bu safar uchun chaqim allaqachon berilgan', ru: 'Чаевые за эту поездку уже оставлены' },
  { source: "Hamyonda mablag' yetarli emas. Avval hamyonni to'ldiring.", ru: 'На кошельке недостаточно средств. Сначала пополните кошелёк.' },
  { source: "Safar tugagan vaqt aniqlanmadi — chaqim berib bo'lmaydi", ru: 'Не удалось определить время окончания поездки — чаевые оставить нельзя' },
  { source: 'Chaqim safar tugaganidan keyin 24 soat ichida beriladi', ru: 'Чаевые можно оставить в течение 24 часов после поездки' },
  { source: 'Rating can only be submitted for completed orders', uz: 'Faqat tugagan safarga baho qo\'yiladi', ru: 'Оценить можно только завершённую поездку' },
  { source: 'You have already rated this order', uz: "Bu safarga allaqachon baho qo'ygansiz", ru: 'Вы уже оценили эту поездку' },
  { source: 'You are not the passenger of this order', uz: "Siz bu safarning yo'lovchisi emassiz", ru: 'Вы не пассажир этой поездки' },
  { source: 'You are not the driver of this order', uz: 'Siz bu safarning haydovchisi emassiz', ru: 'Вы не водитель этой поездки' },
  { source: 'This order has no assigned driver', uz: 'Bu buyurtmaga haydovchi biriktirilmagan', ru: 'К этому заказу не назначен водитель' },
  { source: 'Faqat yakunlangan safar uchun xabar berish mumkin', ru: 'Сообщить можно только о завершённой поездке' },
  {
    source: "Safardan {0} kundan ko'p vaqt o'tgan — qo'llab-quvvatlash xizmatiga yozing",
    ru: 'С поездки прошло больше {0} дн. — напишите в поддержку',
  },
  { source: 'Bu safar bo‘yicha xabar allaqachon yuborilgan', ru: 'Сообщение по этой поездке уже отправлено' },
  { source: 'Siz bu xabarga allaqachon javob bergansiz', ru: 'Вы уже ответили на это сообщение' },
  { source: 'Bu xabar allaqachon yopilgan', ru: 'Это сообщение уже закрыто' },
  { source: 'You are not a party to this order', uz: 'Siz bu buyurtma ishtirokchisi emassiz', ru: 'Вы не участник этого заказа' },
  { source: 'You are not a participant of this trip', uz: 'Siz bu safar ishtirokchisi emassiz', ru: 'Вы не участник этой поездки' },

  // ─── To'lov va promokod ──────────────────────────────────────────────
  { source: 'Order does not belong to you', uz: 'Bu buyurtma sizniki emas', ru: 'Этот заказ не ваш' },
  { source: 'Order must be completed before payment', uz: "To'lov safar tugagandan keyin", ru: 'Оплата — после завершения поездки' },
  { source: 'Cannot pay for a cancelled order', uz: "Bekor qilingan buyurtma uchun to'lab bo'lmaydi", ru: 'Нельзя оплатить отменённый заказ' },
  {
    source: 'Requested amount ({0}) exceeds available wallet balance ({1})',
    uz: "So'ralgan summa ({0}) hamyondagi mablag'dan ({1}) ko'p",
    ru: 'Запрошенная сумма ({0}) больше баланса кошелька ({1})',
  },
  { source: 'Promo code not found', uz: 'Promokod topilmadi', ru: 'Промокод не найден' },
  { source: 'Promo code is no longer active', uz: 'Promokod endi amal qilmaydi', ru: 'Промокод больше не действует' },
  { source: 'Promo code has expired', uz: "Promokod muddati o'tgan", ru: 'Срок действия промокода истёк' },
  { source: 'Promo code usage limit has been reached', uz: 'Promokod limiti tugagan', ru: 'Лимит использования промокода исчерпан' },
  {
    source: 'Minimum order amount for this promo code is {0} UZS',
    uz: "Bu promokod uchun eng kam buyurtma summasi — {0} so'm",
    ru: 'Минимальная сумма заказа для этого промокода — {0} сум',
  },
  { source: 'You have already used this promo code', uz: 'Bu promokoddan allaqachon foydalangansiz', ru: 'Вы уже использовали этот промокод' },
  { source: 'A referral code has already been applied to this account', uz: "Taklif kodi allaqachon kiritilgan", ru: 'Реферальный код уже применён' },
  { source: 'Invalid referral code', uz: "Taklif kodi noto'g'ri", ru: 'Неверный реферальный код' },
  { source: 'You cannot use your own referral code', uz: "O'z taklif kodingizni ishlatib bo'lmaydi", ru: 'Нельзя использовать свой реферальный код' },

  // ─── Haydovchi ───────────────────────────────────────────────────────
  { source: 'Driver profile not found', uz: 'Haydovchi profili topilmadi', ru: 'Профиль водителя не найден' },
  { source: 'Driver not found', uz: 'Haydovchi topilmadi', ru: 'Водитель не найден' },
  { source: 'Driver profile already exists for this user', uz: 'Haydovchi profili allaqachon mavjud', ru: 'Профиль водителя уже существует' },
  { source: 'This account type cannot apply to become a driver', uz: "Bu hisob turi haydovchi bo'la olmaydi", ru: 'Этот тип аккаунта не может стать водителем' },
  {
    source: 'Your account is awaiting admin approval before you can go online',
    uz: 'Hisobingiz admin tasdig\'ini kutmoqda — tasdiqlangach onlayn bo\'lasiz',
    ru: 'Ваш аккаунт ожидает одобрения администратора — после этого можно выйти на линию',
  },
  {
    source: "Hisobingiz manfiy ({0} so'm). Onlayn bo'lish uchun qarzni yoping.",
    ru: 'Ваш баланс отрицательный ({0} сум). Погасите долг, чтобы выйти на линию.',
  },
  {
    source: 'Kamida bitta xizmat turi tanlanishi shart — aks holda sizga hech qanday buyurtma kelmaydi.',
    ru: 'Выберите хотя бы один вид услуг — иначе заказы не будут приходить.',
  },
  {
    source: "«{0}» xizmatini o'chirib bo'lmaydi: hozir shu turdagi faol buyurtmani bajaryapsiz. Avval buyurtmani yakunlang.",
    ru: 'Нельзя отключить услугу «{0}»: вы выполняете активный заказ этого типа. Сначала завершите заказ.',
  },
  { source: 'Sizda ko‘rib chiqilayotgan so‘rov bor — natijasini kuting', ru: 'У вас уже есть заявка на рассмотрении — дождитесь результата' },
  { source: 'Yangi ma’lumotlar hozirgisi bilan bir xil', ru: 'Новые данные совпадают с текущими' },
  { source: 'Bu so‘rov allaqachon ko‘rib chiqilgan', ru: 'Эта заявка уже рассмотрена' },
  { source: 'File content is not a JPEG, PNG, WEBP or PDF', uz: 'Fayl JPEG, PNG, WEBP yoki PDF emas', ru: 'Файл не является JPEG, PNG, WEBP или PDF' },
  { source: 'Fayl yuborilmadi (multipart maydoni "file" kutilgan)', ru: 'Файл не отправлен' },
  { source: 'No file uploaded (expected multipart field "file")', uz: 'Fayl yuborilmadi', ru: 'Файл не отправлен' },
  { source: 'Bu yetkazish sizga biriktirilmagan', ru: 'Эта доставка не назначена вам' },
  { source: "Bu buyurtmada do'konga to'lanadigan naqd pul yo'q", ru: 'По этому заказу не нужно платить магазину наличными' },
  { source: "To'lovni tovar olinguncha belgilash mumkin", ru: 'Оплату можно отметить только до получения товара' },
  {
    source: "Avval do'konga {0} so'm to'lang va \"To'ladim\" ni bosing",
    ru: 'Сначала оплатите магазину {0} сум и нажмите «Оплатил»',
  },
  { source: 'Only drivers can update location', uz: 'Joylashuvni faqat haydovchi yuboradi', ru: 'Местоположение отправляет только водитель' },

  // ─── Ovqat va market (mijoz) ─────────────────────────────────────────
  { source: 'Restaurant not found', uz: 'Restoran topilmadi', ru: 'Ресторан не найден' },
  { source: 'Store not found', uz: "Do'kon topilmadi", ru: 'Магазин не найден' },
  { source: 'Product not found', uz: 'Mahsulot topilmadi', ru: 'Товар не найден' },
  { source: 'Dish {0} not found in this restaurant', uz: 'Taom bu restoranda topilmadi', ru: 'Блюдо не найдено в этом ресторане' },
  { source: 'Product {0} not found in this store', uz: "Mahsulot bu do'konda topilmadi", ru: 'Товар не найден в этом магазине' },
  { source: '"{0}" is not available', uz: '"{0}" hozir mavjud emas', ru: '«{0}» сейчас недоступно' },
  { source: 'Not enough stock for "{0}"', uz: '"{0}" yetarli emas', ru: 'Недостаточно товара «{0}»' },
  {
    source: 'No active delivery tariff configured for food orders',
    uz: 'Yetkazish hozircha ishlamayapti',
    ru: 'Доставка временно недоступна',
  },
  {
    source: 'No active delivery tariff configured for market orders',
    uz: 'Yetkazish hozircha ishlamayapti',
    ru: 'Доставка временно недоступна',
  },

  // ─── Hisobni o'chirish — ACCOUNT_DELETION_* ─────────────────────────
  { source: "Hisobni hozir o'chirib bo'lmaydi", ru: 'Сейчас удалить аккаунт нельзя' },
  {
    source: 'Faol buyurtmangiz bor — avval uni yakunlang yoki bekor qiling',
    ru: 'У вас есть активный заказ — сначала завершите или отмените его',
  },
  {
    source: "Pul yechish so'rovingiz ko'rib chiqilmoqda — yakunlanishini kuting",
    ru: 'Ваша заявка на вывод средств на рассмотрении — дождитесь её завершения',
  },
  { source: 'Hamyoningizda pul bor — avval uni yechib oling', ru: 'В кошельке есть деньги — сначала выведите их' },
  { source: 'Platformaga qarzingiz bor — avval uni yoping', ru: 'У вас есть долг перед платформой — сначала погасите его' },
  {
    source: "Bu turdagi hisobni ilovadan o'chirib bo'lmaydi — qo'llab-quvvatlash xizmatiga murojaat qiling",
    ru: 'Этот тип аккаунта нельзя удалить из приложения — обратитесь в поддержку',
  },

  // ─── Oferta roziligi — LEGAL_TERMS_NOT_ACCEPTED / LEGAL_VERSION_OUTDATED ─
  {
    source:
      "Onlayn chiqish uchun haydovchi ofertasining yangi tahririni qabul qiling. Ilovani yangilang va «Shartlar» oynasida «Qabul qilaman» tugmasini bosing.",
    ru: 'Чтобы выйти на линию, примите новую редакцию оферты для водителей. Обновите приложение и нажмите «Принимаю» в окне «Условия».',
  },
  {
    source: "Hujjatning yangi tahriri chiqdi — sahifani yangilab, qaytadan o'qing.",
    ru: 'Вышла новая редакция документа — обновите страницу и прочитайте заново.',
  },
  { source: 'Bu hujjat sizning hisobingizga tegishli emas: {0}', ru: 'Этот документ не относится к вашему аккаунту: {0}' },

  // ─── Huquqiy talablar (VMQ 200) — LEGAL_NOT_ELIGIBLE ────────────────
  {
    source: "Taksi uchun onlayn chiqa olmaysiz: {0}. Ilovadagi «Hujjatlar» bo'limida to'ldiring.",
    ru: 'Нельзя выйти на линию такси: {0}. Заполните раздел «Документы» в приложении.',
  },
  {
    source: "«Taksi» xizmatini yoqib bo'lmadi: {0}. Ilovadagi «Hujjatlar» bo'limida to'ldiring.",
    ru: 'Не удалось включить услугу «Такси»: {0}. Заполните раздел «Документы» в приложении.',
  },
  { source: "Tug'ilgan sana kiritilmagan", ru: 'Не указана дата рождения' },
  { source: "Haydovchi kamida {0} yoshda bo'lishi shart (VMQ 200)", ru: 'Водителю должно быть не менее {0} лет (ПКМ № 200)' },
  { source: 'Haydovchilik guvohnomasi berilgan sana kiritilmagan', ru: 'Не указана дата выдачи водительского удостоверения' },
  { source: "B toifali haydovchilik staji kamida {0} yil bo'lishi shart", ru: 'Стаж вождения категории B должен быть не менее {0} лет' },
  { source: 'Avtomobil ishlab chiqarilgan yili kiritilmagan', ru: 'Не указан год выпуска автомобиля' },
  {
    source: "Avtomobil {0} yildan eski — shahar ichida taksi sifatida ishlatib bo'lmaydi",
    ru: 'Автомобилю больше {0} лет — его нельзя использовать как такси в городе',
  },
  {
    source: "Soliq maqomi yo'q: o'zini o'zi band qilgan yoki YaTT sifatida ro'yxatdan o'ting",
    ru: 'Нет налогового статуса: зарегистрируйтесь как самозанятый или ИП',
  },
  { source: 'JShShIR (PINFL, 14 raqam) kiritilmagan', ru: 'Не указан ПИНФЛ (14 цифр)' },
  { source: 'YaTT uchun STIR (INN, 9 raqam) kiritilishi shart', ru: 'Для ИП обязательно указать ИНН (9 цифр)' },
  {
    source: "Taksi haydovchisi O'zbekiston Respublikasi fuqarosi bo'lishi shart",
    ru: 'Водитель такси должен быть гражданином Республики Узбекистан',
  },
  { source: 'Taksi litsenziya varaqasi raqami kiritilmagan', ru: 'Не указан номер лицензионной карточки такси' },
  { source: "«{0}» yuklanmagan, rad etilgan yoki muddati o'tgan", ru: '«{0}» не загружен, отклонён или просрочен' },
  // Hujjat nomlari — yuqoridagi sabab ichida `{0}` bo'lib keladi.
  ...Object.values(LEGAL_DOCUMENT_TEXTS).map((text) => ({ source: text.label, ru: text.ru.label })),

  // ─── Smena (SHIFT_PASS_*) ────────────────────────────────────────────
  { source: 'Smena hozircha mavjud emas', ru: 'Смена пока недоступна' },
  {
    source: 'Sizda faol smena bor — u tugagach yangisini oling',
    ru: 'У вас уже есть активная смена — новую можно купить после её окончания',
  },
  {
    source: "Hamyonda mablag' yetarli emas: smena narxi {0} so'm, balansingiz {1} so'm. Avval hamyonni to'ldiring.",
    ru: 'Недостаточно средств: смена стоит {0} сум, на балансе {1} сум. Сначала пополните кошелёк.',
  },

  // ─── Sotuvchiga hamyon orqali o'tkazma (WALLET_INSUFFICIENT_FOR_VENDOR) ─
  {
    source:
      "Hamyonda mablag' yetarli emas: do'konga {0} so'm o'tkazish kerak, balansingiz {1} so'm. Avval hamyonni to'ldiring.",
    ru: 'Недостаточно средств: нужно перевести заведению {0} сум, на балансе {1} сум. Сначала пополните кошелёк.',
  },

  // ─── Hamyonni to'ldirish (WALLET_TOPUP_*) ────────────────────────────
  {
    source: "Hamyonni karta orqali to'ldirish hozircha yoqilmagan. Dispetcherga murojaat qiling.",
    ru: 'Пополнение кошелька картой пока не включено. Обратитесь к диспетчеру.',
  },
  { source: "Summa {0} so'mdan {1} so'mgacha bo'lishi kerak", ru: 'Сумма должна быть от {0} до {1} сум' },
  { source: "Bu to'lov tizimi hali ulanmagan. Boshqasini tanlang.", ru: 'Эта платёжная система ещё не подключена. Выберите другую.' },
  {
    source: "To'lov tizimiga ulanib bo'lmadi. Birozdan keyin urinib ko'ring.",
    ru: 'Не удалось подключиться к платёжной системе. Попробуйте чуть позже.',
  },
  { source: "To'ldirish topilmadi", ru: 'Пополнение не найдено' },
  {
    source: "To'lanmagan to'ldirishlar juda ko'p ({0} ta). Avvalgisini yakunlang yoki muddati o'tishini kuting.",
    ru: 'Слишком много неоплаченных пополнений ({0}). Завершите предыдущее или дождитесь истечения его срока.',
  },

  // ─── Food/Market UX v5 (docs/specs/food-market-ux-v5.md) ─────────────
  {
    source: "Restoran buyurtmani qabul qildi — bekor qilish uchun qo'llab-quvvatlashga yozing",
    ru: 'Ресторан уже принял заказ — для отмены напишите в поддержку',
  },
  {
    source: "Do'kon buyurtmani qabul qildi — bekor qilish uchun qo'llab-quvvatlashga yozing",
    ru: 'Магазин уже принял заказ — для отмены напишите в поддержку',
  },
  { source: 'Bu promokod ushbu xizmatda amal qilmaydi', ru: 'Этот промокод не действует для этого сервиса' },
  { source: 'Aksiya topilmadi', ru: 'Акция не найдена' },
  { source: "Foizli chegirma 1 dan 90 gacha bo'lishi kerak", ru: 'Процентная скидка должна быть от 1 до 90' },
  { source: "Chegirma summasi 0 dan katta bo'lishi kerak", ru: 'Сумма скидки должна быть больше 0' },
  { source: 'Aksiya tugash vaqti boshlanishidan keyin bo‘lishi kerak', ru: 'Окончание акции должно быть позже её начала' },
  { source: 'Chegirma summasi taom narxidan kichik bo‘lishi kerak', ru: 'Сумма скидки должна быть меньше цены товара' },
  { source: 'Kamida bitta kategoriya tanlang', ru: 'Выберите хотя бы одну категорию' },
  { source: 'Kategoriya topilmadi', ru: 'Категория не найдена' },
  {
    source: "SMS xizmati vaqtincha ishlamayapti. Birozdan keyin qayta urinib ko'ring.",
    ru: 'SMS-сервис временно недоступен. Попробуйте ещё раз чуть позже.',
  },
  { source: 'Kamida bitta taom yoki mahsulot tanlang', ru: 'Выберите хотя бы одно блюдо или товар' },
  { source: 'Taom yoki mahsulot topilmadi', ru: 'Блюдо или товар не найдены' },

  // ─── Xavfsizlik (security review 2026-10-15) ──────────────────────────
  {
    source: "Karta orqali to'ldirilgan {0} so'm {1} kun davomida yechib olinmaydi. Hozir yechish mumkin: {2} so'm.",
    ru: 'Пополнение картой на {0} сум нельзя вывести в течение {1} дн. Сейчас доступно к выводу: {2} сум.',
  },
  {
    source:
      "Karta orqali to'ldirilgan {0} so'm {1} kun davomida va bonus {2} so'm yechib olinmaydi (bonus faqat komissiya, soliq va smenaga sarflanadi). Hozir yechish mumkin: {3} so'm.",
    ru: 'Пополнение картой на {0} сум (в течение {1} дн.) и бонус {2} сум нельзя вывести (бонус расходуется только на комиссию, налог и смену). Сейчас доступно к выводу: {3} сум.',
  },
  {
    source:
      "Bonus {0} so'm yechib olinmaydi — u faqat komissiya, soliq va smenaga sarflanadi. Hozir yechish mumkin: {1} so'm.",
    ru: 'Бонус {0} сум нельзя вывести — он расходуется только на комиссию, налог и смену. Сейчас доступно к выводу: {1} сум.',
  },
  {
    source:
      "Hujjatingiz tasdiqlangan: JShShIR, STIR, soliq maqomi va tug'ilgan sanani endi faqat dispetcher o'zgartira oladi. Qo'llab-quvvatlash xizmatiga murojaat qiling.",
    ru: 'Ваш документ подтверждён: ПИНФЛ, ИНН, налоговый статус и дату рождения теперь может изменить только диспетчер. Обратитесь в службу поддержки.',
  },
  { source: "Bu JShShIR boshqa haydovchi profilida ro'yxatdan o'tgan", ru: 'Этот ПИНФЛ уже зарегистрирован у другого водителя' },
  { source: "Bu STIR boshqa haydovchi profilida ro'yxatdan o'tgan", ru: 'Этот ИНН уже зарегистрирован у другого водителя' },
  {
    source: "Menejer bir martada ko'pi bilan {0} so'm tuzatishi mumkin. Kattaroq summa uchun adminga murojaat qiling.",
    ru: 'Менеджер может скорректировать не более {0} сум за раз. Для большей суммы обратитесь к администратору.',
  },
  { source: "Summa butun son va {0} so'mdan oshmasligi kerak", ru: 'Сумма должна быть целым числом и не больше {0} сум' },
  { source: "Summa butun so'mda bo'lishi kerak", ru: 'Сумма должна быть в целых сумах' },

  // ─── Boshqa ──────────────────────────────────────────────────────────
  { source: 'Favorite address not found', uz: 'Saqlangan manzil topilmadi', ru: 'Сохранённый адрес не найден' },
  { source: 'You do not have access to this favorite address', uz: "Bu manzilga ruxsatingiz yo'q", ru: 'У вас нет доступа к этому адресу' },
  { source: 'You cannot access this support thread', uz: "Bu murojaatga ruxsatingiz yo'q", ru: 'У вас нет доступа к этому обращению' },
  { source: 'No route found', uz: 'Marshrut topilmadi', ru: 'Маршрут не найден' },
  { source: 'A user with this phone number already exists', uz: "Bu raqam bilan foydalanuvchi allaqachon bor", ru: 'Пользователь с этим номером уже существует' },
  { source: 'Shahar topilmadi: {0}', ru: 'Город не найден: {0}' },

  // ─── Shaharlararo ───────────────────────────────────────────────────
  { source: 'Shaharlararo qatnov hozircha mavjud emas', ru: 'Междугородние поездки пока недоступны' },
  {
    source: "Shaharlararo band faqat «Shaharlararo» bo'limi orqali bekor qilinadi yoki o'zgartiriladi",
    ru: 'Междугородную бронь можно отменить или изменить только в разделе «Междугородние»',
  },
  {
    source: "Shaharlararo qatnov faqat qatnovlar ro'yxatidan band qilinadi",
    ru: 'Междугороднюю поездку можно забронировать только из списка рейсов',
  },
  {
    source: "Avval «Xizmatlar» bo'limida «Shaharlararo» ni yoqing",
    ru: 'Сначала включите «Междугородние» в разделе «Услуги»',
  },
  {
    source: "Hisobingiz manfiy ({0} so'm). Qatnov e'lon qilish uchun qarzni yoping.",
    ru: 'Ваш баланс отрицательный ({0} сум). Погасите долг, чтобы опубликовать рейс.',
  },
  { source: 'Shaharlararo uchun hujjatlar yetishmaydi: {0}', ru: 'Для междугородних не хватает документов: {0}' },
  {
    source: "«Shaharlararo» qatnov uchun hujjatlar yetarli emas: {0}. Ilovadagi «Hujjatlar» bo'limida to'ldiring.",
    ru: 'Недостаточно документов для междугородних поездок: {0}. Заполните раздел «Документы» в приложении.',
  },
  { source: "Qatnov kamida {0} daqiqa oldin e'lon qilinadi", ru: 'Рейс нужно публиковать минимум за {0} мин' },
  {
    source: "Qatnovni ko'pi bilan {0} kun oldinga e'lon qilish mumkin",
    ru: 'Рейс можно опубликовать не более чем на {0} дн. вперёд',
  },
  {
    source: "O'rindiqlar soni {0}–{1} oralig'ida bo'lishi kerak",
    ru: 'Количество мест должно быть от {0} до {1}',
  },
  { source: "Bu yo'nalishda Comfort klass yo'q", ru: 'На этом направлении нет класса Comfort' },
  {
    source: 'Comfort qatnov uchun avtomobilingiz Comfort darajasiga tasdiqlanmagan',
    ru: 'Ваш автомобиль не подтверждён для класса Comfort',
  },
  {
    source: 'Shu vaqtga yaqin (±3 soat) boshqa qatnovingiz bor',
    ru: 'У вас уже есть рейс близко к этому времени (±3 ч)',
  },
  {
    source: "Yo'lga chiqqan yoki yakunlangan qatnovni bekor qilib bo'lmaydi",
    ru: 'Нельзя отменить рейс, который уже в пути или завершён',
  },
  { source: 'Qatnov topilmadi', ru: 'Рейс не найден' },
  { source: "Yo'nalish topilmadi yoki faol emas", ru: 'Направление не найдено или неактивно' },
  { source: "Sana noto'g'ri (YYYY-MM-DD)", ru: 'Неверная дата (ГГГГ-ММ-ДД)' },  { source: "O'rindiqlar soni 1–{0} bo'lishi kerak", ru: 'Количество мест должно быть от 1 до {0}' },
  { source: "Shaharlararo qatnov hozircha faqat naqd to'lanadi", ru: 'Междугородние поездки пока оплачиваются только наличными' },
  { source: "Olib ketish joyi qatnov boshlanadigan shahar ichida bo'lishi kerak", ru: 'Место посадки должно быть в городе отправления' },
  { source: "Tushish joyi qatnov manzili hududida bo'lishi kerak", ru: 'Место высадки должно быть в зоне пункта назначения' },
  { source: "Nuqtaning davom sozlamasi noto'g'ri", ru: 'Неверные настройки продолжения по городу для пункта' },
  { source: "Davom masofasi 0–{0} km bo'lishi kerak", ru: 'Расстояние продолжения должно быть 0–{0} км' },
  { source: "Davom masofasi nuqta radiusidan katta bo'lishi kerak", ru: 'Расстояние продолжения должно быть больше радиуса пункта' },
  { source: "Km narxi 0–{0} so'm oralig'ida butun son bo'lishi kerak", ru: 'Цена за км должна быть целым числом от 0 до {0} сум' },
  { source: "Comfort km narxi Start'dan arzon bo'lishi mumkin emas", ru: 'Цена за км Comfort не может быть ниже Start' },
  { source: "Davom yoqilgan bo'lsa km narxi 0 dan katta bo'lishi kerak", ru: 'При включённом продолжении цена за км должна быть больше 0' },
  { source: "Butun mashinani olib bo'lmaydi — o'rindiqlar allaqachon band", ru: 'Нельзя забронировать весь автомобиль — места уже заняты' },
  { source: "Bu qatnovda yetarli bo'sh joy qolmadi", ru: 'В этом рейсе не осталось достаточно свободных мест' },
  // Kuryer transporti (059).
  { source: "Tug'ilgan sanangizni kiriting", ru: 'Укажите дату рождения' },
  {
    source: "Kuryer bo'lib ishlash uchun kamida {0} yoshda bo'lishingiz kerak",
    ru: 'Чтобы работать курьером, вам должно быть не меньше {0} лет',
  },
  { source: '{0} faqat avtomobilda bajariladi.', ru: '{0}: только на автомобиле.' },
  {
    source: "Tanlangan o'rindiq hozirgina band qilindi — boshqa joy tanlang",
    ru: 'Выбранное место только что заняли — выберите другое',
  },
  {
    source: "Tanlangan o'rindiqlar noto'g'ri — joylarni qaytadan tanlang",
    ru: 'Выбранные места недействительны — выберите места заново',
  },
  {
    source: "So'nggi {0} kunda {1} marta kech bekor qilgansiz yoki kelmagansiz — shaharlararo band vaqtincha yopiq. Yordam uchun qo'llab-quvvatlash xizmatiga yozing",
    ru: 'За последние {0} дн. вы {1} раз(а) поздно отменили бронь или не пришли — бронирование междугородних поездок временно закрыто. Напишите в поддержку',
  },
  { source: 'Bu qatnovda sizning bandingiz allaqachon bor', ru: 'У вас уже есть бронь в этом рейсе' },
  { source: 'Band topilmadi', ru: 'Бронь не найдена' },
  { source: "Haydovchi yo'lovchilarni yig'ishni boshlagan — bandni endi ilovadan bekor qilib bo'lmaydi", ru: 'Водитель уже начал сбор пассажиров — бронь нельзя отменить в приложении' },
  { source: "Yo'lovchilarni yig'ishni hozir boshlab bo'lmaydi", ru: 'Сейчас нельзя начать сбор пассажиров' },
  { source: 'Avval joriy safarni yakunlang', ru: 'Сначала завершите текущую поездку' },
  { source: "Qatnov holati o'zgargan", ru: 'Статус рейса изменился' },
  { source: "Hozir jo'nab bo'lmaydi", ru: 'Сейчас нельзя отправиться' },
  { source: "«Kelmadi» faqat yo'lovchilarni yig'ish paytida belgilanadi", ru: '«Не пришёл» можно отметить только во время сбора пассажиров' },
  { source: "Band holati o'zgargan", ru: 'Статус брони изменился' },
  { source: "Shaharlararo qatnovda yo'lovchilar «Jo'nash» tugmasi bilan birga yo'lga chiqadi", ru: 'В междугороднем рейсе пассажиры отправляются вместе по кнопке «Отправиться»' },
  // ─── Shaharlararo: tumanlar va aylanma (039) ─────────────────────────
  { source: "Bu nuqtada shahar ichiga davom yo'q — tuman tanlab bo'lmaydi", ru: 'В этом пункте нет продолжения по городу — районы выбрать нельзя' },
  { source: 'Tanlangan tuman bu nuqtaga tegishli emas yoki faol emas', ru: 'Выбранный район не относится к этому пункту или неактивен' },
  { source: "Tuman nomi bo'sh bo'lishi mumkin emas", ru: 'Название района не может быть пустым' },
  { source: "Tuman radiusi {0}–{1} km bo'lishi kerak", ru: 'Радиус района должен быть {0}–{1} км' },
  { source: 'Bu nuqtada shu nomli tuman allaqachon bor', ru: 'В этом пункте уже есть район с таким названием' },
  { source: 'Tuman topilmadi', ru: 'Район не найден' },
  {
    source: 'Bu qatnov sizning tumaningizga bormaydi (faqat: {0}). Boshqa qatnovni tanlang',
    ru: 'Этот рейс не едет в ваш район (только: {0}). Выберите другой рейс',
  },
  {
    source: 'Bu qatnov sizning manzilingizga katta aylanma qiladi (+{0} daqiqa). Boshqa qatnovni tanlang',
    ru: 'Этому рейсу придётся сильно отклониться к вашему адресу (+{0} мин). Выберите другой рейс',
  },
  // ─── Shikoyat va hodisa (INCIDENT-POLICY §3) — ACCOUNT_SUSPENDED / INCIDENT_* ─
  { source: "Hisobingiz {0} gacha vaqtincha to'xtatilgan: {1}. Bu muddatda onlayn chiqa olmaysiz.", ru: 'Ваш аккаунт временно приостановлен до {0}: {1}. В этот период нельзя выйти на линию.' },
  { source: "Hisobingiz {0} gacha vaqtincha to'xtatilgan: {1}. Bu muddatda yangi buyurtma bera olmaysiz.", ru: 'Ваш аккаунт временно приостановлен до {0}: {1}. В этот период нельзя оформлять новые заказы.' },
  { source: "Bu sababni tanlab bo'lmaydi", ru: 'Эту причину выбрать нельзя' },
  { source: 'Siz bu buyurtma ishtirokchisi emassiz', ru: 'Вы не участник этого заказа' },
  { source: "O'zingiz haqingizda shikoyat qoldirib bo'lmaydi", ru: 'Нельзя пожаловаться на самого себя' },
  { source: "Bu buyurtma bo'yicha murojaatingiz ko'rib chiqilmoqda", ru: 'Ваше обращение по этому заказу уже рассматривается' },
  { source: 'Murojaat topilmadi', ru: 'Обращение не найдено' },
  { source: "Ko'rib chiqilgan murojaatga foto qo'shib bo'lmaydi", ru: 'К рассмотренному обращению нельзя добавить фото' },
  { source: "Ko'pi bilan {0} ta foto", ru: 'Не более {0} фото' },
  { source: 'Foto topilmadi', ru: 'Фото не найдено' },
  { source: "Bu qarorga e'tiroz bildirib bo'lmaydi", ru: 'Это решение нельзя обжаловать' },
  { source: 'Shikoyat buyurtma tugaganidan keyin {0} kun ichida qoldiriladi', ru: 'Жалобу можно оставить в течение {0} дн. после завершения заказа' },
  { source: "Bugun juda ko'p murojaat yubordingiz — ertaga urinib ko'ring", ru: 'Сегодня отправлено слишком много обращений — попробуйте завтра' },
  { source: 'Faqat JPEG, PNG yoki WEBP rasm yuklash mumkin', ru: 'Можно загрузить только изображение JPEG, PNG или WEBP' },
  { source: 'Bloklash sababini yozing (kamida 3 belgi)', ru: 'Укажите причину блокировки (не менее 3 символов)' },
  { source: 'Qaror izohini yozing (kamida 3 belgi)', ru: 'Напишите комментарий к решению (не менее 3 символов)' },
  { source: "Murojaat allaqachon ko'rib chiqilgan", ru: 'Обращение уже рассмотрено' },
  { source: 'Bu murojaatni faqat admin hal qiladi', ru: 'Это обращение решает только администратор' },
  { source: 'Natijalar qoidaga mos emas', ru: 'Меры не соответствуют правилам' },
  { source: 'Murojaatni boshqa menejer olgan', ru: 'Обращение уже взял другой менеджер' },
  { source: "«Harakatsiz» boshqa natija bilan birga bo'lmaydi", ru: '«Без мер» нельзя сочетать с другими мерами' },
  { source: 'Har bir natija turi bir marta tanlanadi', ru: 'Каждую меру можно выбрать один раз' },
  { source: "Bu hodisada shikoyat qilingan shaxs yo'q", ru: 'В этом обращении нет лица, на которое жалуются' },
  { source: 'Bloklashni faqat admin qiladi', ru: 'Блокирует только администратор' },
  { source: "Faqat haydovchi yoki yo'lovchini to'xtatish mumkin", ru: 'Приостановить можно только водителя или пассажира' },
  { source: "To'xtatish 1–{0} kun bo'lishi kerak", ru: 'Приостановка — от 1 до {0} дн.' },
  { source: 'Pul natijasi uchun «Haydovchi moliyasi» ruxsati kerak', ru: 'Для денежной меры нужно право «Финансы водителей»' },
  { source: "Summa musbat butun son bo'lishi kerak", ru: 'Сумма должна быть целым положительным числом' },
  { source: "Summa {0} so'mdan oshmasligi kerak", ru: 'Сумма не должна превышать {0} сум' },
  { source: "Qaytarish uchun mijoz yo'q", ru: 'Нет клиента для возврата' },
  { source: 'Kartaga qaytarish faqat ovqat/market buyurtmasida', ru: 'Возврат на карту — только для заказов еды/маркета' },
  { source: "Kompensatsiya uchun haydovchi yo'q", ru: 'Нет водителя для компенсации' },
  { source: "Jarima faqat haydovchi yoki yo'lovchiga", ru: 'Штраф — только водителю или пассажиру' },
  { source: "Rad etilgan murojaatda natija bo'lmaydi", ru: 'У отклонённого обращения не может быть мер' },
  { source: "E'tiroz bo'yicha qarorni tanlang", ru: 'Выберите решение по апелляции' },
  { source: "Kartaga qaytarish faqat kartada to'langan ovqat/market buyurtmasida", ru: 'Возврат на карту — только для оплаченных картой заказов еды/маркета' },
  { source: 'Qaytariladigan summa buyurtma summasidan oshmasligi kerak', ru: 'Сумма возврата не должна превышать сумму заказа' },
  { source: "Bu hodisada haydovchi yo'q", ru: 'В этом обращении нет водителя' },
  { source: 'Haydovchi profili topilmadi', ru: 'Профиль водителя не найден' },
  // ─── Xavfsizlik (INCIDENT-POLICY §4) — SOS, ulashish, qo'ng'iroq ─────
  { source: 'SOS yopish izohini yozing (kamida 3 belgi)', ru: 'Напишите комментарий к закрытию SOS (не менее 3 символов)' },
  { source: 'SOS allaqachon yopilgan', ru: 'SOS уже закрыт' },
  {
    source: "Safarni haydovchi biriktirilgandan keyin va tugaguncha ulashish mumkin",
    ru: 'Поделиться поездкой можно после назначения водителя и до её завершения',
  },
  { source: 'Bu safar uchun havolalar soni chegarasiga yetdi', ru: 'Достигнут лимит ссылок для этой поездки' },
  { source: 'Havola topilmadi', ru: 'Ссылка не найдена' },
  { source: 'Havola muddati tugagan', ru: 'Срок действия ссылки истёк' },
  { source: "Qo'ng'iroq faqat faol buyurtma davomida mumkin", ru: 'Позвонить можно только во время активного заказа' },
  { source: 'Qarshi tomon raqami mavjud emas', ru: 'Номер собеседника недоступен' },
  // ─── Taksi: bekor qilish, kelmaslik, uzilish (INCIDENT-POLICY §5) ────
  { source: "Bekor qilish endi {0} so'm turadi. Qayta tasdiqlang", ru: 'Отмена теперь стоит {0} сум. Подтвердите ещё раз' },
  {
    source: "Yo'lovchini yana biroz kuting — kelmaganini keyinroq belgilash mumkin",
    ru: 'Подождите пассажира ещё немного — отметить неявку можно позже',
  },
  { source: "Bu buyurtmada «yo'lovchi chiqmadi» belgilanmaydi", ru: 'Для этого заказа нельзя отметить «пассажир не вышел»' },
  { source: 'Avval manzilga yetib kelganingizni belgilang', ru: 'Сначала отметьте, что вы прибыли на место' },
  { source: 'Faqat boshlangan safarni uzish mumkin', ru: 'Прервать можно только начатую поездку' },
  {
    source: "Bu buyurtmani uzib bo'lmaydi — yetkazishni boshqa kuryerga biriktiring",
    ru: 'Этот заказ нельзя прервать — назначьте доставку другому курьеру',
  },
  // Bitta raqam bilan ikkala ilova (orders/driver-as-passenger.ts).
  { source: "O'z buyurtmangizni qabul qila olmaysiz", ru: 'Нельзя принять собственный заказ' },
  {
    source: 'Haydovchi sifatida liniyadasiz — taksi chaqirish uchun avval liniyadan chiqing',
    ru: 'Вы на линии как водитель — чтобы вызвать такси, сначала уйдите с линии',
  },
  {
    source: 'Sizda haydovchi sifatida faol safar bor — avval uni yakunlang',
    ru: 'У вас есть активная поездка в качестве водителя — сначала завершите её',
  },
  {
    source: "Haydovchi hamyoni bilan taksi uchun to'lab bo'lmaydi — naqd yoki karta tanlang",
    ru: 'Кошельком водителя нельзя оплатить такси — выберите наличные или карту',
  },
  {
    source:
      "Sizda yo'lovchi sifatida faol buyurtma bor — liniyaga chiqishdan oldin uni yakunlang yoki bekor qiling",
    ru: 'У вас есть активный заказ в качестве пассажира — завершите или отмените его перед выходом на линию',
  },
];
