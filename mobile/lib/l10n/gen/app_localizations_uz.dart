// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get accDeleteBlockedTitle => 'Hozir o\'chirib bo\'lmaydi';

  @override
  String get accDeleteBody =>
      'Telefon raqamingiz, ismingiz va kirish ma\'lumotlari o\'chiriladi, barcha qurilmalarda tizimdan chiqasiz. Buni qaytarib bo\'lmaydi. Safar va to\'lov yozuvlari qonun bo\'yicha shaxssiz holda saqlanadi.';

  @override
  String get accDeleteButton => 'Hisobni o\'chirish';

  @override
  String get accDeleteConfirm => 'O\'chirish';

  @override
  String get accDeleteOk => 'Tushunarli';

  @override
  String get accDeleteTitle => 'Hisobni o\'chirasizmi?';

  @override
  String get accDeleted => 'Hisobingiz o\'chirildi';

  @override
  String get accPrivacyPolicy => 'Maxfiylik siyosati';

  @override
  String get addCardCodeInvalid => 'Kodni kiriting';

  @override
  String get addCardCodeLabel => 'SMS kod';

  @override
  String addCardCodeSentTo(String phone) {
    return 'Kod $phone raqamiga yuborildi';
  }

  @override
  String get addCardCodeTitle => 'SMS kodni kiriting';

  @override
  String get addCardConfirm => 'Tasdiqlash';

  @override
  String get addCardContinue => 'Davom etish';

  @override
  String get addCardExpiryInvalid => 'Muddatni OO/YY ko\'rinishida kiriting';

  @override
  String get addCardExpiryLabel => 'Amal qilish muddati (OO/YY)';

  @override
  String get addCardNumberInvalid => '16 xonali karta raqamini kiriting';

  @override
  String get addCardNumberLabel => 'Karta raqami';

  @override
  String get addCardResend => 'Kodni qayta yuborish';

  @override
  String addCardResendIn(int seconds) {
    return 'Qayta yuborish: $seconds s';
  }

  @override
  String get addCardSecureNote =>
      'Karta ma\'lumotlari to\'g\'ridan-to\'g\'ri Payme\'ga yuboriladi. Angren Taxi karta raqamini saqlamaydi.';

  @override
  String get addCardSuccess => 'Karta qo\'shildi';

  @override
  String get addCardTitle => 'Karta qo\'shish';

  @override
  String get appLanguage => 'Ilova tili';

  @override
  String get authWrongAppDriver =>
      'Bu raqam haydovchi sifatida ro\'yxatdan o\'tgan. Haydovchi ilovasidan foydalaning yoki yo\'lovchi sifatida boshqa raqam bilan kiring.';

  @override
  String get authWrongAppStaff =>
      'Bu raqam xodim hisobi — haydovchi ilovasida ishlamaydi. Boshqaruv panelidan yoki yo\'lovchi ilovasidan foydalaning.';

  @override
  String cardsActionFailed(String reason) {
    return 'Bajarib bo\'lmadi: $reason';
  }

  @override
  String get cardsAdd => 'Karta qo\'shish';

  @override
  String get cardsAutoChargeNote =>
      'Karta bilan safarlarda yo\'l haqi asosiy kartadan avtomatik yechiladi.';

  @override
  String get cardsCancel => 'Bekor qilish';

  @override
  String get cardsDefaultBadge => 'Asosiy';

  @override
  String get cardsEmptyMessage =>
      'Kartani bir marta bog\'lang — safar tugaganda yo\'l haqi o\'zi yechiladi.';

  @override
  String get cardsEmptyTitle => 'Hali karta yo\'q';

  @override
  String get cardsErrInvalid =>
      'Karta tasdiqlanmadi. Qaytadan urinib ko\'ring.';

  @override
  String cardsErrLimit(int max) {
    return 'Ko\'pi bilan $max ta karta bog\'lash mumkin.';
  }

  @override
  String get cardsErrUnavailable => 'Karta bog\'lash hozircha mavjud emas.';

  @override
  String get cardsLoadFailed => 'Kartalarni yuklab bo\'lmadi';

  @override
  String get cardsMakeDefault => 'Asosiy qilish';

  @override
  String get cardsRemove => 'O\'chirish';

  @override
  String cardsRemoveConfirmMessage(String card) {
    return '$card endi to\'lov uchun ishlatilmaydi.';
  }

  @override
  String get cardsRemoveConfirmTitle => 'Kartani o\'chirasizmi?';

  @override
  String get cardsRetry => 'Qayta urinish';

  @override
  String get cardsTitle => 'Mening kartalarim';

  @override
  String get commonCancel => 'Bekor qilish';

  @override
  String get commonDone => 'Tayyor';

  @override
  String get commonErrorTitle => 'Xatolik yuz berdi';

  @override
  String get commonRetry => 'Qayta urinish';

  @override
  String get commonSave => 'Saqlash';

  @override
  String get commonSend => 'Yuborish';

  @override
  String courierApplicationIntro(String phone) {
    return '$phone raqami bilan kuryer sifatida ariza bering. Admin tasdiqlagach buyurtmalar kela boshlaydi.';
  }

  @override
  String get courierApplicationTitle => 'Kuryer bo\'lish';

  @override
  String get courierBicycleDocsInfo =>
      'Guvohnoma kerak emas: pasport, selfi va velosipedning bitta rasmi yetarli.';

  @override
  String get courierBirthDate => 'Tug\'ilgan sana';

  @override
  String get courierBirthDateHint => 'Kuryer kamida 18 yoshda bo\'lishi kerak';

  @override
  String get courierBirthDatePick => 'Sanani tanlang';

  @override
  String get courierBirthDateRequired => 'Tug\'ilgan sanangizni tanlang';

  @override
  String get courierChooseTransport => 'Nimada yetkazasiz?';

  @override
  String get courierFootDocsInfo =>
      'Transport hujjati kerak emas: pasport va selfi yetarli.';

  @override
  String get courierMotoModel => 'Moped / mototsikl modeli';

  @override
  String get courierMotoModelHint => 'Masalan: Honda Dio';

  @override
  String get courierTooYoung =>
      'Kuryer bo\'lish uchun kamida 18 yoshda bo\'lishingiz kerak';

  @override
  String get courierTransportBicycle => 'Velosiped';

  @override
  String get courierTransportBicycleHint => 'Elektrovelosiped ham, ~5 km';

  @override
  String get courierTransportCar => 'Mashina';

  @override
  String get courierTransportCarHint => 'Masofa cheklovi yo\'q';

  @override
  String get courierTransportFoot => 'Piyoda';

  @override
  String get courierTransportFootHint => 'Yaqin manzillar, ~2 km';

  @override
  String get courierTransportMoto => 'Moped / moto';

  @override
  String get courierTransportMotoHint => '~12 km, guvohnoma kerak';

  @override
  String get drvAbout => 'Dastur haqida';

  @override
  String get drvAccept => 'Qabul qilish';

  @override
  String get drvAcceptFailed => 'Buyurtmani qabul qilib bo\'lmadi';

  @override
  String get drvAcceptedOrders => 'Qabul qilinadigan buyurtmalar';

  @override
  String get drvAmenitiesIntro =>
      'Mashinangizda bor narsalarni belgilang — yo\'lovchi shularni so\'rasa, buyurtma sizga keladi.';

  @override
  String get drvAmenitiesTitle => 'Qo\'shimcha imkoniyatlar';

  @override
  String get drvAmenitiesWarning =>
      'Mashinada yo\'q narsani belgilamang: yo\'lovchi bola o\'rindig\'i kutib chiqadi va safarni bekor qiladi.';

  @override
  String get drvAmount => 'Summa';

  @override
  String drvAmountExceedsWallet(String balance) {
    return 'Summa hamyondan oshib ketdi. Hamyon: $balance';
  }

  @override
  String get drvAmountHint => 'Masalan: 60000';

  @override
  String get drvAppName => 'Angren Taxi - Haydovchi';

  @override
  String drvApplicationIntro(String phone) {
    return '$phone raqami hali haydovchi sifatida ro\'yxatdan o\'tmagan. Mashina ma\'lumotlarini kiriting — admin tasdiqlagach onlayn bo\'la olasiz.';
  }

  @override
  String get drvApplicationPending => 'Ariza ko\'rib chiqilmoqda';

  @override
  String get drvApplicationPendingBody =>
      'Sizning haydovchilik arizangiz admin tomonidan tasdiqlanishini kutmoqda. Tasdiqlangach shu yerdan avtomatik davom etasiz.';

  @override
  String get drvApplicationRoleWarning =>
      'Diqqat: ariza yuborilgach bu raqam haydovchi hisobiga aylanadi va u bilan yo\'lovchi ilovasida taksi, ovqat yoki market buyurtma qila olmaysiz. Yo\'lovchi sifatida foydalanish uchun boshqa raqam kerak bo\'ladi.';

  @override
  String get drvApplicationTitle => 'Haydovchi bo\'lish uchun ariza';

  @override
  String get drvArrivedCargo => 'Yuk olish joyidasiz!';

  @override
  String get drvArrivedParcel => 'Posilka olish joyidasiz!';

  @override
  String get drvArrivedRestaurant => 'Restorandasiz!';

  @override
  String get drvArrivedShop => 'Do\'kondasiz!';

  @override
  String get drvArrivedTaxi => 'Olish joyida turibsiz!';

  @override
  String get drvArrivedTitle => 'Yetib keldim';

  @override
  String get drvBack => 'Orqaga';

  @override
  String drvBalanceNegative(String balance) {
    return 'Hisobingiz manfiy ($balance). Avval qarzni yoping.';
  }

  @override
  String get drvBankAndWithdraw => 'Bank hisobi va pul yechish';

  @override
  String drvBonusDone(String amount) {
    return 'Bajarildi — $amount';
  }

  @override
  String get drvBonusProgram => 'Bonus dasturi';

  @override
  String drvBonusRemaining(int count, String amount) {
    return 'Yana $count ta safar — $amount';
  }

  @override
  String drvBonusTrips(int current, int threshold) {
    return '$current/$threshold safar';
  }

  @override
  String get drvCall => 'Qo\'ng\'iroq';

  @override
  String get drvCallCustomer => 'Mijozga qo\'ng\'iroq';

  @override
  String get drvCallFailed => 'Qo\'ng\'iroq qilib bo\'lmadi';

  @override
  String get drvCallRecipient => 'Qabul qiluvchiga qo\'ng\'iroq';

  @override
  String get drvCallSeller => 'Sotuvchiga qo\'ng\'iroq';

  @override
  String get drvCamera => 'Kamera';

  @override
  String get drvCameraAhead => 'Kamera';

  @override
  String drvCameraLimit(int speed) {
    return 'Chegara $speed';
  }

  @override
  String drvCameraSem(String distance) {
    return 'Oldinda tezlik kamerasi, $distance';
  }

  @override
  String drvCameraSpeak(int speed) {
    return 'Oldinda kamera. Tezlik chegarasi $speed.';
  }

  @override
  String get drvCameraSpeakNoLimit => 'Oldinda kamera.';

  @override
  String get drvCancel => 'Bekor qilish';

  @override
  String get drvCancelFailed => 'Bekor qilib bo\'lmadi';

  @override
  String get drvCarColor => 'Rangi';

  @override
  String get drvCarDetails => 'Mashina ma\'lumotlari';

  @override
  String get drvCarModel => 'Rusumi';

  @override
  String get drvCarModelField => 'Mashina modeli';

  @override
  String get drvCarModelHint => 'Masalan: Chevrolet Cobalt';

  @override
  String get drvCarModelRequired => 'Mashina rusumini kiriting';

  @override
  String get drvCarYear => 'Ishlab chiqarilgan yili';

  @override
  String get drvCarYearField => 'Mashina ishlab chiqarilgan yili';

  @override
  String get drvCarYearHelper =>
      'Qaysi tarif darajasida ishlay olishingiz shu ma\'lumot asosida ko\'rib chiqiladi';

  @override
  String get drvCarYearHint => 'Masalan: 2019';

  @override
  String get drvCarYearOptional => 'Ishlab chiqarilgan yili (ixtiyoriy)';

  @override
  String drvCarYearRange(int max) {
    return '1990 dan $max gacha yil kiriting';
  }

  @override
  String get drvCardOrPhone => 'Karta yoki telefon raqami';

  @override
  String get drvCargo => 'Yuk';

  @override
  String get drvCargoDelivered => 'Yuk muvaffaqiyatli yetkazildi!';

  @override
  String get drvCargoInProgress => 'Yuk yetkazilmoqda';

  @override
  String get drvCargoNotGiven => 'Yuk berilmadi';

  @override
  String get drvCargoPickupPlace => 'Yukni olish joyi';

  @override
  String get drvChatCustomer => 'Mijoz bilan yozishish';

  @override
  String get drvChatPassenger => 'Yo\'lovchi bilan yozishish';

  @override
  String get drvCheckStatus => 'Holatni tekshirish';

  @override
  String get drvCollectCash => 'Mijozdan naqd oling';

  @override
  String get drvCompleteCargoConfirm =>
      'Yukni topshirganingizni tasdiqlaysizmi?';

  @override
  String get drvCompleteDelivery => 'Yetkazishni yakunlash';

  @override
  String get drvCompleteFailed => 'Yakunlab bo\'lmadi';

  @override
  String get drvCompleteOrderConfirm =>
      'Buyurtmani mijozga topshirganingizni tasdiqlaysizmi?';

  @override
  String get drvCompleteParcelConfirm =>
      'Qabul qiluvchidan 4 xonali PIN kodni so\'rang va kiriting.';

  @override
  String get drvCompleteTrip => 'Safarni yakunlash';

  @override
  String get drvCompleteTripConfirm => 'Safarni yakunlashni tasdiqlaysizmi?';

  @override
  String get drvCompletedTrips => 'Yakunlangan safarlar';

  @override
  String get drvContinue => 'Davom etish';

  @override
  String get drvCurrentCar => 'Hozirgi mashina';

  @override
  String get drvCustomer => 'Mijoz';

  @override
  String get drvDataNotLoaded => 'Ma\'lumot yuklanmadi';

  @override
  String get drvDeadlineApproaching => 'Muddat yaqinlashmoqda';

  @override
  String get drvDebt => 'Qarz';

  @override
  String drvDebtAmount(String amount) {
    return 'Qarz: $amount';
  }

  @override
  String get drvDebtConsequence =>
      'Naqd safarlar komissiyasi. Qarz yopilmaguncha onlayn chiqib bo\'lmaydi.';

  @override
  String get drvDecline => 'Rad etish';

  @override
  String get drvDeliveryAddress => 'Yetkazish manzili';

  @override
  String get drvDeliveryFailed => 'Yetkazib bo\'lmadi';

  @override
  String get drvDeliveryFailedHint =>
      'Tovar olingan joyga qaytariladi. Mijoz yetkazish va qaytarish haqini to\'laydi.';

  @override
  String get drvDeliveryFailedLocked => 'Bepul kutish tugagach ochiladi';

  @override
  String get drvDeliveryFailedTitle => 'Nima bo\'ldi?';

  @override
  String get drvDemandEvenMessage =>
      'Zonalar orasida farq yo‘q — istalgan joyda kutishingiz mumkin. Maʼlumot har daqiqada yangilanadi.';

  @override
  String get drvDemandEvenTitle => 'Hozir talab hamma joyda oddiy';

  @override
  String get drvDemandHigh => 'Talab yuqori';

  @override
  String get drvDemandLoadFailed => 'Talab maʼlumoti olinmadi';

  @override
  String get drvDemandMapLinkSem =>
      'Talab xaritasi, qayerda buyurtma ko\'pligini ko\'rish';

  @override
  String get drvDemandMapTitle => 'Talab xaritasi';

  @override
  String get drvDemandNormal => 'Talab oddiy';

  @override
  String get drvDemandPaintedMore => 'Bo‘yalgan joylarda buyurtma ko‘proq';

  @override
  String drvDemandRowSem(String title, String count) {
    return '$title, $count';
  }

  @override
  String drvDemandRowSemNearest(String title, String count, String distance) {
    return '$title, $count, eng yaqini $distance';
  }

  @override
  String get drvDemandStayNear =>
      'Shu zonalarga yaqin turing — buyurtma tezroq keladi.';

  @override
  String get drvDemandUnpaintedNormal =>
      'Bo‘yalmagan joylarda talab odatdagidek.';

  @override
  String get drvDemandVeryHigh => 'Talab juda yuqori';

  @override
  String get drvDemandZone => 'Talab zonasi';

  @override
  String get drvDestination => 'Manzil';

  @override
  String get drvDispatchersNotified => 'Dispetcherlarga xabar yuborildi';

  @override
  String get drvDistanceToCargo => 'Yukkacha';

  @override
  String get drvDistanceToParcel => 'Posilkagacha';

  @override
  String get drvDistanceToPassenger => 'Yo\'lovchigacha';

  @override
  String get drvDistanceToRestaurant => 'Restorangacha';

  @override
  String get drvDistanceToShop => 'Do\'kongacha';

  @override
  String get drvDocApproved => 'Tasdiqlangan';

  @override
  String get drvDocLicenseBack => 'Haydovchilik guvohnomasi (orqa tomoni)';

  @override
  String get drvDocLicenseFront => 'Haydovchilik guvohnomasi (old tomoni)';

  @override
  String get drvDocPassport => 'Pasport';

  @override
  String get drvDocRejectedReupload => 'Rad etilgan — qayta yuklang';

  @override
  String get drvDocUnderReview => 'Tekshirilmoqda';

  @override
  String get drvDocVehicleRegistration => 'Texnik pasport';

  @override
  String get drvDocsExpiringSoon =>
      'Ba\'zi hujjatlarning muddati tugayapti. Ishingiz to\'xtab qolmasligi uchun oldindan yangilang.';

  @override
  String get drvDocsExpiringSoonShort =>
      'Ba\'zi hujjatlarning muddati tugayapti. Oldindan yangilab qo\'ying.';

  @override
  String get drvDriver => 'Haydovchi';

  @override
  String get drvDropoffArrived => 'Manzilga yetib keldim';

  @override
  String drvDropoffWaitCashNote(String amount) {
    return 'Kutish haqi naqd summaga qo\'shiladi — mijozdan jami $amount oling';
  }

  @override
  String drvDropoffWaitFree(String time) {
    return 'Bepul kutish: $time';
  }

  @override
  String drvDropoffWaitPaid(int minutes, String amount) {
    return 'Pullik kutish: $minutes daq · $amount';
  }

  @override
  String get drvEarnings => 'Daromad';

  @override
  String get drvEditProfile => 'Ma\'lumotlarni tahrirlash';

  @override
  String get drvEmergencyCall => 'Favqulodda chaqiruv (102/103)';

  @override
  String get drvEmergencyHelp => 'Favqulodda yordam';

  @override
  String get drvEmergencySos => 'Favqulodda yordam (SOS)';

  @override
  String get drvEnable => 'Yoqish';

  @override
  String get drvEnterCardOrPhone => 'Karta yoki telefon raqamini kiriting';

  @override
  String get drvEnterValidAmount => 'To\'g\'ri summa kiriting';

  @override
  String get drvErrorOccurred => 'Xatolik yuz berdi';

  @override
  String get drvEstimatedEarnings => 'Taxminiy daromad';

  @override
  String get drvEstimatedPrice => 'Taxminiy narx:';

  @override
  String get drvFindMyLocation => 'Joylashuvimni topish';

  @override
  String get drvFitZones => 'Zonalarni ekranga sig\'dirish';

  @override
  String get drvForegroundChannel => 'Onlayn holat';

  @override
  String get drvForegroundText =>
      'Buyurtma va safar uchun joylashuvingiz yuborilmoqda';

  @override
  String get drvForegroundTitle => 'Angren Taxi — siz onlaynsiz';

  @override
  String get drvFreeWait => 'Bepul kutish';

  @override
  String get drvGallery => 'Galereya';

  @override
  String get drvGoOffline => 'Oflayn bo\'lish';

  @override
  String get drvGoOnline => 'Onlayn bo\'lish';

  @override
  String get drvGoOnlineBlocked => 'Onlayn bo\'lish yopiq';

  @override
  String get drvGoToNearestZone => 'Eng yaqin zonaga yo‘l olish';

  @override
  String drvGoToNearestZoneSem(String level, String distance) {
    return 'Eng yaqin talab zonasiga navigatsiyani ochish, $level, $distance';
  }

  @override
  String get drvGpsDisabled =>
      'Telefoningizda joylashuv (GPS) o\'chirilgan — xarita to\'g\'ri ishlashi uchun uni yoqing.';

  @override
  String get drvHandoverCodeHint =>
      '4 xonali kod mijozning ilovasida ko\'rinadi.';

  @override
  String get drvHandoverCodeTitle => 'Mijozdan topshirish kodini so\'rang';

  @override
  String get drvHelp => 'Yordam';

  @override
  String drvHeroSemBonus(String name, int threshold, int count) {
    return '$name: $threshold tadan $count ta bajarildi';
  }

  @override
  String drvHeroSemEarnings(String amount) {
    return 'Bugungi daromad $amount';
  }

  @override
  String get drvHeroSemOpenHistory => 'Daromad tarixini ochish';

  @override
  String get drvInterruptAccident => 'Avariya';

  @override
  String get drvInterruptAction => 'Safar uzildi (avariya, buzilish)';

  @override
  String get drvInterruptBody =>
      'Safar shu nuqtagacha bo\'lgan narx bilan yakunlanadi, yo\'lovchiga shu joydan yangi taksi taklif qilinadi.';

  @override
  String get drvInterruptBreakdown => 'Mashina buzildi';

  @override
  String get drvInterruptConfirm => 'Safarni yakunlash';

  @override
  String drvInterruptDone(String price) {
    return 'Safar uzildi. Undirildi: $price';
  }

  @override
  String get drvInterruptFailed =>
      'Safarni yakunlab bo\'lmadi. Dispetcherga qo\'ng\'iroq qiling.';

  @override
  String get drvInterruptNoteHint => 'Izoh (ixtiyoriy)';

  @override
  String get drvInterruptOther => 'Boshqa sabab';

  @override
  String get drvInterruptTitle => 'Safar uzildi';

  @override
  String drvItemsCount(int count) {
    return '$count ta mahsulot';
  }

  @override
  String get drvLast30Days => 'So\'nggi 30 kun';

  @override
  String get drvLast7Days => 'So\'nggi 7 kun';

  @override
  String get drvLoading => 'Yuklanmoqda';

  @override
  String get drvLocationDenied =>
      'Ilova joylashuvga ruxsat olmadi — xaritada aniq joyingizni ko\'rish uchun ruxsat bering.';

  @override
  String get drvLocationFailed =>
      'Joylashuvni aniqlab bo\'lmadi. Ochiq joyga o\'ting yoki qayta urinib ko\'ring.';

  @override
  String get drvLocationUnavailable =>
      'Joylashuvingiz aniqlanmadi. GPS yoqilganini va ilovaga ruxsat berilganini tekshiring.';

  @override
  String get drvLogout => 'Chiqish';

  @override
  String get drvLogoutConfirmBody => 'Hisobdan chiqmoqchimisiz?';

  @override
  String get drvLogoutConfirmTitle => 'Chiqishni tasdiqlang';

  @override
  String get drvLostItems => 'Yo\'qolgan buyumlar';

  @override
  String get drvMenu => 'Menyu';

  @override
  String get drvMessage => 'Xabar';

  @override
  String get drvMoreActions => 'Qo\'shimcha amallar';

  @override
  String get drvNavAppNotFound => 'Navigatsiya ilovasi topilmadi';

  @override
  String drvNeedsAttention(int count) {
    return '$count ta e\'tibor talab qiladi';
  }

  @override
  String drvNetEarnings(String period) {
    return 'Sof daromad · $period';
  }

  @override
  String get drvNewCar => 'Yangi mashina';

  @override
  String get drvNewOrder => 'Yangi buyurtma!';

  @override
  String get drvNoFundsToWithdraw => 'Yechish uchun mablag\' yo\'q';

  @override
  String get drvNoKeepWaiting => 'Yo\'q, kutaman';

  @override
  String get drvNoOrderHistory => 'Buyurtmalar tarixi yo\'q';

  @override
  String get drvNoRequestsYet => 'Hozircha so\'rovlar yo\'q';

  @override
  String get drvNoShowConfirm => 'Buyurtmani bekor qilmoqchimisiz?';

  @override
  String drvNoShowConfirmWaited(String elapsed) {
    return '$elapsed kutdingiz. Buyurtmani bekor qilmoqchimisiz?';
  }

  @override
  String drvNoShowConfirmWaitedFee(String elapsed, String fare) {
    return '$elapsed kutdingiz, $fare kutish haqi yig\'ildi. Buyurtmani bekor qilmoqchimisiz?';
  }

  @override
  String get drvNoShowFeeNote =>
      'Yo\'lovchidan jarima olinadi va to\'liq sizga o\'tkaziladi. Kutish vaqtini server tekshiradi.';

  @override
  String drvNotUpdated(String message) {
    return 'Yangilanmadi: $message';
  }

  @override
  String get drvNotUploaded => 'Yuklanmagan';

  @override
  String get drvNotifications => 'Bildirishnomalar';

  @override
  String get drvNotifyDispatchers => 'Dispetcherlarga xabar berish';

  @override
  String get drvOfferNotificationChannel => 'Yangi buyurtmalar';

  @override
  String get drvOfferNotificationTitle => 'Yangi buyurtma';

  @override
  String get drvOffline => 'Oflayn';

  @override
  String get drvOfflineLower => 'offline';

  @override
  String get drvOnline => 'Onlayn';

  @override
  String get drvOnlineLower => 'online';

  @override
  String get drvOpenNavigation => 'Navigatsiyani ochish';

  @override
  String get drvOpenOrder => 'Buyurtmani ochish';

  @override
  String drvOpenOrderSem(String type) {
    return '$type buyurtmasini ochish';
  }

  @override
  String get drvOpenVerification => 'Tekshiruvni ochish';

  @override
  String get drvOptional => 'Majburiy emas';

  @override
  String get drvOrderDelivered => 'Buyurtma muvaffaqiyatli yetkazildi!';

  @override
  String get drvOrderDetails => 'Buyurtma ma\'lumotlari';

  @override
  String get drvOrderHistory => 'Buyurtmalar tarixi';

  @override
  String get drvOrderInProgress => 'Buyurtma yetkazilmoqda';

  @override
  String get drvOrderNotGiven => 'Buyurtma berilmadi';

  @override
  String get drvPaidOnline => 'Onlayn to\'langan — pul olmaysiz';

  @override
  String get drvParcel => 'Posilka';

  @override
  String get drvParcelDelivered => 'Posilka topshirildi!';

  @override
  String get drvParcelInProgress => 'Posilka yetkazilmoqda';

  @override
  String get drvParcelNotGiven => 'Posilka berilmadi';

  @override
  String get drvParcelPickupPlace => 'Posilkani olish joyi';

  @override
  String get drvParcelPinHint =>
      '4 xonali kod — yuboruvchi uni qabul qiluvchiga aytgan.';

  @override
  String get drvParcelPinSubmit => 'Topshirish';

  @override
  String get drvParcelPinTitle => 'Qabul qiluvchidan PIN kodni so\'rang';

  @override
  String get drvParcelRecipient => 'Qabul qiluvchi';

  @override
  String get drvParcelSizeLarge => 'Katta';

  @override
  String get drvParcelSizeMedium => 'O\'rta';

  @override
  String get drvParcelSizeSmall => 'Kichik';

  @override
  String get drvPassenger => 'Yo\'lovchi';

  @override
  String get drvPassengerNoShow => 'Yo\'lovchi kelmadi';

  @override
  String drvPassengerRequested(String options) {
    return 'Yo\'lovchi so\'ragan: $options';
  }

  @override
  String get drvPayVendor => 'Do\'konga o\'zingiz to\'laysiz';

  @override
  String get drvPayVendorHint =>
      'Tovarni olayotganda to\'lang — mijozdan yetkazish haqi bilan birga qaytarib olasiz.';

  @override
  String get drvPayment => 'To\'lov';

  @override
  String drvPeriodEarningsSem(String period) {
    return '$period daromadi';
  }

  @override
  String get drvPeriodMonth => 'Oy';

  @override
  String get drvPeriodWeek => 'Hafta';

  @override
  String get drvPickupCargo => 'Yukni oling';

  @override
  String get drvPickupOrder => 'Buyurtmani oling';

  @override
  String get drvPickupParcel => 'Posilkani oling';

  @override
  String get drvPickupPassenger => 'Yo\'lovchini oling';

  @override
  String get drvPickupPlace => 'Olish joyi';

  @override
  String get drvPlateHint => 'Masalan: 01 A 123 BC';

  @override
  String get drvPlateNumber => 'Davlat raqami';

  @override
  String get drvPlateRequired => 'Davlat raqamini kiriting';

  @override
  String get drvPlatformCommission => 'Platforma komissiyasi';

  @override
  String get drvPleaseRate => 'Iltimos, baho bering';

  @override
  String get drvProfileTitle => 'Profil';

  @override
  String drvRateCommentHint(String client) {
    return '$client haqida izoh...';
  }

  @override
  String drvRateHowWas(String client) {
    return '$client qanday edi?';
  }

  @override
  String drvRateStars(int count) {
    return '$count yulduz';
  }

  @override
  String get drvRating1 => 'Juda yomon';

  @override
  String get drvRating2 => 'Yomon';

  @override
  String get drvRating3 => 'Oddiy';

  @override
  String get drvRating4 => 'Yaxshi';

  @override
  String get drvRating5 => 'Ajoyib!';

  @override
  String get drvRatingPick => 'Yulduz tanlang';

  @override
  String drvRatingStarsSem(String rating) {
    return '$rating yulduz reyting';
  }

  @override
  String drvRatingValue(String rating) {
    return '$rating reyting';
  }

  @override
  String drvRatingsCount(int count) {
    return '$count ta baholash';
  }

  @override
  String get drvReadyAutostart => 'Avtozapusk';

  @override
  String get drvReadyAutostartUnverifiable =>
      'Telefon bu sozlamani tekshirishga ruxsat bermaydi — ochilgan sahifada Angren Taxi Driver yoqilganiga ishonch hosil qiling.';

  @override
  String get drvReadyAutostartWhy =>
      'Bu telefon yopilgan ilovani uyg\'otmaydi — ilova yopiq bo\'lsa zakaz kelmaydi. Sozlamalarda Angren Taxi Driver uchun avtozapuskni yoqing.';

  @override
  String get drvReadyBattery => 'Batareya cheklovisiz';

  @override
  String get drvReadyBatteryWhy =>
      'Telefon ilovani fonda o\'chirib qo\'ymasligi uchun. Sozlamalarda: Batareya → Cheklovsiz.';

  @override
  String get drvReadyDone => 'Bajarildi';

  @override
  String get drvReadyEnable => 'Yoqish';

  @override
  String get drvReadyFullScreen => 'Qulflangan ekranda ochilish';

  @override
  String get drvReadyFullScreenWhy =>
      'Telefon qulflangan bo\'lsa zakaz qo\'ng\'iroq kabi ekranni yoqib ochiladi. Sozlamalarda «To\'liq ekranli bildirishnomalar» ni yoqing.';

  @override
  String get drvReadyGoOnline => 'Onlayn bo\'lish';

  @override
  String get drvReadyGps => 'GPS yoqilgan';

  @override
  String get drvReadyGpsWhy => 'Telefon joylashuvingizni aniqlay olishi uchun.';

  @override
  String get drvReadyGrant => 'Ruxsat berish';

  @override
  String get drvReadyLocation => 'Joylashuv ruxsati';

  @override
  String get drvReadyLocationWhy =>
      'Yaqin buyurtmalarni olish va yo\'lovchiga qayerdaligingizni ko\'rsatish uchun.';

  @override
  String get drvReadyMissing => 'Bajarilmagan';

  @override
  String get drvReadyNotifications => 'Bildirishnomalar';

  @override
  String get drvReadyNotificationsWhy =>
      'Ilova fonda ishlayotganini ko\'rsatish va yangi buyurtma haqida xabar berish uchun.';

  @override
  String get drvReadyOfferAlerts => 'Buyurtma ovozi';

  @override
  String get drvReadyOfferAlertsWhy =>
      '«Yangi buyurtmalar» bildirishnomasi jim qilingan — ilova fonda bo\'lsa zakazni eshitmaysiz. Sozlamalarda ovoz va qalqib chiqishni yoqing.';

  @override
  String get drvReadyOpenSettings => 'Sozlamalar';

  @override
  String get drvReadyOverlay => 'Boshqa ilovalar ustida ko\'rsatish';

  @override
  String get drvReadyOverlayWhy =>
      'Ilovadan chiqib ketganingizda zakaz kelsa, ilova o\'zi ochiladi. Ekran chetida kichik tugma turadi — bosib qaytasiz.';

  @override
  String get drvReadyOverlayXiaomi =>
      'Xiaomi/Redmi: Sozlamalar → Ilovalar → Angren Taxi Driver → Boshqa ruxsatlar → «Fonda ishlayotganda qalqib chiquvchi oynalarni ko\'rsatish» ni ham yoqing.';

  @override
  String get drvReadyPrecise => 'Aniq joylashuv';

  @override
  String get drvReadyPreciseWhy =>
      'Taksometr va «yetib keldim» tekshiruvi uchun. «Taxminiy» joylashuv taxminan 1 km xato beradi.';

  @override
  String get drvReadyRecommended => 'Tavsiya';

  @override
  String get drvReadySubtitle =>
      'Buyurtma olish uchun quyidagilar kerak. Belgilanganlarsiz onlayn bo\'lib bo\'lmaydi.';

  @override
  String get drvReadyTitle => 'Ishga tayyorlik';

  @override
  String drvReason(String reason) {
    return 'Sabab: $reason';
  }

  @override
  String get drvRefreshDemand => 'Talab maʼlumotini yangilash';

  @override
  String get drvRefreshing => 'Yangilanmoqda…';

  @override
  String get drvRequestApproved => 'Tasdiqlandi — profil yangilandi';

  @override
  String get drvRequestPending => 'So\'rov ko\'rib chiqilmoqda';

  @override
  String get drvRequestRejected => 'Rad etildi';

  @override
  String drvRequirementsNeeded(String items) {
    return 'Kerak: $items';
  }

  @override
  String get drvRestaurant => 'Restoran';

  @override
  String get drvRetry => 'Qayta urinish';

  @override
  String get drvReturnBannerHint =>
      'Tovarni olingan joyga olib boring. Qaytarishni sotuvchi (posilkada — yuboruvchi) tasdiqlaydi, shundan keyin safar yopiladi va to\'lov hisoblanadi.';

  @override
  String get drvReturnBannerTitle => 'Tovarni qaytaring';

  @override
  String get drvReturnDestination => 'Qaytarish manzili';

  @override
  String get drvReturnedSuccess => 'Qaytarish tasdiqlandi!';

  @override
  String get drvReupload => 'Qayta yuklash';

  @override
  String get drvRoleCourier => 'Kuryer';

  @override
  String get drvRoleCourierHint => 'Ovqat, market va posilka yetkazish';

  @override
  String get drvRoleTaxi => 'Taksi haydovchi';

  @override
  String get drvRoleTaxiHint => 'Yo\'lovchi tashish, mashina kerak';

  @override
  String get drvRouteToCargo => 'Yukka yo\'l';

  @override
  String get drvRouteToParcel => 'Posilkaga yo\'l';

  @override
  String get drvRouteToPassenger => 'Yo\'lovchiga yo\'l';

  @override
  String get drvRouteToRestaurant => 'Restoranga yo\'l';

  @override
  String get drvRouteToShop => 'Do\'konga yo\'l';

  @override
  String get drvSafetyNote =>
      'Xavfsizligingiz biz uchun muhim. Kerak bo\'lsa, quyidagi tugmalardan birini bosing.';

  @override
  String get drvSave => 'Saqlash';

  @override
  String get drvSaved => 'Saqlandi';

  @override
  String drvSecondsToAccept(int seconds) {
    return 'Qabul qilish uchun $seconds soniya qoldi';
  }

  @override
  String get drvSeller => 'Sotuvchi';

  @override
  String get drvSend => 'Yuborish';

  @override
  String get drvSendRequest => 'So\'rov yuborish';

  @override
  String get drvServiceBlockedDefault =>
      'Bu turni yoqish uchun tekshiruv talablari bajarilishi kerak.';

  @override
  String drvServiceChipOff(String label) {
    return '$label, o\'chirilgan. Xizmat turlarini ochish';
  }

  @override
  String drvServiceChipOn(String label) {
    return '$label, yoqilgan. Xizmat turlarini ochish';
  }

  @override
  String drvServiceChipUnavailable(String label) {
    return '$label, mavjud emas. Xizmat turlarini ochish';
  }

  @override
  String drvServiceChipUnavailableReason(String label, String reason) {
    return '$label, mavjud emas: $reason. Xizmat turlarini ochish';
  }

  @override
  String get drvServicesEmptyMessage =>
      'Hozircha sizga hech qanday xizmat turi taklif qilinmayapti. Yangisi paydo bo\'lsa shu yerda ko\'rinadi.';

  @override
  String get drvServicesEmptySelection =>
      'Kamida bitta xizmat turi yoqilgan bo\'lishi kerak — aks holda sizga buyurtma kelmaydi.';

  @override
  String get drvServicesEmptyTitle => 'Xizmat turi yo\'q';

  @override
  String get drvServicesHeading => 'Qaysi buyurtmalarni olasiz';

  @override
  String get drvServicesSaved => 'Xizmat turlari saqlandi';

  @override
  String get drvServicesSubtitle =>
      'Faqat yoqilgan turlar bo\'yicha buyurtma keladi. Talablari bajarilmagan turni yoqib bo\'lmaydi.';

  @override
  String get drvServicesTitle => 'Xizmat turlari';

  @override
  String get drvSettings => 'Sozlamalar';

  @override
  String get drvShop => 'Do\'kon';

  @override
  String get drvSkip => 'O\'tkazib yuborish';

  @override
  String get drvSom => 'so\'m';

  @override
  String get drvSosSem => 'SOS — favqulodda yordam';

  @override
  String get drvStartDelivery => 'Yetkazishni boshlash';

  @override
  String get drvStartTrip => 'Safarni boshlash';

  @override
  String get drvSubmitApplication => 'Arizani yuborish';

  @override
  String get drvToday => 'Bugun';

  @override
  String get drvTodayEarnings => 'Bugungi daromad';

  @override
  String get drvTotalTrips => 'Jami safarlar';

  @override
  String get drvTripCompleted => 'Safar muvaffaqiyatli yakunlandi!';

  @override
  String get drvTripInProgress => 'Safar davom etmoqda';

  @override
  String get drvTripLength => 'Safar';

  @override
  String drvTripsCount(int count) {
    return '$count ta safar';
  }

  @override
  String get drvTripsGross => 'Safarlardan jami';

  @override
  String get drvTypeCargo => 'Yuk tashish';

  @override
  String get drvTypeFood => 'Ovqat yetkazish';

  @override
  String get drvTypeMarket => 'Market yetkazish';

  @override
  String get drvTypeParcel => 'Posilka';

  @override
  String get drvTypeTaxi => 'Taksi';

  @override
  String drvUpdatedAt(String time) {
    return 'Yangilandi: $time';
  }

  @override
  String get drvUpload => 'Yuklash';

  @override
  String get drvUploadDocuments => 'Hujjatlarni yuklang';

  @override
  String get drvUploadDocumentsHint =>
      'Tasdiqlash tezroq bo\'lishi uchun quyidagi hujjatlarning aniq suratlarini yuklang.';

  @override
  String get drvUploadError => 'Yuklashda xatolik';

  @override
  String get drvUploadNew => 'Yangisini yuklash';

  @override
  String drvUploadingPercent(String percent) {
    return 'Yuklanmoqda... $percent%';
  }

  @override
  String drvUploadingPercentSem(String percent) {
    return 'Yuklanmoqda, $percent foiz';
  }

  @override
  String get drvVehicleChangeNote =>
      'Menejer tasdiqlaguncha profilingizda hozirgi mashina qoladi. Yangi mashina fotolarini tekshiruv bo\'limidan so\'rashlari mumkin.';

  @override
  String get drvVehicleChangeTitle => 'Mashinani almashtirish';

  @override
  String get drvVehicleRequestSent => 'So\'rov yuborildi — menejer tekshiradi';

  @override
  String drvVendorPaidAction(String amount) {
    return 'Do\'konga $amount to\'ladim';
  }

  @override
  String get drvVendorPaidDone => 'Do\'konga to\'landi';

  @override
  String get drvVendorPayFirst => 'Avval do\'konga to\'lang va tasdiqlang';

  @override
  String get drvVerificationEmptyMessage =>
      'Hozircha sizdan hech qanday hujjat yoki surat talab qilinmayapti. Yangi talab paydo bo\'lsa shu yerda ko\'rinadi.';

  @override
  String get drvVerificationEmptyTitle => 'Talab yo\'q';

  @override
  String get drvVerificationIncomplete =>
      'Tekshiruv to\'liq emas — quyidagi talablarni bajaring.';

  @override
  String get drvVerificationIncompleteShort =>
      'Tekshiruv to\'liq emas — talablarni bajaring.';

  @override
  String get drvVerificationTitle => 'Tekshiruv';

  @override
  String get drvView => 'Ko\'rish';

  @override
  String drvWaitBillingCaption(String elapsed, String perMinute) {
    return 'Jami $elapsed · $perMinute/daqiqa';
  }

  @override
  String drvWaitBillingSem(String fare, String elapsed) {
    return 'Kutish haqi $fare, jami $elapsed kutildi';
  }

  @override
  String get drvWaitFee => 'Kutish haqi';

  @override
  String drvWaitFreeCaption(String perMinute) {
    return 'Keyin $perMinute/daqiqa';
  }

  @override
  String drvWaitFreeSem(String remaining, String perMinute) {
    return 'Bepul kutish tugashiga $remaining qoldi, keyin $perMinute har daqiqa uchun';
  }

  @override
  String get drvWallet => 'Hamyon';

  @override
  String drvWalletAmount(String amount) {
    return 'Hamyon: $amount';
  }

  @override
  String drvWeekAmount(String amount) {
    return 'Hafta: $amount';
  }

  @override
  String get drvWhereMoreOrders => 'Qayerda buyurtma ko\'p';

  @override
  String get drvWithdraw => 'Pul yechish';

  @override
  String get drvWithdrawApproved => 'Tasdiqlandi';

  @override
  String get drvWithdrawPaid => 'To\'landi';

  @override
  String get drvWithdrawPending => 'Kutilmoqda';

  @override
  String get drvWithdrawRequests => 'Pul yechish so\'rovlari';

  @override
  String get drvYesCancel => 'Ha, bekor qilaman';

  @override
  String get drvYouKeep => 'Qo\'lingizga qoladi';

  @override
  String drvZonesCount(int count) {
    return '$count zona';
  }

  @override
  String get ernNetFromFares => 'Yo\'l haqidan sof';

  @override
  String get ernNetWithTips => 'Jami sof tushum';

  @override
  String get ernShiftPass => 'Smena';

  @override
  String get ernTaxWithheld => 'Soliq (1%)';

  @override
  String get ernTips => 'Chaqim (komissiyasiz)';

  @override
  String errBalanceIs(String balance) {
    return 'Balans: $balance';
  }

  @override
  String errNeedVsBalance(String required, String balance) {
    return 'Kerak: $required, balans: $balance';
  }

  @override
  String errPriceVsBalance(String price, String balance) {
    return 'Narxi: $price, balans: $balance';
  }

  @override
  String fmtCurrencySom(String amount) {
    return '$amount so\'m';
  }

  @override
  String fmtDaysAgo(int days) {
    return '$days kun oldin';
  }

  @override
  String fmtHours(int hours) {
    return '$hours soat';
  }

  @override
  String fmtHoursAgo(int hours) {
    return '$hours soat oldin';
  }

  @override
  String fmtHoursMinutes(int hours, int minutes) {
    return '$hours soat $minutes daqiqa';
  }

  @override
  String get fmtJustNow => 'Hozirgina';

  @override
  String fmtMillionUzs(String value) {
    return '$value mln so\'m';
  }

  @override
  String fmtMinutes(int minutes) {
    return '$minutes daqiqa';
  }

  @override
  String fmtMinutesAgo(int minutes) {
    return '$minutes daqiqa oldin';
  }

  @override
  String get fmtMonthsShort =>
      'yan,fev,mar,apr,may,iyn,iyl,avg,sen,okt,noy,dek';

  @override
  String fmtThousandUzs(String value) {
    return '$value ming so\'m';
  }

  @override
  String get fmtToday => 'Bugun';

  @override
  String fmtTodayAt(String time) {
    return 'Bugun, $time';
  }

  @override
  String get fmtTomorrow => 'Ertaga';

  @override
  String fmtYesterdayAt(String time) {
    return 'Kecha, $time';
  }

  @override
  String get icAddressFilterClear => 'Manzilni tozalash';

  @override
  String get icAddressFilterDropoff => 'Tushish manzilim (ixtiyoriy)';

  @override
  String get icAddressFilterHint =>
      'Manzilni tanlasangiz, sizning tomonga boradigan qatnovlar belgilanadi';

  @override
  String get icAddressFilterPickup => 'Olinish manzilim (ixtiyoriy)';

  @override
  String get icAllDistricts => 'Hamma tumanlar';

  @override
  String get icBasePrice => 'Qatnov narxi';

  @override
  String get icBookTitle => 'Joy band qilish';

  @override
  String get icBooked => 'Joy band qilindi';

  @override
  String get icBookingRestricted =>
      'Ko\'p marta kech bekor qilgansiz yoki kelmagansiz — band vaqtincha yopiq. Qo\'llab-quvvatlash xizmatiga yozing';

  @override
  String get icCallDriver => 'Haydovchiga qo\'ng\'iroq';

  @override
  String get icCancelBooking => 'Bandni bekor qilish';

  @override
  String get icCancelConfirmNo => 'Yo\'q';

  @override
  String get icCancelConfirmTitle => 'Bandni bekor qilasizmi?';

  @override
  String get icCancelConfirmYes => 'Ha, bekor qilish';

  @override
  String get icCancelled => 'Band bekor qilindi';

  @override
  String get icChooseOnMap => 'Xaritadan tanlang';

  @override
  String get icClassComfort => 'Comfort';

  @override
  String get icClassStart => 'Start';

  @override
  String get icConfirm => 'Band qilish';

  @override
  String icDepartsIn(String time) {
    return 'Jo\'nashga $time qoldi';
  }

  @override
  String get icDeparture => 'Jo\'nash';

  @override
  String get icDriverPhoneHidden =>
      'Haydovchi raqami jo\'nashdan 1 soat oldin ochiladi';

  @override
  String get icDriverUnknown => 'Haydovchi';

  @override
  String get icDropoff => 'Tushish joyi';

  @override
  String icDropoffFixed(String place) {
    return '$place — qat\'iy to\'xtash joyi. Shahar ichiga kirish alohida hisoblanadi.';
  }

  @override
  String get icDrvCancelReasonHint => 'Sabab (masalan: mashina buzildi)';

  @override
  String get icDrvCancelReasonRequired => 'Sababni yozing';

  @override
  String get icDrvCancelTrip => 'Qatnovni bekor qilish';

  @override
  String get icDrvCancelTripBody =>
      'Barcha yo\'lovchilar bandi bekor qilinadi va ularga xabar boradi. Tez-tez bekor qilish reytingga ta\'sir qiladi.';

  @override
  String get icDrvClass => 'Klass';

  @override
  String get icDrvComfortUnavailable => 'Bu yo\'nalishda Comfort narxi yo\'q';

  @override
  String get icDrvDeparture => 'Jo\'nash vaqti';

  @override
  String get icDrvEntrySubtitle =>
      'Qatnov e\'lon qiling — yo\'lovchilar o\'zi yoziladi';

  @override
  String get icDrvEntryTitle => 'Shaharlararo qatnovlarim';

  @override
  String get icDrvInFlight => 'Qatnovingizda yo\'lovchilar kutmoqda';

  @override
  String get icDrvMyTripsTitle => 'Qatnovlarim';

  @override
  String get icDrvNewTrip => 'Yangi qatnov';

  @override
  String get icDrvNextTrip => 'Keyingi qatnov';

  @override
  String get icDrvNoTrips => 'Hali qatnov yo\'q';

  @override
  String get icDrvNoTripsHint => 'Birinchi qatnovingizni e\'lon qiling';

  @override
  String get icDrvPast => 'O\'tgan';

  @override
  String get icDrvPickDeparture => 'Sana va vaqtni tanlang';

  @override
  String get icDrvPrice => 'Narx (yo\'lovchi to\'laydi)';

  @override
  String get icDrvPublish => 'E\'lon qilish';

  @override
  String get icDrvPublishTitle => 'Qatnov e\'lon qilish';

  @override
  String get icDrvPublished => 'Qatnov e\'lon qilindi';

  @override
  String get icDrvRoute => 'Yo\'nalish';

  @override
  String get icDrvSeats => 'Joylar soni';

  @override
  String icDrvSeatsTaken(int taken, int total) {
    return '$taken/$total joy band';
  }

  @override
  String icDrvTooFar(int days) {
    return 'Qatnov ko\'pi bilan $days kun oldin e\'lon qilinadi';
  }

  @override
  String icDrvTooSoon(int minutes) {
    return 'Jo\'nash kamida $minutes daqiqadan keyin bo\'lishi kerak';
  }

  @override
  String get icDrvTripCancelled => 'Qatnov bekor qilindi';

  @override
  String get icDrvUpcoming => 'Kelgusi';

  @override
  String get icDrvWholeCarBooked => 'Butun mashina band';

  @override
  String icDurationHm(int hours, int minutes) {
    return '$hours soat $minutes daq';
  }

  @override
  String icDurationM(int minutes) {
    return '$minutes daq';
  }

  @override
  String get icErrAlreadyBooked =>
      'Siz bu qatnovda allaqachon joy band qilgansiz';

  @override
  String icErrDetourTooLong(int minutes) {
    return 'Bu qatnov sizning manzilingizga katta aylanma qiladi (+$minutes daq). Boshqa qatnovni tanlang.';
  }

  @override
  String get icErrDisabled => 'Shaharlararo xizmati hozircha o\'chirilgan';

  @override
  String get icErrDriverBusy => 'Avval faol shahar safarini yakunlang';

  @override
  String get icErrGeneric => 'Amalni bajarib bo\'lmadi. Qayta urinib ko\'ring';

  @override
  String get icErrNotCancellable => 'Bu bandni endi bekor qilib bo\'lmaydi';

  @override
  String icErrOutOfZone(String zones) {
    return 'Bu qatnov sizning tumaningizga bormaydi ($zones). Boshqa qatnovni tanlang.';
  }

  @override
  String get icErrRequestAlreadyOpen =>
      'Sizda allaqachon ochiq so\'rov bor — avval uni bekor qiling yoki narxini oshiring';

  @override
  String get icErrRequestClosed =>
      'So\'rov endi ochiq emas: uni boshqa haydovchi oldi yoki muddati tugadi';

  @override
  String get icErrRequestNotFound => 'So\'rov topilmadi';

  @override
  String get icErrSeatsUnavailable =>
      'Afsus, bu joylar band bo\'lib qoldi. Ma\'lumot yangilandi.';

  @override
  String get icErrServiceNotEnabled =>
      'Avval \"Xizmat turlari\" bo\'limida Shaharlararo xizmatini yoqing';

  @override
  String get icErrTripActionNotAllowed =>
      'Bu amal qatnovning hozirgi holatida mumkin emas';

  @override
  String get icErrTripNotCancellable =>
      'Yo\'lga chiqqan qatnovni bekor qilib bo\'lmaydi';

  @override
  String get icErrTripOverlap =>
      'Bu vaqtga yaqin (±3 soat) sizda boshqa qatnov bor';

  @override
  String icExtensionDropoffLine(String place, String km, String price) {
    return '$place → manzil: $km km × $price';
  }

  @override
  String get icExtensionEstimated => 'taxminiy masofa';

  @override
  String icExtensionHint(String place, String maxKm, String price) {
    return '${place}dan $maxKm km gacha · $price/km qo\'shiladi';
  }

  @override
  String icExtensionPickupLine(String place, String km, String price) {
    return 'Manzil → $place: $km km × $price';
  }

  @override
  String icFitDetour(int minutes) {
    return '+$minutes daq aylanma';
  }

  @override
  String get icFitOtherDistrict => 'Boshqa tumanga';

  @override
  String get icFitYourWay => 'Sizning tomonga';

  @override
  String icFreeCancelUntil(String time) {
    return '$time gacha bepul bekor qilish mumkin';
  }

  @override
  String get icFrom => 'Qayerdan';

  @override
  String get icFrontSurchargeLine => 'Old o\'rindiq ustamasi';

  @override
  String icInsideArea(String place) {
    return '$place ichida';
  }

  @override
  String get icKindSeat => 'Joy';

  @override
  String get icKindWholeCar => 'Butun mashina';

  @override
  String get icLateCancelWarning =>
      'Bepul bekor qilish muddati o\'tgan. Bekor qilish qayd etiladi — ko\'p takrorlansa band qilish cheklanishi mumkin.';

  @override
  String get icLoadError => 'Ma\'lumot yuklanmadi';

  @override
  String get icMyBookings => 'Mening bandlarim';

  @override
  String get icNoBookings => 'Hali band qilingan qatnov yo\'q';

  @override
  String get icNoRoutes => 'Hozircha yo\'nalishlar yo\'q';

  @override
  String get icNoSeatsLeft => 'Joy qolmagan';

  @override
  String get icNoTripsHint => 'Boshqa kunni tanlab ko\'ring';

  @override
  String get icNoTripsTitle => 'Bu kunga qatnov yo\'q';

  @override
  String icOfferedSeatsCount(int count) {
    return '$count ta joy sotuvda';
  }

  @override
  String get icOfferedSeatsHint =>
      'Masalan, yoningizga oilangizdan kimdir o\'tirsa, old o\'rindiqni o\'chiring';

  @override
  String get icOfferedSeatsTitle => 'Qaysi joylarni sotasiz?';

  @override
  String icOutsideArea(String place) {
    return 'Manzil $place hududidan tashqarida';
  }

  @override
  String icOutsideExtension(String place, String maxKm) {
    return 'Manzil ${place}dan $maxKm km dan uzoqda';
  }

  @override
  String get icPaymentCash => 'To\'lov: naqd, haydovchiga';

  @override
  String get icPickAnotherTrip => 'Boshqa qatnovni yoki manzilni tanlang';

  @override
  String get icPickup => 'Olib ketish manzili';

  @override
  String icPlaceAtPoint(String place) {
    return '${place}da';
  }

  @override
  String get icPlaceFromAddress => 'Manzilimdan';

  @override
  String get icPlaceToAddress => 'Manzilimgacha';

  @override
  String icPublishDistrictsDestination(String place) {
    return 'Tushirish tumanlari ($place)';
  }

  @override
  String get icPublishDistrictsHint =>
      'Faqat tanlangan tumanlardagi yo\'lovchilar band qila oladi — mashina shahar bo\'ylab tarqalib ketmaydi';

  @override
  String icPublishDistrictsOrigin(String place) {
    return 'Olish tumanlari ($place)';
  }

  @override
  String icQuoteDetour(int minutes, int limit) {
    return 'Manzilingiz mashinani +$minutes daq aylantiradi (ko\'pi bilan $limit daq)';
  }

  @override
  String get icQuoteFailed => 'Narxni hisoblab bo\'lmadi';

  @override
  String get icQuoteLoading => 'Narx hisoblanmoqda…';

  @override
  String icQuoteOutOfZone(String zones) {
    return 'Bu qatnov faqat shu tumanlarga boradi: $zones';
  }

  @override
  String get icQuoteRetry => 'Qayta urinish';

  @override
  String get icReqAccept => 'Qabul qilish';

  @override
  String get icReqAcceptConfirm => 'Qabul qilish';

  @override
  String get icReqAcceptNewTripHint =>
      'Shu vaqtga yangi qatnov ochiladi; qolgan joylar boshqa yo\'lovchilarga ochiq bo\'ladi.';

  @override
  String get icReqAcceptNoRoom => 'Joy yetmaydi';

  @override
  String get icReqAcceptNoRoomHint =>
      'Bu oraliqdagi qatnovingizda joy yetmaydi, shuning uchun so\'rovni qabul qilib bo\'lmaydi.';

  @override
  String get icReqAcceptOverlap =>
      'Bu oraliq boshqa qatnovingiz bilan to\'qnashadi (orada kamida 3 soat bo\'lishi kerak)';

  @override
  String get icReqAcceptPickTime => 'Jo\'nash vaqtini tanlang';

  @override
  String get icReqAcceptPickTrip => 'Qaysi qatnovingizga qo\'shilsin';

  @override
  String get icReqAcceptSlotPassed =>
      'Tanlangan vaqt o\'tib ketdi — kechroq vaqtni tanlang';

  @override
  String get icReqAcceptTitle => 'So\'rovni qabul qilish';

  @override
  String get icReqAcceptTooLate => 'Bu oraliqqa ulgurib bo\'lmaydi';

  @override
  String get icReqAcceptedExisting => 'Yo\'lovchi qatnovingizga qo\'shildi';

  @override
  String get icReqAcceptedNewTrip =>
      'Yangi qatnov ochildi, yo\'lovchi qo\'shildi';

  @override
  String icReqBoardBonus(String amount) {
    return 'shundan qo\'shimcha $amount';
  }

  @override
  String get icReqBoardEmpty => 'Hozircha ochiq so\'rov yo\'q';

  @override
  String get icReqBoardEmptyHint =>
      'Yangi so\'rov tushsa, push keladi va ro\'yxat o\'zi yangilanadi';

  @override
  String get icReqBoardShort => 'So\'rovlar';

  @override
  String get icReqBoardTitle => 'Yo\'lovchi so\'rovlari';

  @override
  String get icReqBonusDecrease => 'Narxni kamaytirish';

  @override
  String get icReqBonusHint => 'Ixtiyoriy: haydovchi tezroq topiladi';

  @override
  String get icReqBonusIncrease => 'Narxni oshirish';

  @override
  String get icReqBonusTitle => 'Narxni oshirish';

  @override
  String get icReqCancel => 'Bekor qilish';

  @override
  String get icReqCancelBody => 'Haydovchilar uni endi ko\'rmaydi.';

  @override
  String get icReqCancelConfirm => 'Ha, bekor qilish';

  @override
  String get icReqCancelKeep => 'Yo\'q';

  @override
  String get icReqCancelTitle => 'So\'rovni bekor qilasizmi?';

  @override
  String get icReqCancelled => 'So\'rov bekor qilindi';

  @override
  String get icReqCreated =>
      'So\'rov yuborildi — haydovchi topilsa xabar beramiz';

  @override
  String get icReqCtaSubtitle =>
      'So\'rov qoldiring — haydovchilar o\'zlari taklif qiladi';

  @override
  String get icReqCtaTitle => 'Mos vaqt topilmadimi?';

  @override
  String get icReqFound => 'Haydovchi topildi — band yaratildi';

  @override
  String get icReqIntro =>
      'Mos qatnov topilmasa, so\'rov qoldiring: haydovchilarga xabar boradi va birinchi qabul qilgan haydovchi sizni olib ketadi.';

  @override
  String get icReqMineEmpty => 'Hozircha so\'rovlar yo\'q';

  @override
  String get icReqMineEmptyHint =>
      'Mos qatnov topilmasa, qidiruv ekranidan so\'rov qoldiring';

  @override
  String get icReqMineTitle => 'Mening so\'rovlarim';

  @override
  String get icReqNoTripsHint => 'Boshqa kunni tanlang yoki so\'rov qoldiring';

  @override
  String get icReqOpenBooking => 'Bandni ko\'rish';

  @override
  String get icReqRaise => 'Narxni oshirish';

  @override
  String get icReqRaiseConfirm => 'Oshirish';

  @override
  String get icReqRaiseHint =>
      'Narxni faqat oshirish mumkin; yangi narx haydovchilar doskasida darhol ko\'rinadi.';

  @override
  String get icReqRaiseTitle => 'Narxni oshirish';

  @override
  String get icReqRaised => 'Narx oshirildi';

  @override
  String icReqSeats(int count) {
    return '$count joy';
  }

  @override
  String get icReqStatusAccepted => 'Qabul qilindi';

  @override
  String get icReqStatusCancelled => 'Bekor qilindi';

  @override
  String get icReqStatusExpired => 'Muddati tugadi';

  @override
  String get icReqStatusOpen => 'Haydovchi kutilmoqda';

  @override
  String get icReqSubmit => 'So\'rov qoldirish';

  @override
  String get icReqTitle => 'So\'rov qoldirish';

  @override
  String get icReqWaiting => 'Haydovchilar ko\'rmoqda';

  @override
  String get icReqWindowFrom => 'Dan';

  @override
  String get icReqWindowHint =>
      'Haydovchi shu oraliqdagi istalgan vaqtda jo\'naydi. Oraliq tugaguncha haydovchi topilmasa, so\'rov o\'zi yopiladi.';

  @override
  String get icReqWindowInvalid =>
      'Oraliq oxiri boshidan keyin bo\'lishi kerak';

  @override
  String get icReqWindowTitle => 'Qachon jo\'nash qulay';

  @override
  String get icReqWindowTo => 'Gacha';

  @override
  String icReqWindowTooFar(int days) {
    return 'So\'rovni ko\'pi bilan $days kun oldinga qoldirish mumkin';
  }

  @override
  String icReqWindowTooLong(int hours) {
    return 'Oraliq ko\'pi bilan $hours soat bo\'lishi mumkin';
  }

  @override
  String icReqWindowTooShort(int minutes) {
    return 'Oraliq kamida $minutes daqiqa bo\'lishi kerak';
  }

  @override
  String get icReqWindowTooSoon =>
      'Oraliq juda erta tugaydi — kechroq vaqtni tanlang';

  @override
  String get icRetry => 'Qayta urinish';

  @override
  String get icRunArrived => 'Yetib keldim';

  @override
  String get icRunCall => 'Qo\'ng\'iroq qilish';

  @override
  String get icRunCancelledTitle => 'Qatnov bekor qilingan';

  @override
  String get icRunClose => 'Yopish';

  @override
  String icRunCollectCash(String amount) {
    return 'Naqd oling: $amount';
  }

  @override
  String get icRunCompletedTitle => 'Qatnov yakunlandi';

  @override
  String get icRunDepart => 'Surib yo\'lga chiqing';

  @override
  String get icRunDepartHint =>
      'Avval har bir yo\'lovchini oling yoki «Kelmadi» deb belgilang';

  @override
  String get icRunDropOff => 'Tushirdim';

  @override
  String icRunEtaFromPrev(int minutes) {
    return '~$minutes daq';
  }

  @override
  String icRunExtension(String km, String place) {
    return 'Shahar ichida +$km km ($place)';
  }

  @override
  String get icRunNavigate => 'Navigatsiya';

  @override
  String get icRunNoBookings => 'Hali hech kim band qilmagan';

  @override
  String get icRunNoShow => 'Kelmadi';

  @override
  String get icRunNoShowBody =>
      'Band bekor qilinadi, joy qaytarilmaydi. Yo\'lovchiga qo\'ng\'iroq qilib ko\'rdingizmi?';

  @override
  String get icRunNoShowConfirm => 'Ha, kelmadi';

  @override
  String get icRunNoShowTitle => 'Yo\'lovchi kelmadimi?';

  @override
  String get icRunOrderNearest => 'Eng yaqindan tartib';

  @override
  String icRunOrderOptimized(int minutes) {
    return 'Eng qisqa yo\'l tartibi · jami ~$minutes daq';
  }

  @override
  String get icRunPassengers => 'Yo\'lovchilar';

  @override
  String get icRunPhoneLater => 'Raqam jo\'nashga 60 daqiqa qolganda ochiladi';

  @override
  String get icRunPickedUp => 'Olindi';

  @override
  String get icRunReasonNoBookings => 'Qatnovda faol yo\'lovchi yo\'q';

  @override
  String get icRunReasonPending =>
      'Hali olinmagan yo\'lovchi bor — oling yoki «Kelmadi» deb belgilang';

  @override
  String get icRunReasonTooEarly =>
      'Yig\'ish jo\'nashdan 60 daqiqa oldin ochiladi';

  @override
  String get icRunReasonWrongStatus =>
      'Qatnov holati o\'zgargan, ro\'yxat yangilandi';

  @override
  String icRunSeats(int count) {
    return '$count joy';
  }

  @override
  String get icRunStartBoarding => 'Yig\'ishni boshlash';

  @override
  String get icRunStartBoardingHint =>
      'Jo\'nashdan 60 daqiqa oldin yoki mashina to\'lganda ochiladi';

  @override
  String icRunTerminal(String place, int minutes) {
    return 'Keyin $place: ~$minutes daq';
  }

  @override
  String get icRunTitle => 'Qatnov';

  @override
  String icRunTotalCash(String amount) {
    return 'Jami naqd: $amount';
  }

  @override
  String get icRunWholeCar => 'Butun mashina';

  @override
  String get icSearchTitle => 'Shaharlararo';

  @override
  String get icSeatBackLeft => 'Orqa chap';

  @override
  String get icSeatBackMiddle => 'Orqa o\'rta';

  @override
  String get icSeatBackRight => 'Orqa o\'ng';

  @override
  String get icSeatDriver => 'Haydovchi';

  @override
  String get icSeatFree => 'Bo\'sh';

  @override
  String get icSeatFront => 'Old o\'rindiq';

  @override
  String get icSeatMapHint => 'Bir yoki bir nechta joyni bosing';

  @override
  String get icSeatMapTitle => 'O\'rindiqni tanlang';

  @override
  String get icSeatNotOffered => 'Sotilmaydi';

  @override
  String get icSeatPickFirst => 'Avval o\'rindiq tanlang';

  @override
  String icSeatPrice(String price) {
    return '1 joy — $price';
  }

  @override
  String get icSeatSelected => 'Tanlangan';

  @override
  String icSeatSemantic(String seat, String state) {
    return '$seat, $state';
  }

  @override
  String icSeatSurcharge(String amount) {
    return '+$amount';
  }

  @override
  String get icSeatTaken => 'Band';

  @override
  String get icSeatTakenRefresh =>
      'Bu joyni hozirgina boshqa yo\'lovchi oldi — sxema yangilandi';

  @override
  String icSeatsBooked(int count) {
    return '$count joy';
  }

  @override
  String icSeatsChosen(String seats) {
    return 'Joylar: $seats';
  }

  @override
  String get icSeatsCount => 'Joylar soni';

  @override
  String get icSeatsDecrease => 'Joyni kamaytirish';

  @override
  String get icSeatsIncrease => 'Joyni ko\'paytirish';

  @override
  String icSeatsLeft(int count) {
    return '$count ta joy bo\'sh';
  }

  @override
  String get icStatusAccepted => 'Haydovchi yig\'ishni boshladi';

  @override
  String get icStatusArrived => 'Haydovchi keldi';

  @override
  String get icStatusCancelled => 'Bekor qilingan';

  @override
  String get icStatusCompleted => 'Yakunlandi';

  @override
  String get icStatusInProgress => 'Yo\'lda';

  @override
  String get icStatusScheduled => 'Band qilingan';

  @override
  String get icSwap => 'Yo\'nalishni almashtirish';

  @override
  String get icTileSubtitle =>
      'Toshkent, Olmaliq, Ohangaron — joy yoki butun mashina';

  @override
  String get icTileTitle => 'Shaharlararo';

  @override
  String get icTo => 'Qayerga';

  @override
  String get icToday => 'Bugun';

  @override
  String get icTomorrow => 'Ertaga';

  @override
  String get icTotal => 'Jami';

  @override
  String get icTripBoarding => 'Yig\'ilmoqda';

  @override
  String get icTripCancelled => 'Qatnov bekor qilindi';

  @override
  String get icTripCancelledStatus => 'Bekor qilingan';

  @override
  String get icTripCompleted => 'Yakunlangan';

  @override
  String icTripDistricts(String zones) {
    return 'Tumanlar: $zones';
  }

  @override
  String get icTripFull => 'To\'la';

  @override
  String get icTripInProgress => 'Yo\'lda';

  @override
  String get icTripOpen => 'Ochiq';

  @override
  String icWholeCarPrice(String price) {
    return 'Butun mashina — $price';
  }

  @override
  String get icWholeCarUnavailable => 'Butun mashina: joylar allaqachon band';

  @override
  String get incAddPhoto => 'Foto qo\'shish';

  @override
  String get incAppealAction => 'E\'tiroz bildirish';

  @override
  String incAppealDeadline(String date) {
    return 'E\'tiroz muddati: $date';
  }

  @override
  String get incAppealHint => 'Nega qaror noto\'g\'ri deb hisoblaysiz?';

  @override
  String get incAppealOverturned =>
      'E\'tiroz qabul qilindi — chora bekor qilindi';

  @override
  String get incAppealPending => 'E\'tiroz admin tomonidan ko\'rib chiqilmoqda';

  @override
  String get incAppealSent => 'E\'tirozingiz adminga yuborildi';

  @override
  String get incAppealTitle => 'E\'tiroz';

  @override
  String get incAppealUpheld => 'E\'tiroz rad etildi — chora o\'z kuchida';

  @override
  String get incCancel => 'Bekor qilish';

  @override
  String get incCatColdFood => 'Sovuq ovqat';

  @override
  String get incCatDamagedGoods => 'Buzilgan tovar';

  @override
  String get incCatDangerousDriving => 'Xavfli haydash';

  @override
  String get incCatDetour => 'Aylanma yo\'l';

  @override
  String get incCatDidNotPay => 'To\'lamadi';

  @override
  String get incCatDirtyCar => 'Iflos mashina';

  @override
  String get incCatDrunkPassenger => 'Mast yo\'lovchi';

  @override
  String get incCatHarassment => 'Bezorilik / ta\'qib';

  @override
  String get incCatLostCargo => 'Yuk yo\'qoldi';

  @override
  String get incCatLowRating => 'Past baho';

  @override
  String get incCatNoShow => 'Kelmadi';

  @override
  String get incCatOther => 'Boshqa';

  @override
  String get incCatOvercharge => 'Ortiqcha narx';

  @override
  String get incCatRatingSignal => 'Past reyting';

  @override
  String get incCatRude => 'Qo\'pollik';

  @override
  String get incCatSafety => 'Xavfsizlikka tahdid';

  @override
  String get incCatSmoking => 'Chekish';

  @override
  String get incCatVehicleDamage => 'Mashinaga zarar';

  @override
  String get incCatWrongItems => 'Noto\'g\'ri yoki kam tovar';

  @override
  String get incCategoryLabel => 'Nima bo\'ldi?';

  @override
  String get incClose => 'Yopish';

  @override
  String get incComplainAction => 'Shikoyat qoldirish';

  @override
  String get incDescriptionHint => 'Batafsil yozing (kamida 3 belgi)';

  @override
  String get incEmptyAboutMe => 'Sizga nisbatan chora yo\'q';

  @override
  String get incEmptyAboutMeBody =>
      'Ogohlantirish yoki to\'xtatish bo\'lsa, sababi bilan shu yerda ko\'rinadi.';

  @override
  String get incEmptyMine => 'Hali murojaat yo\'q';

  @override
  String get incEmptyMineBody =>
      'Safar yoki buyurtmada muammo bo\'lsa, chek yoki buyurtma sahifasidagi «Muammo bor» tugmasini bosing.';

  @override
  String get incMyTitle => 'Murojaatlarim';

  @override
  String get incOpenDetails => 'Batafsil';

  @override
  String incPhotoCount(int count) {
    return 'Foto: $count';
  }

  @override
  String get incPhotosLabel => 'Foto (ixtiyoriy, 3 tagacha)';

  @override
  String get incPickCategory => 'Sababni tanlang';

  @override
  String get incProblemButton => 'Muammo bor';

  @override
  String incReason(String reason) {
    return 'Sabab: $reason';
  }

  @override
  String incRefunded(String amount) {
    return 'Hamyoningizga qaytarildi: $amount';
  }

  @override
  String get incRemovePhoto => 'Fotoni olib tashlash';

  @override
  String incReportClient(String client) {
    return '$client haqida shikoyat';
  }

  @override
  String get incReportSafetyTitle => 'Xavfsizlik shikoyati';

  @override
  String get incReportTitle => 'Muammo haqida xabar';

  @override
  String incResolution(String note) {
    return 'Qaror: $note';
  }

  @override
  String get incSafetyNote =>
      'Xavf ostida bo\'lsangiz avval 102 ga qo\'ng\'iroq qiling. Xavfsizlik shikoyatini admin darhol ko\'radi.';

  @override
  String get incSafetySuspended =>
      'Xavfsizlik shikoyati — admin ko\'rib chiqquncha ishlash to\'xtatilgan';

  @override
  String get incSanctionBlock => 'Hisob bloklandi';

  @override
  String incSanctionPenalty(String amount) {
    return 'Jarima: $amount';
  }

  @override
  String incSanctionSuspension(int days, String until) {
    return 'To\'xtatish: $days kun ($until gacha)';
  }

  @override
  String get incSanctionWarning => 'Ogohlantirish';

  @override
  String get incSent =>
      'Murojaatingiz qabul qilindi. Natijani «Murojaatlarim» bo\'limida ko\'rasiz.';

  @override
  String get incSentPhotosFailed =>
      'Murojaat qabul qilindi, lekin ba\'zi fotolar yuklanmadi';

  @override
  String get incStatusInvestigating => 'Ko\'rib chiqilmoqda';

  @override
  String get incStatusOpen => 'Qabul qilindi';

  @override
  String get incStatusRejected => 'Tasdiqlanmadi';

  @override
  String get incStatusResolved => 'Hal qilindi';

  @override
  String get incSubjectCourier => 'Kuryer';

  @override
  String get incSubjectLabel => 'Kim haqida?';

  @override
  String get incSubjectVendor => 'Restoran / do\'kon';

  @override
  String get incSubmit => 'Yuborish';

  @override
  String incSuspendedBanner(String until) {
    return 'Hisobingiz $until gacha vaqtincha to\'xtatilgan';
  }

  @override
  String incSuspendedDialogBody(String until) {
    return '$until gacha onlayn chiqa olmaysiz.';
  }

  @override
  String get incSuspendedDialogTitle => 'Hisob vaqtincha to\'xtatilgan';

  @override
  String get incTabAboutMe => 'Menga nisbatan';

  @override
  String get incTabMine => 'Shikoyatlarim';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageUzbek => 'O\'zbekcha';

  @override
  String get lglBirthDate => 'Tug\'ilgan sana';

  @override
  String lglBlockedBannerBody(int count) {
    return 'Huquqiy talablar bajarilmagan: $count ta';
  }

  @override
  String get lglBlockedBannerTitle => 'Taksi uchun onlayn chiqa olmaysiz';

  @override
  String get lglClose => 'Yopish';

  @override
  String get lglCourierHint =>
      'Kuryer sifatida ishlashni davom ettirish uchun «Xizmat turlari» bo\'limida taksini o\'chiring.';

  @override
  String get lglDocCarrierInsurance => 'Tashuvchining javobgarlik sug\'urtasi';

  @override
  String get lglDocCarrierInsuranceHint =>
      'Sug\'urta polisi — amal qilish muddati ko\'rinsin';

  @override
  String get lglDocMedicalCheck => 'Tibbiy ko\'rik ma\'lumotnomasi';

  @override
  String get lglDocMedicalCheckHint =>
      'Yillik tibbiy ko\'rikdan o\'tganingiz haqida';

  @override
  String get lglDocTaxiLicence => 'Taksi litsenziya varaqasi';

  @override
  String get lglDocTaxiLicenceHint => 'Hudud va amal qilish muddati ko\'rinsin';

  @override
  String get lglDocTechInspection => 'Yillik texnik ko\'rik';

  @override
  String get lglDocTechInspectionHint => 'Texnik ko\'rik guvohnomasi';

  @override
  String get lglDuplicatePinfl =>
      'Bu JShShIR boshqa haydovchi profilida ro\'yxatdan o\'tgan';

  @override
  String get lglDuplicateTin =>
      'Bu STIR boshqa haydovchi profilida ro\'yxatdan o\'tgan';

  @override
  String get lglEligibleBody =>
      'Taksi buyurtmalarini qabul qilishingiz mumkin.';

  @override
  String get lglEligibleTitle => 'Barcha talablar bajarilgan';

  @override
  String get lglFill => 'To\'ldirish';

  @override
  String get lglGoOnlineBlockedBody =>
      'Taksi uchun quyidagi talablar bajarilmagan:';

  @override
  String get lglGoOnlineBlockedTitle => 'Onlayn chiqib bo\'lmadi';

  @override
  String get lglIndividualEntrepreneur => 'YaTT (yakka tadbirkor)';

  @override
  String get lglIntro =>
      'Taksi sifatida ishlash uchun Vazirlar Mahkamasining 200-son qarori talablari. Ma\'lumotlar 1% soliq hisoboti va cheklarda ishlatiladi.';

  @override
  String get lglLegalRequirement => 'Taksi uchun huquqiy talab';

  @override
  String get lglLicenceIssuedAt =>
      'Haydovchilik guvohnomasi (B toifa) berilgan sana';

  @override
  String get lglLoadFailed => 'Huquqiy profilni yuklab bo\'lmadi';

  @override
  String get lglLockedNote =>
      'Hujjatingiz tasdiqlangan. JShShIR, STIR, soliq maqomi va tug\'ilgan sanani o\'zgartirish uchun operatorga murojaat qiling.';

  @override
  String get lglMenuSubtitle => 'Soliq maqomi, JShShIR, litsenziya';

  @override
  String get lglNotEligibleTitle => 'Bajarilmagan talablar';

  @override
  String get lglOpenDocuments => 'Hujjatlarni yuklash';

  @override
  String get lglOpenProfile => 'Huquqiy profilni ochish';

  @override
  String get lglPinfl => 'JShShIR (PINFL)';

  @override
  String get lglPinflHint => '14 ta raqam — pasport yoki ID-kartada';

  @override
  String get lglSave => 'Saqlash';

  @override
  String get lglSaved => 'Huquqiy profil saqlandi';

  @override
  String get lglSelectDate => 'Sanani tanlang';

  @override
  String get lglSelectRegion => 'Hududni tanlang';

  @override
  String get lglSelfEmployed => 'O\'zini o\'zi band qilgan';

  @override
  String get lglStatusBlocking =>
      'Taksi uchun onlayn chiqish to\'xtatilgan. Quyidagilarni to\'ldiring.';

  @override
  String lglStatusGrace(String date) {
    return '$date dan boshlab majburiy. Hozircha ishlashingiz mumkin.';
  }

  @override
  String get lglStatusWarning =>
      'Hozircha ogohlantirish — ishlashingizga to\'sqinlik qilmaydi.';

  @override
  String get lglTaxStatus => 'Soliq maqomi';

  @override
  String get lglTaxiLicenceNumber => 'Taksi litsenziya varaqasi raqami';

  @override
  String get lglTaxiLicenceRegion => 'Litsenziya hududi';

  @override
  String get lglTin => 'STIR (INN)';

  @override
  String get lglTinHintOptional => '9 ta raqam — ixtiyoriy';

  @override
  String get lglTinHintRequired => '9 ta raqam — YaTT uchun majburiy';

  @override
  String get lglTitle => 'Huquqiy profil';

  @override
  String get lglValPinflFormat =>
      'JShShIR 14 ta raqamdan iborat bo\'lishi kerak';

  @override
  String get lglValPinflRequired => 'JShShIR kiriting';

  @override
  String get lglValTaxStatusRequired => 'Soliq maqomini tanlang';

  @override
  String get lglValTinFormat => 'STIR 9 ta raqamdan iborat bo\'lishi kerak';

  @override
  String get lglValTinRequired => 'YaTT uchun STIR majburiy';

  @override
  String get ofrAccept => 'Qabul qilaman';

  @override
  String get ofrAcceptFailed =>
      'Saqlab bo\'lmadi. Internetni tekshirib, qayta urinib ko\'ring.';

  @override
  String get ofrDriverTermsLink => 'Haydovchi ofertasi';

  @override
  String get ofrLater => 'Keyinroq';

  @override
  String get ofrLogout => 'Chiqish';

  @override
  String get ofrOutdatedReloaded =>
      'Hujjatning yangi tahriri chiqdi — iltimos, qaytadan ko\'rib chiqing.';

  @override
  String get ofrPrivacyLink => 'Maxfiylik siyosati';

  @override
  String get ofrReadFull => 'To\'liq matnni o\'qish';

  @override
  String get ofrSheetIntro =>
      'Davom etish uchun quyidagi hujjatlarni o\'qing va qabul qiling.';

  @override
  String get ofrSheetIntroDriver =>
      'Onlayn chiqish uchun haydovchi ofertasining joriy tahririni qabul qiling.';

  @override
  String get ofrSheetTitleNew => 'Foydalanish shartlari';

  @override
  String get ofrSheetTitleUpdated => 'Shartlar yangilandi';

  @override
  String get ofrTermsLink => 'Foydalanish shartlari';

  @override
  String get ofrVendorTermsLink => 'Sotuvchi shartlari';

  @override
  String ofrVersion(String version) {
    return 'Tahrir $version';
  }

  @override
  String get ofrWhatChanged => 'Nima o\'zgardi';

  @override
  String get paxAbout => 'Dastur haqida';

  @override
  String get paxAddFavorite => 'Qo\'shish';

  @override
  String get paxAddStop => 'To\'xtash qo\'shish';

  @override
  String get paxAddressNotFound => 'Manzilni topib bo\'lmadi';

  @override
  String get paxAddressNotFoundHint =>
      'Xaritadan aniq joyni belgilang yoki boshqacha yozib ko\'ring';

  @override
  String get paxAddressResolveFailed => 'Manzilni aniqlab bo\'lmadi';

  @override
  String paxApproxDistance(String distance) {
    return 'taxminan $distance';
  }

  @override
  String get paxBack => 'Orqaga';

  @override
  String get paxCall => 'Qo\'ng\'iroq';

  @override
  String get paxCallFailed => 'Qo\'ng\'iroq qilib bo\'lmadi';

  @override
  String get paxCancel => 'Bekor qilish';

  @override
  String get paxCancelConfirmYes => 'Ha, bekor qilish';

  @override
  String get paxCancelFailed => 'Bekor qilib bo\'lmadi';

  @override
  String paxCancelFeeWarning(String fee) {
    return 'Haydovchi sizga vaqt sarfladi: bekor qilsangiz $fee jarima — u to\'liq haydovchiga o\'tadi. Hamyonda yetmasa, qarz bo\'lib qoladi.';
  }

  @override
  String paxCancelFreeUntil(String time) {
    return '$time gacha bekor qilish bepul.';
  }

  @override
  String get paxCancelReasonChangedMind => 'Fikrimni o\'zgartirdim';

  @override
  String get paxCancelReasonHint => 'Sababni yozing...';

  @override
  String get paxCancelReasonLongWait => 'Juda uzoq kutdim';

  @override
  String get paxCancelReasonOther => 'Boshqa sabab';

  @override
  String get paxCancelReasonPrompt =>
      'Buyurtmani bekor qilish sababini tanlang:';

  @override
  String get paxCancelReasonTitle => 'Bekor qilish sababi';

  @override
  String get paxCancelReasonTooExpensive => 'Narx juda qimmat';

  @override
  String paxCancelScheduleBody(String when) {
    return '$when ga rejalashtirilgan safar bekor qilinsinmi?';
  }

  @override
  String get paxCancelScheduleTitle => 'Rejani bekor qilish';

  @override
  String get paxCancelTrip => 'Safarni bekor qilish';

  @override
  String get paxCancelTripUnavailable =>
      'Safar boshlangan — endi bekor qilib bo\'lmaydi';

  @override
  String paxCancelWithFee(String fee) {
    return 'Ha, $fee to\'layman';
  }

  @override
  String paxCardAutoChargeHint(String card) {
    return 'Safar tugaganda yo\'l haqi $card kartadan yechiladi.';
  }

  @override
  String paxCardChip(String lastFour) {
    return 'Karta •• $lastFour';
  }

  @override
  String paxCardPaymentStartFailed(String error) {
    return 'To\'lovni hozir boshlab bo\'lmadi: $error. Buyurtma qabul qilindi, safar oxirida to\'lov amalga oshiriladi.';
  }

  @override
  String get paxClear => 'Tozalash';

  @override
  String get paxClose => 'Yopish';

  @override
  String paxCoverageWarning(String area) {
    return 'Bu hududda hozircha xizmat ko\'rsatilmaymiz. Eng yaqin xizmat hududi: $area.';
  }

  @override
  String get paxCurrentLocation => 'Joriy joylashuv';

  @override
  String get paxDestination => 'Manzil';

  @override
  String get paxDetailCar => 'Mashina';

  @override
  String get paxDetailDate => 'Sana';

  @override
  String get paxDetailDistance => 'Masofa';

  @override
  String get paxDetailDriver => 'Haydovchi';

  @override
  String get paxDetailDuration => 'Vaqt';

  @override
  String get paxDetailFrom => 'Chiqish';

  @override
  String get paxDetailPrice => 'Narx';

  @override
  String get paxDetailStatus => 'Holat';

  @override
  String get paxDone => 'Tayyor';

  @override
  String get paxDriverAlmostThere => 'Haydovchi deyarli yetib keldi';

  @override
  String paxDriverEta(int minutes) {
    return 'Haydovchi $minutes daqiqada yetib keladi';
  }

  @override
  String get paxEditProfile => 'Ma\'lumotlarni tahrirlash';

  @override
  String get paxEnterAddress => 'Manzilni kiriting';

  @override
  String get paxEtaHeroAlmost => 'Yetib kelyapti';

  @override
  String get paxEtaHeroAlmostCaption => 'Chiqishga tayyorlaning';

  @override
  String get paxEtaHeroCaption => 'Haydovchi yo\'lda';

  @override
  String paxEtaHeroMinutes(int minutes) {
    return '$minutes daq';
  }

  @override
  String get paxExtras => 'Qo\'shimcha';

  @override
  String paxExtrasCount(int count) {
    return 'Qo\'shimcha · $count';
  }

  @override
  String paxExtrasListSemantics(String options) {
    return 'Qo\'shimcha talablar: $options';
  }

  @override
  String get paxExtrasNoneSemantics => 'Qo\'shimcha talablar: yo\'q';

  @override
  String get paxFavoriteHome => 'Uy';

  @override
  String get paxFavoriteNameHint => 'Nomi (masalan, Bozor)';

  @override
  String get paxFavoriteWork => 'Ish';

  @override
  String get paxFirstName => 'Ism';

  @override
  String get paxFirstNameHint => 'Ismingiz';

  @override
  String get paxFrom => 'Qayerdan';

  @override
  String paxFromChangeSemantics(String address) {
    return 'Qayerdan: $address. O\'zgartirish';
  }

  @override
  String get paxGenericError => 'Xatolik yuz berdi';

  @override
  String get paxHasScheduledTrip => 'Rejalashtirilgan safar bor';

  @override
  String get paxHelp => 'Yordam';

  @override
  String get paxHighDemand => 'Talab yuqori';

  @override
  String get paxHistoryEmpty => 'Sayohat tarixi yo\'q';

  @override
  String get paxHistoryTitle => 'Sayohat tarixi';

  @override
  String get paxInterruptedBody =>
      'Safar shu nuqtagacha bo\'lgan narx bilan yakunlandi. Shu joydan yangi taksi chaqiraylikmi?';

  @override
  String get paxInterruptedClose => 'Yopish';

  @override
  String get paxInterruptedNewSearch => 'Shu yerdan yangi taksi';

  @override
  String get paxInterruptedTitle => 'Safar uzildi';

  @override
  String get paxLastName => 'Familiya';

  @override
  String get paxLastNameHint => 'Familiyangiz';

  @override
  String get paxLocatingAddress => 'Joylashuv aniqlanmoqda...';

  @override
  String get paxLocation => 'Joylashuv';

  @override
  String get paxLogout => 'Chiqish';

  @override
  String get paxLogoutConfirmBody => 'Hisobdan chiqmoqchimisiz?';

  @override
  String get paxLogoutConfirmTitle => 'Chiqishni tasdiqlang';

  @override
  String get paxLostItemButton => 'Buyum qoldirdim';

  @override
  String get paxLostItemDialogHint => 'Masalan: qora hamyon, orqa o\'rindiqda';

  @override
  String get paxLostItemDialogTitle => 'Nima qoldirdingiz?';

  @override
  String get paxLostItemSent =>
      'Haydovchiga xabar yuborildi — javobni «Yo\'qolgan buyumlar» bo\'limida ko\'rasiz';

  @override
  String get paxLostItems => 'Yo\'qolgan buyumlar';

  @override
  String get paxMenu => 'Menyu';

  @override
  String get paxMessage => 'Xabar';

  @override
  String paxMeteredRates(String base, String perKm, String perMin, String min) {
    return 'Taksometr: $base + $perKm/km + $perMin/daq, kamida $min. Yakuniy narx bosib o\'tilgan yo\'l va vaqtga qarab safar oxirida hisoblanadi.';
  }

  @override
  String get paxMeteredTo => 'Manzilsiz — taksometr bo\'yicha';

  @override
  String paxNearbyFreeDrivers(int count) {
    return 'Yaqinda $count ta bo\'sh haydovchi';
  }

  @override
  String get paxNearbyFreeDriversMany =>
      'Yaqinda 10 dan ortiq bo\'sh haydovchi';

  @override
  String get paxNearbyNone => 'Hozir yaqinda bo\'sh haydovchi yo\'q';

  @override
  String get paxNearbyNoneHint =>
      'Hozir yaqinda bo\'sh haydovchi yo\'q. Buyurtma bersangiz, 3 daqiqa davomida izlaymiz.';

  @override
  String get paxNo => 'Yo\'q';

  @override
  String get paxNoDestination => 'Manzilsiz';

  @override
  String get paxNoDriversBody =>
      'Yaqin atrofdagi haydovchilar hozir band. Qayta izlab ko\'ring yoki boshqa tarifni tanlang.';

  @override
  String get paxNoDriversClose => 'Yopish';

  @override
  String get paxNoDriversNearby => 'Yaqin atrofda haydovchi topilmadi';

  @override
  String get paxNoDriversNearbyRetry =>
      'Yaqin atrofda haydovchi topilmadi. Birozdan so\'ng qayta urinib ko\'ring.';

  @override
  String get paxNoDriversOtherTariff => 'Boshqa tarif';

  @override
  String get paxNoDriversRetry => 'Qayta izlash';

  @override
  String get paxNoDriversTitle => 'Haydovchi topilmadi';

  @override
  String get paxNoResults => 'Natija topilmadi';

  @override
  String get paxNoTariffs => 'Tariflar mavjud emas';

  @override
  String get paxNotifications => 'Bildirishnomalar';

  @override
  String get paxNow => 'Hozir';

  @override
  String get paxOrderCta => 'Buyurtma';

  @override
  String get paxOrderDetails => 'Buyurtma tafsilotlari';

  @override
  String get paxOrderMissingRouteOrTariff => 'Manzil va tarif tanlanmagan';

  @override
  String get paxOutsideServiceArea => 'Xizmat hududidan tashqarida';

  @override
  String get paxParcelConfirmReturned => 'Posilka qaytib keldi';

  @override
  String get paxParcelPinHint =>
      'Qabul qiluvchiga ayting. Haydovchi posilkani shu kodsiz topshira olmaydi.';

  @override
  String get paxParcelPinTitle => 'Topshirish kodi';

  @override
  String paxParcelReturnFeeExplain(int percent) {
    return 'To\'lov: yetkazish haqi + qaytarish haqi (yetkazish haqining $percent%)';
  }

  @override
  String get paxParcelReturningHint =>
      'Haydovchi posilkani topshira olmadi va uni sizga qaytarmoqda. Posilkani qo\'lingizga olgach, tasdiqlang.';

  @override
  String get paxParcelReturningTitle => 'Posilka qaytarilmoqda';

  @override
  String get paxPaymentCard => 'Karta';

  @override
  String get paxPaymentCash => 'Naqd';

  @override
  String get paxPaymentMethods => 'To\'lov usullari';

  @override
  String get paxPickOnMap => 'Xaritadan tanlash';

  @override
  String get paxPickThisPlace => 'Shu joyni tanlash';

  @override
  String get paxPickupPoint => 'Olish nuqtasi';

  @override
  String get paxPreciseLocationEnable => 'Yoqish';

  @override
  String get paxPreciseLocationHint =>
      'Joylashuv taxminiy — olish nuqtasi ~1 km xato bo\'lishi mumkin. Aniq joylashuvni yoqing.';

  @override
  String get paxPriceLocked => 'Narx qotirilgan — safar paytida o\'zgarmaydi.';

  @override
  String get paxProfileSaved => 'Ma\'lumotlar saqlandi';

  @override
  String get paxProfileTitle => 'Profil';

  @override
  String get paxRateCloseWithoutTip => 'Chaqimsiz yopish';

  @override
  String get paxRateCommentHint => 'Haydovchi haqida izoh...';

  @override
  String get paxRateHowWasTrip => 'Safar qanday kechdi?';

  @override
  String get paxRatePleaseRate => 'Iltimos, baho bering';

  @override
  String paxRatePrimaryNoTipSemantics(String action) {
    return '$action, chaqimsiz';
  }

  @override
  String paxRatePrimaryWithTipSemantics(String action, String amount) {
    return '$action, $amount chaqim bilan';
  }

  @override
  String get paxRateSkip => 'O\'tkazib yuborish';

  @override
  String paxRateStarSemantics(int count) {
    return '$count yulduz';
  }

  @override
  String get paxRateThanks => 'Bahoyingiz uchun rahmat!';

  @override
  String paxRateTipSent(String amount) {
    return '$amount chaqim haydovchiga yuborildi. Rahmat!';
  }

  @override
  String get paxRatingBad => 'Yomon';

  @override
  String get paxRatingExcellent => 'Ajoyib!';

  @override
  String get paxRatingGood => 'Yaxshi';

  @override
  String get paxRatingOk => 'Oddiy';

  @override
  String get paxRatingPickStars => 'Yulduz tanlang';

  @override
  String paxRatingValue(String rating) {
    return '$rating reyting';
  }

  @override
  String get paxRatingVeryBad => 'Juda yomon';

  @override
  String get paxReceiptAddressMissing => 'Manzil saqlanmagan';

  @override
  String get paxReceiptCopySemantics => 'Chek matnini nusxalash';

  @override
  String get paxReceiptDiscount => 'Chegirma';

  @override
  String paxReceiptDiscountWithCode(String code) {
    return 'Chegirma ($code)';
  }

  @override
  String get paxReceiptDropoff => 'Tushish';

  @override
  String get paxReceiptDuration => 'Davomiyligi';

  @override
  String get paxReceiptFareBreakdown => 'Narx tarkibi';

  @override
  String get paxReceiptForbiddenBody =>
      'Chekni faqat safar yo\'lovchisi, tayinlangan haydovchi yoki menejer ko\'ra oladi.';

  @override
  String get paxReceiptForbiddenTitle => 'Bu chek sizga tegishli emas';

  @override
  String get paxReceiptGrandTotal => 'Yakuniy';

  @override
  String get paxReceiptLoading => 'Chek yuklanmoqda';

  @override
  String get paxReceiptNoBreakdown =>
      'Bu safar uchun narx tarkibi saqlanmagan. Quyida faqat yakuniy hisob ko\'rsatilgan.';

  @override
  String get paxReceiptNoPaymentInfo => 'To\'lov ma\'lumoti saqlanmagan.';

  @override
  String paxReceiptOrderNumber(String number) {
    return 'Buyurtma № $number';
  }

  @override
  String get paxReceiptOrderNumberLabel => 'Buyurtma raqami';

  @override
  String get paxReceiptParseError => 'Chek ma\'lumotlari o\'qilmadi';

  @override
  String get paxReceiptPayment => 'To\'lov';

  @override
  String get paxReceiptPaymentMethod => 'Usul';

  @override
  String get paxReceiptPaymentStatus => 'Holati';

  @override
  String get paxReceiptPickup => 'Olib ketish';

  @override
  String get paxReceiptService => 'Xizmat';

  @override
  String paxReceiptStop(int index) {
    return 'To\'xtash $index';
  }

  @override
  String get paxReceiptSubtotal => 'Jami';

  @override
  String get paxReceiptTariff => 'Tarif';

  @override
  String get paxReceiptTextCopied => 'Chek matni nusxalandi';

  @override
  String get paxReceiptTip => 'Chaqim';

  @override
  String get paxReceiptTipHint => 'Komissiyasiz — to\'liq haydovchiga';

  @override
  String get paxReceiptTitle => 'Safar cheki';

  @override
  String paxReceiptUnpaid(String amount) {
    return 'To\'lanmagan qoldiq: $amount. Hamyonni to\'ldiring — qarz yangi buyurtma berishni to\'sib qo\'yadi.';
  }

  @override
  String get paxReceiptWaitingNote =>
      'Kutish haqi belgilangan narxga kirmaydi: bepul daqiqalardan keyin har boshlangan daqiqa alohida qo\'shiladi.';

  @override
  String get paxRecentPlaces => 'Oxirgi manzillar';

  @override
  String get paxReferralApplied => 'Referral kodi qo\'llandi!';

  @override
  String get paxReferralAppliedBanner =>
      'Referral kodi muvaffaqiyatli qo\'llandi';

  @override
  String get paxReferralApply => 'Qo\'llash';

  @override
  String get paxReferralCardHint =>
      'Do\'stingiz ilovaga birinchi safarida ushbu kodni kiritsa, ikkovingiz ham bonus olasiz';

  @override
  String get paxReferralCodeCopied => 'Kod nusxalandi';

  @override
  String get paxReferralCopy => 'Nusxalash';

  @override
  String get paxReferralEnterCode => 'Kodni kiriting';

  @override
  String get paxReferralEnterFriendCode => 'Do\'stingizning kodini kiriting';

  @override
  String get paxReferralErrAlreadyApplied =>
      'Sizda allaqachon referral kodi qo\'llangan';

  @override
  String get paxReferralErrInvalid => 'Bunday referral kod topilmadi';

  @override
  String get paxReferralErrOwnCode =>
      'O\'zingizning kodingizni qo\'llay olmaysiz';

  @override
  String get paxReferralInvitedCount => 'Taklif qilinganlar';

  @override
  String get paxReferralShare => 'Ulashish';

  @override
  String get paxReferralShareCopied =>
      'Taklif matni nusxalandi — do\'stingizga yuboring';

  @override
  String paxReferralShareMessage(String code) {
    return 'Angren Taxi\'ga taklif qilaman! Ro\'yxatdan o\'tishda mening kodimni kiriting: $code';
  }

  @override
  String get paxReferralTitle => 'Do\'stlarni taklif qilish';

  @override
  String get paxReferralTotalBonus => 'Jami bonus';

  @override
  String get paxReferralYourCode => 'SIZNING REFERRAL KODINGIZ';

  @override
  String get paxRemoveStop => 'To\'xtashni olib tashlash';

  @override
  String get paxRepeatRide => 'Safarni takrorlash';

  @override
  String get paxResolvingAddress => 'Manzil aniqlanmoqda...';

  @override
  String get paxRouteLoading => 'Yo\'nalish yuklanmoqda...';

  @override
  String paxSafetyCheckCountdown(String time) {
    return 'Javob bo\'lmasa, $time dan keyin dispetcherga xabar beriladi';
  }

  @override
  String get paxSafetyCheckEscalated => 'Dispetcherga xabar berildi';

  @override
  String get paxSafetyCheckHelp => 'Yordam kerak';

  @override
  String get paxSafetyCheckLongStop =>
      'Mashina uzoq vaqtdan beri to\'xtab turibdi.';

  @override
  String get paxSafetyCheckOk => 'Ha, hammasi yaxshi';

  @override
  String get paxSafetyCheckRouteDeviation => 'Mashina manzildan uzoqlashmoqda.';

  @override
  String get paxSafetyCheckSignalLost => 'Haydovchi bilan aloqa uzildi.';

  @override
  String get paxSafetyCheckTitle => 'Hammasi joyidami?';

  @override
  String get paxSave => 'Saqlash';

  @override
  String get paxSaveAddress => 'Manzilni saqlash';

  @override
  String get paxSaveAddressFailed => 'Manzilni saqlab bo\'lmadi';

  @override
  String get paxSavedAddresses => 'Saqlangan manzillar';

  @override
  String get paxSavedPlaces => 'Saqlangan joylar';

  @override
  String get paxScheduleCancelled => 'Reja bekor qilindi';

  @override
  String get paxScheduleCta => 'Rejalashtirish';

  @override
  String get paxScheduleHint =>
      'Haydovchi belgilangan vaqtdan 10 daqiqa oldin qidiriladi. Narx hozir qotiriladi va o\'zgarmaydi.';

  @override
  String get paxScheduleNoSlots =>
      'Bu kun uchun vaqt qolmadi — keyingi kunni tanlang.';

  @override
  String get paxScheduleOrderNow => 'Hozir buyurtma qilaman';

  @override
  String get paxSchedulePickTime => 'Vaqtni tanlang';

  @override
  String get paxScheduleTitle => 'Safarni rejalashtirish';

  @override
  String get paxScheduledEmptyBody =>
      'Tarif ekranida vaqtni belgilab, safarni oldindan buyurtma qilishingiz mumkin.';

  @override
  String get paxScheduledEmptyTitle => 'Rejalashtirilgan safarlar yo\'q';

  @override
  String get paxScheduledPriceNote =>
      'Narx hozir qotiriladi va safar kunida o\'zgarmaydi — kutish haqi bundan tashqari. Haydovchi belgilangan vaqtdan 10 daqiqa oldin qidiriladi.';

  @override
  String get paxScheduledTripsTitle => 'Rejalashtirilgan safarlar';

  @override
  String get paxSearchAddressHint => 'Manzilni qidiring...';

  @override
  String get paxSearchAddressSemantics => 'Manzilni qidiring';

  @override
  String paxSearchElapsed(String time) {
    return 'Izlanmoqda · $time';
  }

  @override
  String get paxSearchPlaceHint => 'Ko\'cha, mahalla, joy nomi...';

  @override
  String get paxSearchStageBusy =>
      'Hozircha hamma band — izlashda davom etamiz';

  @override
  String get paxSearchStageNearby =>
      'Yaqin atrofdagi haydovchilar tekshirilmoqda';

  @override
  String get paxSearchStageWiden => 'Qidiruv hududi kengaytirilmoqda';

  @override
  String paxSeats(int count) {
    return '$count o\'rin';
  }

  @override
  String get paxSend => 'Yuborish';

  @override
  String get paxShareTripCopied => 'Safar ma\'lumoti nusxalandi';

  @override
  String paxShareTripDriver(String name, String car) {
    return 'Haydovchi: $name, $car';
  }

  @override
  String paxShareTripFrom(String address) {
    return 'Qayerdan: $address';
  }

  @override
  String get paxShareTripHeader => 'Angren Taxi — safarim';

  @override
  String paxShareTripStatus(String status) {
    return 'Holat: $status';
  }

  @override
  String paxShareTripTo(String address) {
    return 'Qayerga: $address';
  }

  @override
  String get paxSomSuffix => 'so\'m';

  @override
  String get paxSosAlertDispatchers => 'Dispetcherlarga xabar berish';

  @override
  String get paxSosBody =>
      'Xavfsizligingiz biz uchun muhim. Kerak bo\'lsa, quyidagi tugmalardan birini bosing.';

  @override
  String get paxSosDispatchersAlerted => 'Dispetcherlarga xabar yuborildi';

  @override
  String get paxSosEmergencyCall => 'Favqulodda chaqiruv (102/103)';

  @override
  String get paxSosSemantics => 'SOS — favqulodda yordam';

  @override
  String get paxSosTitle => 'Favqulodda yordam';

  @override
  String get paxStop => 'To\'xtash';

  @override
  String get paxStopPoint => 'To\'xtash nuqtasi';

  @override
  String paxSurgeNotice(String multiplier) {
    return 'Hozir talab yuqori — narx ${multiplier}x. Bir necha daqiqadan keyin arzonlashishi mumkin.';
  }

  @override
  String paxTariffWaitingNote(int freeMinutes, String perMinute) {
    return 'Haydovchi kelgach $freeMinutes daqiqa kutish bepul, keyin har boshlangan daqiqa uchun $perMinute. Bu haq ko\'rsatilgan narxdan alohida qo\'shiladi.';
  }

  @override
  String get paxTipAlreadyGiven => 'Bu safar uchun chaqim allaqachon berilgan.';

  @override
  String get paxTipExplainer =>
      'Summa to\'liq haydovchiga o\'tadi — komissiya ushlanmaydi. Hamyoningizdan yechiladi.';

  @override
  String get paxTipInsufficientFunds =>
      'Hamyonda mablag\' yetarli emas. Hamyonni to\'ldiring yoki kichikroq summa tanlang.';

  @override
  String get paxTipNotYourTrip => 'Bu safar sizga tegishli emas.';

  @override
  String get paxTipOptional => 'Ixtiyoriy';

  @override
  String get paxTipOther => 'Boshqa';

  @override
  String paxTipRangeError(String min, String max) {
    return 'Chaqim $min dan ${max}gacha bo\'lishi kerak';
  }

  @override
  String get paxTipTitle => 'Haydovchiga chaqim';

  @override
  String get paxTo => 'Qayerga';

  @override
  String paxTripOptionsFeeNote(String amount) {
    return 'Tanlangan opsiyalar uchun $amount narxga qo\'shiladi.';
  }

  @override
  String get paxTripOptionsHint =>
      'Faqat shu talablarni bajara oladigan haydovchi qidiriladi — bu biroz ko\'proq vaqt olishi mumkin.';

  @override
  String get paxTripOptionsTitle => 'Qo\'shimcha talablar';

  @override
  String get paxTripScheduled => 'Safar rejalashtirildi';

  @override
  String paxTripTimeSemantics(String time) {
    return 'Safar vaqti: $time';
  }

  @override
  String get paxTripsStat => 'Sayohatlar';

  @override
  String get paxUnknownAddress => 'Noma\'lum manzil';

  @override
  String paxUpcomingTrip(String when) {
    return 'Kelgusi safar: $when';
  }

  @override
  String get paxUserFallback => 'Foydalanuvchi';

  @override
  String get paxWaitingFree => 'Bepul kutish';

  @override
  String paxWaitingFreeCaption(String perMinute) {
    return 'Keyin $perMinute/daqiqa, safar narxiga qo\'shiladi';
  }

  @override
  String paxWaitingFreeSemantics(String remaining, String perMinute) {
    return 'Bepul kutish tugashiga $remaining qoldi, keyin har daqiqa uchun $perMinute safar narxiga qo\'shiladi';
  }

  @override
  String get paxWaitingPaid => 'Kutish haqi';

  @override
  String paxWaitingPaidCaption(String elapsed) {
    return 'Jami $elapsed · safar narxiga qo\'shiladi';
  }

  @override
  String paxWaitingPaidSemantics(String amount, String elapsed) {
    return 'Kutish haqi $amount, jami $elapsed kutildi. Safar narxiga qo\'shiladi.';
  }

  @override
  String get paxWhereTo => 'Qayerga borasiz?';

  @override
  String saActiveOrderLabel(String service, String title, String stage) {
    return 'Faol buyurtma: $service. $title. $stage';
  }

  @override
  String get saAdBadge => 'Reklama';

  @override
  String get saAdOpenFailed => 'Havolani ochib bo\'lmadi';

  @override
  String saAddItemToCartLabel(String name) {
    return '$name — savatga qo\'shish';
  }

  @override
  String saAddToCartWithPrice(String price) {
    return 'Savatga · $price';
  }

  @override
  String get saAddedToCart => 'Savatga qo\'shildi';

  @override
  String get saAddressApartment => 'Xonadon';

  @override
  String get saAddressCourierNote => 'Kuryerga izoh';

  @override
  String get saAddressCourierNoteHint =>
      'Masalan: kelganda qo\'ng\'iroq qiling';

  @override
  String get saAddressDetailsPrefilled => 'Oxirgi buyurtmadan to\'ldirildi';

  @override
  String get saAddressDetailsSubtitle => 'Kuryer sizni tezroq topishi uchun';

  @override
  String get saAddressDetailsTitle => 'Manzil tafsilotlari';

  @override
  String get saAddressEntrance => 'Podyezd';

  @override
  String get saAddressFloor => 'Qavat';

  @override
  String get saAddressIntercom => 'Domofon';

  @override
  String get saAddressLabelHome => 'Uy';

  @override
  String get saAddressLabelParents => 'Ota-onam';

  @override
  String get saAddressLabelWork => 'Ish';

  @override
  String get saAddressLandmark => 'Mo\'ljal';

  @override
  String get saAddressLandmarkHint => 'Masalan: maktab yonida, yashil darvoza';

  @override
  String get saAddressResolving => 'Manzil aniqlanmoqda…';

  @override
  String saAddressSaveFailed(String message) {
    return 'Manzilni saqlab bo\'lmadi: $message';
  }

  @override
  String get saAddressSaved =>
      'Manzil saqlandi — keyingi safar bir bosishda tanlanadi';

  @override
  String get saAngrenCity => 'Angren shahri';

  @override
  String get saBack => 'Orqaga';

  @override
  String get saBackToHome => 'Bosh sahifaga';

  @override
  String saBadgeCount(String count) {
    return '$count ta';
  }

  @override
  String get saCallDriver => 'Haydovchiga qo\'ng\'iroq qilish';

  @override
  String get saCallFailed => 'Qo\'ng\'iroq qilib bo\'lmadi';

  @override
  String saCallFailedDialManually(String phone) {
    return 'Qo\'ng\'iroq qilib bo\'lmadi — $phone raqamiga o\'zingiz qo\'ng\'iroq qiling';
  }

  @override
  String get saCancel => 'Bekor qilish';

  @override
  String saCancelFailed(String message) {
    return 'Bekor qilib bo\'lmadi: $message';
  }

  @override
  String get saCancelNotAllowedHint =>
      'Restoran buyurtmani qabul qildi — bekor qilish uchun qo\'llab-quvvatlashga yozing';

  @override
  String get saCancelNotAllowedMarketHint =>
      'Do\'kon buyurtmani qabul qildi — bekor qilish uchun qo\'llab-quvvatlashga yozing';

  @override
  String get saCancelOrderAction => 'Buyurtmani bekor qilish';

  @override
  String get saCancelOrderConfirm => 'Ha, bekor qilish';

  @override
  String get saCancelOrderKeep => 'Yo\'q, qoldirish';

  @override
  String get saCancelOrderReasonPrompt => 'Sababini tanlang (ixtiyoriy)';

  @override
  String get saCancelOrderTitle => 'Buyurtmani bekor qilasizmi?';

  @override
  String get saCancelReasonChangedMind => 'Fikrimni o\'zgartirdim';

  @override
  String get saCancelReasonHint => 'Sababni yozing';

  @override
  String saCancelReasonLabel(String reason) {
    return 'Sabab: $reason';
  }

  @override
  String get saCancelReasonOther => 'Boshqa sabab';

  @override
  String get saCancelReasonTooLong => 'Juda uzoq kutish';

  @override
  String get saCancelReasonWrongAddress => 'Manzil noto\'g\'ri';

  @override
  String get saCancelReasonWrongItems => 'Noto\'g\'ri tanlabman';

  @override
  String get saCargoAddressHint =>
      'Manzillarni keyingi qadamda xaritadan tanlaysiz — aniq narx masofaga qarab o\'sha yerda hisoblanadi.';

  @override
  String get saCargoCallCourier => 'Kuryer chaqirish';

  @override
  String get saCargoCourier => 'Kuryer';

  @override
  String get saCargoLight => 'Yengil';

  @override
  String get saCargoLoaders => 'Yuk ortuvchilar (ixtiyoriy)';

  @override
  String get saCargoLoadersRange => '0 dan 10 tagacha';

  @override
  String get saCargoSubtitle => 'Shahar ichida tez yetkazib berish';

  @override
  String get saCargoTitle => 'Cargo · Yuk yetkazish';

  @override
  String get saCargoTruck => 'Yuk';

  @override
  String get saCargoUpTo1t => '1 t gacha';

  @override
  String get saCargoUpTo300kg => '300 kg gacha';

  @override
  String get saCargoUpTo5kg => '5 kg gacha';

  @override
  String get saCargoVehicleType => 'Transport turi';

  @override
  String get saCargoWeight => 'Og\'irligi, kg (ixtiyoriy)';

  @override
  String get saCargoWeightRange => '1 dan 20 000 kg gacha';

  @override
  String get saCart => 'Savat';

  @override
  String get saCartBarLabel => 'Savatga buyurtma';

  @override
  String saCartBarSemantics(int count, String total, String action) {
    return 'Savat: $count ta mahsulot, $total. $action';
  }

  @override
  String get saCartEmptyMessage =>
      'Ovqat yoki market mahsulotlarini qo\'shing va bu yerda ko\'rinadi.';

  @override
  String get saCartEmptyTitle => 'Savat bo\'sh';

  @override
  String get saCartNoExtraFees =>
      'Rasmiylashtirishda qo\'shimcha haq qo\'shilmaydi.';

  @override
  String saCartWithCount(int count) {
    return 'Savat, $count ta mahsulot';
  }

  @override
  String saCashLimitNote(String limit) {
    return 'Naqd to\'lov $limit so\'mgacha — bu buyurtma karta bilan to\'lanadi';
  }

  @override
  String saCheckoutBlockedNoCard(String limit) {
    return 'Naqd to\'lov $limit so\'mgacha, karta orqali to\'lov esa hozircha mavjud emas. Buyurtma berish uchun savatni kamaytiring.';
  }

  @override
  String get saCheckoutTitle => 'Rasmiylashtirish';

  @override
  String saCheckoutWithTotal(String total) {
    return 'Rasmiylashtirish · $total';
  }

  @override
  String saCheckoutWithTotalLabel(String total) {
    return 'Rasmiylashtirish, jami $total';
  }

  @override
  String get saChooseAddress => 'Manzilni tanlang';

  @override
  String get saChooseDeliveryAddress => 'Yetkazib berish manzilini tanlang';

  @override
  String get saChoosePaymentMethod => 'To\'lov usulini tanlang';

  @override
  String get saClose => 'Yopish';

  @override
  String get saClosed => 'Yopiq';

  @override
  String get saCompletedAt => 'Yakunlandi';

  @override
  String get saConfirmOrder => 'Buyurtmani tasdiqlash';

  @override
  String get saContactOperator => 'Operator bilan bog\'lanish';

  @override
  String get saContactSupport => 'Qo\'llab-quvvatlashga yozish';

  @override
  String get saCourierAtDoor => 'Kuryer eshik oldida';

  @override
  String saCourierAtDoorHint(int minutes) {
    return 'Kuryer $minutes daqiqa bepul kutadi, keyin kutish pullik.';
  }

  @override
  String get saCurrentAddress => 'Joriy manzil';

  @override
  String get saCurrentLocation => 'Joriy joylashuv';

  @override
  String saDealMinOrder(String amount) {
    return '$amount dan buyurtmada';
  }

  @override
  String saDealUntil(String date) {
    return '$date gacha';
  }

  @override
  String get saDealsTitle => 'Chegirmalar';

  @override
  String saDebtBanner(String amount) {
    return 'To\'lanmagan qarz: $amount. Yopish yo\'lini ko\'ring';
  }

  @override
  String saDebtCallSupport(String phone) {
    return 'Qo\'ng\'iroq: $phone';
  }

  @override
  String get saDebtClose => 'Yopish';

  @override
  String get saDebtContactHint =>
      'Hozircha ilovada karta bilan to\'lab bo\'lmaydi. Qo\'llab-quvvatlashga qo\'ng\'iroq qiling: naqd to\'lash yoki nizo bo\'lsa, xodim yordam beradi.';

  @override
  String get saDebtExplain =>
      'Qarz yopilmaguncha yangi buyurtma berib bo\'lmaydi.';

  @override
  String get saDebtFailed => 'Amalni bajarib bo\'lmadi. Qayta urinib ko\'ring.';

  @override
  String get saDebtLoadFailed => 'Qarz ma\'lumotini yuklab bo\'lmadi.';

  @override
  String get saDebtPaid => 'Qarz yopildi. Endi buyurtma berishingiz mumkin.';

  @override
  String get saDebtPayFromWallet => 'Hamyondan to\'lash';

  @override
  String get saDebtPaymentPending =>
      'To\'lov hali tasdiqlanmadi. Bir ozdan keyin hamyon ekranini tekshiring.';

  @override
  String get saDebtReasonDelivery => 'Rad etilgan yetkazish haqi';

  @override
  String get saDebtReasonIncident => 'Hodisa bo\'yicha jarima';

  @override
  String get saDebtReasonLateCancel => 'Kech bekor qilish jarimasi';

  @override
  String get saDebtReasonNoShow => 'Haydovchi kutdi, siz chiqmadingiz';

  @override
  String get saDebtReasonOther => 'Boshqa to\'lov';

  @override
  String get saDebtReasonRide => 'Safar: hamyonda mablag\' yetmadi';

  @override
  String get saDebtTitle => 'To\'lanmagan qarz';

  @override
  String saDebtTopUp(String amount) {
    return '$amount to\'lash';
  }

  @override
  String get saDebtTopUpHint => 'Pul hamyonga tushgach qarz o\'zi yopiladi.';

  @override
  String get saDefaultUserName => 'Foydalanuvchi';

  @override
  String get saDelivery => 'Yetkazib berish';

  @override
  String get saDeliveryAddress => 'Yetkazib berish manzili';

  @override
  String saDeliveryEta(int min, int max) {
    return '$min–$max daq';
  }

  @override
  String get saDeliveryFree => 'Bepul';

  @override
  String saDeliveryInfoLabel(String fee, String eta) {
    return 'Yetkazish $fee, $eta';
  }

  @override
  String get saDestination => 'Manzil';

  @override
  String get saDialogCancel => 'Bekor';

  @override
  String get saDiscountLine => 'Chegirma';

  @override
  String saDishesCount(int count) {
    return '$count ta taom';
  }

  @override
  String get saDistance => 'Masofa';

  @override
  String get saDuration => 'Davomiyligi';

  @override
  String get saEditProfile => 'Profilni tahrirlash';

  @override
  String get saErrorOccurred => 'Xatolik yuz berdi';

  @override
  String get saFaqCancelA =>
      'Faol buyurtma ekranida \"Bekor qilish\" tugmasini bosing va sababni tanlang. Haydovchi yetib kelgunga qadar bekor qilish bepul.';

  @override
  String get saFaqCancelQ => 'Buyurtmani qanday bekor qilaman?';

  @override
  String get saFaqComplaintA =>
      'Safar tugagach baho qo\'yish ekranida izoh qoldiring yoki operator bilan chatga safar raqamini yuboring. Har bir shikoyat ko\'rib chiqiladi.';

  @override
  String get saFaqComplaintQ => 'Haydovchi ustidan shikoyat';

  @override
  String get saFaqLostItemA =>
      'Buyurtmalar tarixidan safarni oching va haydovchiga qo\'ng\'iroq qiling. Javob bo\'lmasa, operator bilan chatga yozing — biz haydovchi bilan bog\'lanamiz.';

  @override
  String get saFaqLostItemQ => 'Mashinada narsa qoldirdim';

  @override
  String get saFaqPaymentA =>
      'Hamyon balansingizni tekshiring. Balans yetmasa safar qarz sifatida qayd etiladi va uni to\'lamaguningizcha yangi buyurtma bera olmaysiz. Naqd to\'lovni tanlab ham davom etishingiz mumkin.';

  @override
  String get saFaqPaymentQ => 'To\'lov o\'tmadi, nima qilaman?';

  @override
  String get saFaqTitle => 'Tez-tez beriladigan savollar';

  @override
  String get saFoodNoRestaurantsMessage =>
      'Hozircha ochiq restoran yo\'q. Birozdan keyin qayta urinib ko\'ring.';

  @override
  String get saFoodNoRestaurantsTitle => 'Restoran topilmadi';

  @override
  String get saFoodSubtitle => 'Angren · 20–40 daqiqa';

  @override
  String get saFoodTitle => 'Ovqat yetkazish';

  @override
  String saFreeDeliveryFrom(String amount) {
    return '$amount dan bepul yetkazish';
  }

  @override
  String get saFreeDeliveryReached => 'Yetkazish bepul!';

  @override
  String saFreeDeliveryRemaining(String amount) {
    return 'Bepul yetkazishgacha yana $amount';
  }

  @override
  String get saGoToCart => 'Savatga o\'tish';

  @override
  String get saGoToHome => 'Bosh sahifaga o\'tish';

  @override
  String get saHandoverCodeHint =>
      'Kuryer buyurtmani shu kodsiz topshira olmaydi. Kodni buyurtmani qo\'lingizga olganda ayting.';

  @override
  String get saHandoverCodeTitle => 'Kuryerga ayting';

  @override
  String get saHelpCenter => 'Yordam markazi';

  @override
  String get saInviteFriends => 'Do\'stlarni taklif qilish';

  @override
  String get saLoading => 'Yuklanmoqda';

  @override
  String get saLogout => 'Chiqish';

  @override
  String saLostItemDriverNote(String note) {
    return 'Haydovchi: $note';
  }

  @override
  String get saLostItemFound => 'Topdim';

  @override
  String get saLostItemFoundTitle => 'Buyum topildi';

  @override
  String get saLostItemNotFound => 'Topmadim';

  @override
  String saLostItemOperatorNote(String note) {
    return 'Operator: $note';
  }

  @override
  String get saLostItemWhereHint => 'Qayerda turibdi? (ixtiyoriy)';

  @override
  String get saLostItemsEmptyDriver =>
      'Yo\'lovchi safaringizda buyum qoldirsa, shu yerda ko\'rasiz.';

  @override
  String get saLostItemsEmptyPassenger =>
      'Safarda biror narsa qoldirsangiz, chek sahifasidan xabar bering.';

  @override
  String get saLostItemsEmptyTitle => 'Xabarlar yo\'q';

  @override
  String get saLostItemsTitle => 'Yo\'qolgan buyumlar';

  @override
  String get saMarket => 'Market';

  @override
  String get saMarketNoProductsMessage =>
      'Bu do\'konda hozircha mahsulot yo\'q.';

  @override
  String get saMarketNoProductsTitle => 'Mahsulot topilmadi';

  @override
  String get saMarketProducts => 'Mahsulotlar';

  @override
  String get saMarketSearchAllHint =>
      'Mahsulot qidirish — barcha do\'konlardan';

  @override
  String get saMarketSearchHint => 'Mahsulot qidirish…';

  @override
  String get saMarketStores => 'Do\'konlar';

  @override
  String get saMarketSubtitle => '15–25 daqiqa · Yaqin do\'kon';

  @override
  String get saMenu => 'Menyu';

  @override
  String get saMenuEmptyMessage => 'Bu restoran hozircha taom qo\'shmagan.';

  @override
  String get saMenuEmptyTitle => 'Menyu bo\'sh';

  @override
  String get saMenuOther => 'Boshqa';

  @override
  String get saNoStoreYet => 'Hozircha do\'kon yo\'q';

  @override
  String saNotificationUnreadLabel(String title) {
    return 'O\'qilmagan: $title';
  }

  @override
  String get saNotificationsEmpty => 'Hozircha bildirishnomalar yo\'q';

  @override
  String get saNotificationsMarkAllRead => 'Barchasini o\'qilgan deb belgilash';

  @override
  String get saNotificationsReadAction => 'O\'qildi';

  @override
  String get saNotificationsTitle => 'Bildirishnomalar';

  @override
  String get saOpen => 'Ochiq';

  @override
  String get saOpenTripReceipt => 'Safar chekini ochish';

  @override
  String get saOrderAccepted => 'Buyurtma qabul qilindi';

  @override
  String get saOrderCancelledToast => 'Buyurtma bekor qilindi';

  @override
  String saOrderDetailTitle(String number) {
    return 'Buyurtma #$number';
  }

  @override
  String get saOrderHistory => 'Buyurtmalar tarixi';

  @override
  String get saOrderItems => 'Tarkibi';

  @override
  String get saOrderNotSent => 'Buyurtma yuborilmadi';

  @override
  String saOrderNumber(String number) {
    return 'Buyurtma raqami: $number';
  }

  @override
  String get saOrderNumberLabel => 'Buyurtma raqami';

  @override
  String get saOrderPaidOnlineHint =>
      'To\'lov qabul qilindi. Holatni «Buyurtmalar» bo\'limida kuzating.';

  @override
  String get saOrderPayOnDeliveryHint =>
      'Yetkazib berishda to\'laysiz. Holatni «Buyurtmalar» bo\'limida kuzating.';

  @override
  String get saOrdersActive => 'Faol';

  @override
  String get saOrdersHistory => 'Tarix';

  @override
  String get saOrdersNoActiveMessage =>
      'Taksi chaqiring yoki ovqat buyurtma qiling — jonli buyurtma shu yerda kuzatiladi.';

  @override
  String get saOrdersNoActiveTitle => 'Faol buyurtma yo\'q';

  @override
  String get saOrdersNoHistoryMessage =>
      'Yakunlangan buyurtmalar shu yerda saqlanadi.';

  @override
  String get saOrdersNoHistoryTitle => 'Buyurtmalar tarixi yo\'q';

  @override
  String get saOrdersTitle => 'Buyurtmalar';

  @override
  String saOtherStoreBody(String store) {
    return 'Savatda boshqa do\'kon mahsulotlari bor. Bitta buyurtma faqat bitta do\'kondan bo\'ladi. Savatni tozalab, $store dan qo\'shamizmi?';
  }

  @override
  String get saOtherStoreConfirm => 'Tozalab qo\'shish';

  @override
  String get saOtherStoreTitle => 'Boshqa do\'kon';

  @override
  String get saParcelContinue => 'Manzilni tanlash';

  @override
  String get saParcelDeclaredValue => 'Posilka qiymati, so\'m';

  @override
  String get saParcelDeclaredValueHint => 'Masalan: 150000';

  @override
  String saParcelDeclaredValueRange(String max) {
    return '1 dan $max so\'mgacha bo\'lishi kerak';
  }

  @override
  String get saParcelDeclaredValueRequired => 'Posilka qiymatini kiriting';

  @override
  String get saParcelPinInfo =>
      'Haydovchi posilkani faqat PIN kod bilan topshiradi. Kodni buyurtma berganingizdan keyin ko\'rasiz — uni qabul qiluvchiga ayting.';

  @override
  String get saParcelProhibitedConfirm =>
      'Posilkada taqiqlangan narsa yo\'qligini tasdiqlayman';

  @override
  String get saParcelProhibitedRequired => 'Davom etish uchun tasdiqlang';

  @override
  String get saParcelProhibitedTitle => 'Yuborish taqiqlangan';

  @override
  String get saParcelRecipientName => 'Qabul qiluvchi ismi (ixtiyoriy)';

  @override
  String get saParcelRecipientPhone => 'Qabul qiluvchi telefoni';

  @override
  String get saParcelSize => 'O\'lchami';

  @override
  String get saParcelSizeLarge => 'Katta';

  @override
  String get saParcelSizeLargeHint => 'Bagajga sig\'adi';

  @override
  String get saParcelSizeMedium => 'O\'rta';

  @override
  String get saParcelSizeMediumHint => 'Sumka, quti';

  @override
  String get saParcelSizeSmall => 'Kichik';

  @override
  String get saParcelSizeSmallHint => 'Kalit, hujjat';

  @override
  String get saParcelSubtitle =>
      'Kalit, hujjat yoki buyumni shahar ichida yetkazamiz';

  @override
  String get saParcelTitle => 'Posilka yuborish';

  @override
  String get saParcelWhat => 'Nima yuboryapsiz?';

  @override
  String get saParcelWhatHint => 'Masalan: kalitlar, hujjatlar';

  @override
  String get saParcelWhatRequired => 'Nima yuborilayotganini yozing';

  @override
  String get saPaymentCard => 'Karta (Payme / Click)';

  @override
  String get saPaymentCash => 'Naqd pul';

  @override
  String get saPaymentIPaid => 'To\'ladim';

  @override
  String get saPaymentMethod => 'To\'lov usuli';

  @override
  String get saPaymentNotCompleted =>
      'To\'lov yakunlanmadi — buyurtma qabul qilindi, to\'lovni keyinroq amalga oshirishingiz mumkin';

  @override
  String saPaymentPageLoadFailed(String message) {
    return 'To\'lov sahifasini yuklab bo\'lmadi: $message';
  }

  @override
  String get saPaymentPendingHint =>
      'Karta to\'lovi tugallanmagan. Sotuvchi buyurtmani to\'lovdan keyin qabul qiladi; to\'lanmasa buyurtma avtomatik bekor qilinadi.';

  @override
  String get saPaymentPendingTitle => 'To\'lov kutilmoqda';

  @override
  String get saPaymentReceived => 'To\'lov qabul qilindi';

  @override
  String get saPaymentRetry => 'Karta bilan to\'lash';

  @override
  String saPaymentStartFailed(String message) {
    return 'To\'lovni boshlab bo\'lmadi: $message';
  }

  @override
  String saPaymentTitle(String provider) {
    return 'To\'lov — $provider';
  }

  @override
  String get saPaymentUntrustedPage =>
      'Bu to\'lov sahifasi tanish provayderga tegishli emas, shuning uchun ochilmadi. Qo\'llab-quvvatlash xizmatiga yozing.';

  @override
  String get saPickup => 'Olib ketish';

  @override
  String get saPopularRestaurants => 'Mashhur restoranlar';

  @override
  String saPriceWithDiscount(String now, String old) {
    return 'Chegirmali narx $now, eski narx $old';
  }

  @override
  String get saProductDeliveryLabel => 'YETKAZISH';

  @override
  String get saProductDeliveryValue => '15–25 daq';

  @override
  String get saProductDescription =>
      'Yangi va sifatli mahsulot, yaqin do\'kondan tez yetkazib beriladi.';

  @override
  String get saProductInStock => 'Mavjud';

  @override
  String get saProductOutOfStock => 'Tugagan';

  @override
  String get saProductRatingLabel => 'REYTING';

  @override
  String get saProductStockLabel => 'OMBOR';

  @override
  String saProductStoreUnit(String unit) {
    return 'Do\'kon · $unit';
  }

  @override
  String saProductsCount(int count) {
    return '$count ta mahsulot';
  }

  @override
  String get saProfileHelpBannerLabel =>
      'Yordam kerakmi? 24/7 qo\'llab-quvvatlash xizmati';

  @override
  String get saProfileNeedHelp => 'Yordam kerakmi?';

  @override
  String get saProfileRating => 'Reyting';

  @override
  String get saProfileSupport247 => '24/7 qo\'llab-quvvatlash xizmati';

  @override
  String get saProfileTrips => 'Safarlar';

  @override
  String get saProhibitedAlcohol => 'Alkogol';

  @override
  String get saProhibitedDocuments => 'Hujjatlar';

  @override
  String get saProhibitedDrugs => 'Giyohvand moddalar';

  @override
  String get saProhibitedLiveAnimals => 'Tirik hayvonlar';

  @override
  String get saProhibitedMedicine => 'Dori-darmon';

  @override
  String get saProhibitedMoney => 'Pul';

  @override
  String get saProhibitedWeapons => 'Qurol';

  @override
  String get saPromoActive => 'FAOL';

  @override
  String saPromoApplied(String code) {
    return '$code qo\'llandi';
  }

  @override
  String get saPromoApply => 'Qo\'llash';

  @override
  String get saPromoCodeCopied => 'Kod nusxalandi';

  @override
  String saPromoCodeLine(String code) {
    return 'Promokod $code';
  }

  @override
  String saPromoCopyLabel(String code) {
    return 'Promokodni nusxalash: $code';
  }

  @override
  String get saPromoDiscount => 'Promokod chegirmasi';

  @override
  String get saPromoEmpty => 'Avval promokodni kiriting';

  @override
  String get saPromoHint => 'Promokodni kiriting';

  @override
  String get saPromoInvalid => 'Promokod yaroqsiz';

  @override
  String saPromoMinOrder(String amount) {
    return 'Min. buyurtma: $amount';
  }

  @override
  String get saPromoNotApplicable => 'Bu promokod ushbu xizmatga tegishli emas';

  @override
  String get saPromoRemove => 'Olib tashlash';

  @override
  String get saPromoServerRecalc =>
      'Yakuniy chegirmani server buyurtma yaratilganda hisoblaydi';

  @override
  String get saPromoTitle => 'Promokod';

  @override
  String saPromoUntil(String date) {
    return '${date}gacha';
  }

  @override
  String get saPromosEmpty => 'Hozircha faol promokodlar yo\'q';

  @override
  String get saPromosTitle => 'Aksiyalar va promokodlar';

  @override
  String get saQtyDecrease => 'Miqdorni kamaytirish';

  @override
  String get saQtyIncrease => 'Miqdorni oshirish';

  @override
  String get saRefresh => 'Yangilash';

  @override
  String saRefundDoneLine(String amount) {
    return 'Kartangizga qaytarildi: $amount';
  }

  @override
  String saRefundDueLine(String amount) {
    return 'Kartangizga qaytariladi: $amount';
  }

  @override
  String get saReorderAction => 'Yana buyurtma qilish';

  @override
  String get saReorderLoading => 'Menyu tekshirilmoqda…';

  @override
  String get saReorderNothingAvailable =>
      'Bu buyurtmadagi mahsulotlar hozir mavjud emas';

  @override
  String saReorderPartial(int count) {
    return '$count ta mahsulot hozir yo\'q yoki kamroq — qolganlari savatga qo\'shildi';
  }

  @override
  String get saReorderReplaceConfirm => 'Almashtirish';

  @override
  String get saReorderReplaceMessage =>
      'Savatdagi joriy mahsulotlar o\'chiriladi va o\'rniga shu buyurtma qo\'yiladi.';

  @override
  String get saReorderReplaceTitle => 'Savat almashtirilsinmi?';

  @override
  String get saReorderUnavailable => 'Bu joy hozir buyurtma qabul qilmayapti';

  @override
  String get saRestaurantNotFound => 'Restoran topilmadi';

  @override
  String get saRestaurantsNotFound => 'Restoranlar topilmadi';

  @override
  String saReturnChargeExplain(int percent) {
    return 'Yetkazish haqi + qaytarish haqi (yetkazish haqining $percent%)';
  }

  @override
  String saReturnChargeLine(String amount) {
    return 'To\'lanadi: $amount';
  }

  @override
  String get saReturnedTitle => 'Buyurtma qaytarildi';

  @override
  String get saReturningHint =>
      'Kuryer buyurtmani topshira olmadi va uni sotuvchiga qaytarmoqda.';

  @override
  String get saReturningTitle => 'Buyurtma qaytarilmoqda';

  @override
  String get saSave => 'Saqlash';

  @override
  String get saSaveAddressAction => 'Saqlash';

  @override
  String get saSaveAddressHint => 'Nomi, masalan: Uy';

  @override
  String get saSaveAddressTitle => 'Manzilni saqlash';

  @override
  String get saSavedAddresses => 'Saqlangan manzillar';

  @override
  String get saSearch => 'Qidiruv';

  @override
  String get saSearchClear => 'Qidiruvni tozalash';

  @override
  String get saSearchEmptyMessage => 'Boshqa nom bilan qidirib ko\'ring.';

  @override
  String get saSearchEmptyTitle => 'Hech narsa topilmadi';

  @override
  String get saSearchHint => 'taom, doʻkon, mahsulot…';

  @override
  String saSearchMarketUnit(String unit) {
    return 'Market · $unit';
  }

  @override
  String get saSearchSectionProducts => 'MAHSULOTLAR';

  @override
  String get saSearchSectionRestaurants => 'RESTORANLAR';

  @override
  String get saSearchingDriver => 'Haydovchi qidirilmoqda';

  @override
  String get saSeeAll => 'Barchasi';

  @override
  String saSegChipLabel(String label, int count) {
    return '$label, $count ta';
  }

  @override
  String saSegChipLabelSelected(String label, int count) {
    return '$label, $count ta, tanlangan';
  }

  @override
  String get saSend => 'Yuborish';

  @override
  String get saSettingsPush => 'Push bildirishnomalar';

  @override
  String get saSettingsPushSyncFailed =>
      'Sozlama saqlandi, lekin serverga yuborilmadi';

  @override
  String get saSettingsSectionGeneral => 'UMUMIY';

  @override
  String get saSettingsSectionHelp => 'YORDAM';

  @override
  String get saSettingsTitle => 'Sozlamalar';

  @override
  String saSettingsVersion(String version) {
    return 'Angren Taxi · versiya $version';
  }

  @override
  String get saSom => 'so\'m';

  @override
  String get saStageAccepted => 'Qabul qilindi';

  @override
  String get saStageDelivered => 'Yetkazildi';

  @override
  String get saStageDriverEnRoute => 'Haydovchi yo\'lda';

  @override
  String get saStageInTrip => 'Safarda';

  @override
  String get saStageOnTheWay => 'Yo\'lda';

  @override
  String get saStagePacking => 'Yig\'ilmoqda';

  @override
  String get saStagePreparing => 'Tayyorlanmoqda';

  @override
  String saStageProgress(int total, int step, String stage) {
    return '$total bosqichdan $step: $stage';
  }

  @override
  String get saStageSearching => 'Qidirilmoqda';

  @override
  String get saStoreUnavailable => 'Bu do\'kon hozir buyurtma qabul qilmayapti';

  @override
  String get saSubmitting => 'Yuborilmoqda...';

  @override
  String get saSupportCall => 'Qo\'ng\'iroq';

  @override
  String saSupportCallSub(String phone) {
    return '$phone · bepul';
  }

  @override
  String get saSupportOperatorChat => 'Operator bilan chat';

  @override
  String get saSupportOperatorChatSub =>
      'Savolingizni yozing — operator javob beradi';

  @override
  String get saTabHome => 'Asosiy';

  @override
  String get saTabOrders => 'Buyurtma';

  @override
  String get saTabProfile => 'Profil';

  @override
  String get saTaxiWhereToLabel => 'Taksi. Qayerga borasiz?';

  @override
  String get saTelegramOpenFailed => 'Telegramni ochib bo\'lmadi';

  @override
  String get saTopUpAmountLabel => 'To\'ldirish summasi';

  @override
  String get saTopUpOnlineUnavailable =>
      'Onlayn to\'ldirish hali ishga tushmagan';

  @override
  String get saTopUpTitle => 'Hisobni to\'ldirish';

  @override
  String get saTopUpViaOperatorHint =>
      'Hozircha hamyonni operator orqali to\'ldirasiz: 1056 raqamiga qo\'ng\'iroq qiling yoki chatda yozing. Safarlarni naqd pul bilan ham to\'lash mumkin.';

  @override
  String get saTotal => 'Jami';

  @override
  String get saTrackCallCourier => 'Kuryerga qo\'ng\'iroq qilish';

  @override
  String get saTrackCancelled => 'Buyurtma bekor qilindi';

  @override
  String get saTrackCourier => 'Kuryerni xaritada kuzatish';

  @override
  String get saTrackDelivered => 'Buyurtma yetkazildi';

  @override
  String get saTrackOnTheWay => 'Kuryer yo\'lda';

  @override
  String get saTrackOpenMap => 'Kuryerni xaritada ko\'rish';

  @override
  String get saTrackSearching => 'Kuryer qidirilmoqda';

  @override
  String get saTrackTitle => 'Kuryer xaritada';

  @override
  String get saTrackWaitingLocation => 'Kuryer joylashuvi kutilmoqda…';

  @override
  String get saTrendingLoadFailed => 'Mahsulotlar yuklanmadi';

  @override
  String get saTrendingProducts => 'Trenddagi mahsulotlar';

  @override
  String get saTxnBonus => 'Bonus';

  @override
  String get saTxnCommission => 'Platforma komissiyasi';

  @override
  String get saTxnCredit => 'kirim';

  @override
  String get saTxnDebit => 'Yechim';

  @override
  String get saTxnDebitWord => 'chiqim';

  @override
  String saTxnPending(String when) {
    return '$when · kutilmoqda';
  }

  @override
  String get saTxnReferralBonus => 'Referal bonus';

  @override
  String saTxnSemantics(
      String title, String amount, String direction, String subtitle) {
    return '$title, $amount so\'m $direction, $subtitle';
  }

  @override
  String get saTxnTopUp => 'Hisob to\'ldirildi';

  @override
  String get saTxnTripEarning => 'Safar daromadi';

  @override
  String get saTxnTripPayment => 'Safar to\'lovi';

  @override
  String get saTxnWithdrawal => 'Pul yechish';

  @override
  String get saVendorDiscountLine => 'Restoran/do\'kon chegirmasi';

  @override
  String get saViewOrders => 'Buyurtmalarni koʻrish';

  @override
  String get saViewReceipt => 'Chekni ko\'rish';

  @override
  String get saWalletAllServices => 'Barcha xizmatlar';

  @override
  String get saWalletAndCards => 'Hamyon va kartalar';

  @override
  String saWalletBalanceLabel(String amount) {
    return 'Hamyon balansi $amount so\'m';
  }

  @override
  String get saWalletBalanceNotLoaded => 'Hamyon balansi hali yuklanmadi';

  @override
  String get saWalletBalanceTitle => 'Angren Taxi balans';

  @override
  String get saWalletCards => 'Kartalar';

  @override
  String get saWalletCardsManage => 'Kartalarni boshqarish';

  @override
  String get saWalletCardsNoneMessage =>
      'Bog\'lang — safar oxirida yo\'l haqi avtomatik yechiladi.';

  @override
  String get saWalletCardsNoneTitle => 'Karta bog\'lanmagan';

  @override
  String get saWalletCardsUnavailableMessage =>
      'Hozircha safarlarni naqd pul yoki hamyon balansi bilan to\'lang.';

  @override
  String get saWalletCardsUnavailableTitle =>
      'Karta bog\'lash hali mavjud emas';

  @override
  String get saWalletNoTxnsMessage =>
      'Birinchi safar yoki to\'ldirishdan keyin bu yerda ko\'rinadi.';

  @override
  String get saWalletNoTxnsTitle => 'Hozircha amallar yo\'q';

  @override
  String get saWalletOneWalletNote =>
      'Taksi, yuk, ovqat va market — bitta hamyon, bitta daftar.';

  @override
  String get saWalletRecentActivity => 'So\'nggi amallar';

  @override
  String get saWalletTitle => 'Hamyon';

  @override
  String get saWalletTopUp => 'To\'ldirish';

  @override
  String get saWalletTransfer => 'O\'tkazish';

  @override
  String get saWhereTo => 'Qayerga borasiz?';

  @override
  String get safetyCallFailed =>
      'Qo\'ng\'iroq qilib bo\'lmadi. Chat orqali yozing.';

  @override
  String get safetyShareCopied =>
      'Kuzatuv havolasi nusxalandi — yaqiningizga yuboring';

  @override
  String get safetyShareFailed =>
      'Havolani yaratib bo\'lmadi. Qayta urinib ko\'ring.';

  @override
  String safetyShareMessage(String url) {
    return 'Safarimni jonli kuzating (Angren Taxi): $url';
  }

  @override
  String get safetyShareTitle => 'Safarni ulashish';

  @override
  String get shAuthContinue => 'Davom etish';

  @override
  String get shAuthEnterPhone => 'Telefon raqamingizni kiriting';

  @override
  String get shAuthPhoneLabel => 'Telefon raqam';

  @override
  String get shAuthTerms =>
      'Davom etish orqali siz foydalanish shartlari va maxfiylik siyosatiga rozilik bildirasiz.';

  @override
  String get shBack => 'Orqaga';

  @override
  String get shCancel => 'Bekor qilish';

  @override
  String get shChatHint => 'Xabar yozing...';

  @override
  String get shConfirm => 'Tasdiqlash';

  @override
  String get shDeliveryAccepted => 'Qabul qilindi';

  @override
  String get shDeliveryDelivered => 'Yetkazildi';

  @override
  String get shDeliveryOnTheWay => 'Yo\'lda';

  @override
  String get shDeliveryPreparing => 'Tayyorlanmoqda';

  @override
  String get shDeliveryReturned => 'Qaytarildi';

  @override
  String get shDeliveryReturning => 'Qaytarilmoqda';

  @override
  String get shDriverFallbackName => 'Haydovchi';

  @override
  String get shErrorGeneric => 'Xatolik yuz berdi';

  @override
  String get shErrorNoInternet => 'Internet bilan muammo bor';

  @override
  String shErrorSemantics(String message) {
    return 'Xatolik: $message';
  }

  @override
  String get shErrorTimeout => 'Ulanish vaqti tugadi. Internetni tekshiring';

  @override
  String get shErrorUnknown => 'Noma\'lum xatolik yuz berdi';

  @override
  String get shFailReasonCustomerAbsent => 'Mijoz yo\'q';

  @override
  String get shFailReasonCustomerRefused => 'Mijoz rad etdi';

  @override
  String get shFailReasonUnreachable => 'Bog\'lanib bo\'lmadi';

  @override
  String get shFareBase => 'Asos';

  @override
  String shFareDistance(String km, String price) {
    return 'Masofa ($km km × $price)';
  }

  @override
  String get shFareMaxCap => 'Yuqori narx chegarasi';

  @override
  String get shFareMinAdjustment => 'Eng kam haq tuzatmasi';

  @override
  String get shFareOptionOther => 'Qo\'shimcha opsiya';

  @override
  String get shFareRounding => 'Yaxlitlash';

  @override
  String shFareSurge(String multiplier) {
    return 'Talab koeffitsienti (×$multiplier)';
  }

  @override
  String shFareTime(int minutes, String price) {
    return 'Vaqt ($minutes daq × $price)';
  }

  @override
  String shFareWaiting(int minutes) {
    return 'Kutish ($minutes daq)';
  }

  @override
  String get shFareWaitingFree => 'Kutish (0 daq — bepul vaqtdan oshmadi)';

  @override
  String shFareWaitingRate(int minutes, String price) {
    return 'Kutish ($minutes daq × $price)';
  }

  @override
  String get shLoading => 'Yuklanmoqda';

  @override
  String get shLostItemClosed => 'Yopildi';

  @override
  String get shLostItemFound => 'Topildi — operator bog\'lanadi';

  @override
  String get shLostItemNotFound => 'Mashinadan topilmadi';

  @override
  String get shLostItemOpen => 'Haydovchi tekshirmoqda';

  @override
  String get shLostItemReturned => 'Qaytarildi';

  @override
  String get shManeuverArrive => 'Manzilga yetib keldingiz';

  @override
  String shManeuverArriveIn(int meters) {
    return '$meters metrdan keyin manzilga yetib borasiz';
  }

  @override
  String get shManeuverContinue => 'Yo\'lda davom eting';

  @override
  String get shManeuverDepart => 'Yo\'lni boshlang';

  @override
  String shManeuverInDistance(int meters, String instruction) {
    return '$meters metrdan keyin $instruction';
  }

  @override
  String get shManeuverLeft => 'Chapga buriling';

  @override
  String get shManeuverRerouting =>
      'Marshrutdan chiqdingiz. Yo\'l qayta hisoblanmoqda.';

  @override
  String get shManeuverRight => 'O\'ngga buriling';

  @override
  String get shManeuverSharpLeft => 'Keskin chapga buriling';

  @override
  String get shManeuverSharpRight => 'Keskin o\'ngga buriling';

  @override
  String get shManeuverStraight => 'To\'g\'ri davom eting';

  @override
  String get shManeuverUturn => 'Orqaga qayting';

  @override
  String get shMapLoadFailed => 'Xarita yuklanmadi. Internetni tekshiring.';

  @override
  String get shMapZoomIn => 'Yaqinlashtirish';

  @override
  String get shMapZoomOut => 'Uzoqlashtirish';

  @override
  String get shMarketPacking => 'Do\'kon yig\'moqda';

  @override
  String shMeterAtLeast(String price) {
    return 'kamida $price';
  }

  @override
  String shMeterDistanceTime(String distance, int minutes) {
    return '$distance · $minutes daq';
  }

  @override
  String get shMeterFinalNote =>
      'Yakuniy narx safar tugaganda yo\'l bo\'yicha aniqlanadi';

  @override
  String get shMeterNoDestination => 'Manzil yo\'q — taksometr';

  @override
  String get shMeterTitle => 'Taksometr';

  @override
  String shNeedsAttentionSemantics(String label) {
    return '$label, e\'tibor talab qiladi';
  }

  @override
  String get shOrderStatusCompleted => 'Yakunlandi';

  @override
  String get shOrderStatusDriverArrived => 'Haydovchi yetib keldi';

  @override
  String get shOrderStatusDriverAssigned => 'Haydovchi tayinlandi';

  @override
  String get shOrderStatusDriverEnRoute => 'Haydovchi kelmoqda';

  @override
  String get shOrderStatusInProgress => 'Sayohat davom etmoqda';

  @override
  String get shOrderStatusScheduled => 'Rejalashtirilgan';

  @override
  String get shOrderStatusSearching => 'Haydovchi izlanmoqda';

  @override
  String get shOtpEnterSixDigits => '6 ta raqamli kodni kiriting';

  @override
  String get shOtpHeading => 'SMS kod kiriting';

  @override
  String get shOtpResend => 'Kodni qayta yuborish';

  @override
  String shOtpResendIn(int seconds) {
    return 'Qayta yuborish: $seconds s';
  }

  @override
  String get shOtpSentPrefix => 'Kod ';

  @override
  String get shOtpSentSuffix => ' raqamiga yuborildi';

  @override
  String get shOtpTitle => 'Tasdiqlash';

  @override
  String get shPanelCollapse => 'Panelni yig\'ish';

  @override
  String get shPanelExpand => 'Panelni ochish';

  @override
  String get shPayMethodCard => 'Karta';

  @override
  String get shPayMethodCash => 'Naqd pul';

  @override
  String get shPayMethodWallet => 'Hamyon';

  @override
  String get shPayStatusFailed => 'Amalga oshmadi';

  @override
  String get shPayStatusPaid => 'To\'landi';

  @override
  String get shPayStatusRefunded => 'Qaytarildi';

  @override
  String get shPushChannelOrders => 'Buyurtmalar';

  @override
  String get shPushChannelOrdersDescription =>
      'Buyurtma holati, haydovchi va kuryer xabarlari';

  @override
  String shReceiptDate(String date) {
    return 'Sana: $date';
  }

  @override
  String shReceiptDiscount(String promo, String amount) {
    return 'Chegirma$promo: −$amount';
  }

  @override
  String shReceiptDistance(String distance) {
    return 'Masofa: $distance';
  }

  @override
  String shReceiptDriver(String driver) {
    return 'Haydovchi: $driver';
  }

  @override
  String shReceiptDropoff(String address) {
    return 'Tushish: $address';
  }

  @override
  String shReceiptDuration(String duration) {
    return 'Davomiyligi: $duration';
  }

  @override
  String shReceiptGrandTotal(String amount) {
    return 'Yakuniy: $amount';
  }

  @override
  String get shReceiptHeader => 'Angren Taxi — safar cheki';

  @override
  String get shReceiptMeteredDropoff => 'Taksometr bo\'yicha (manzilsiz)';

  @override
  String get shReceiptNoFareBreakdown => 'Narx tarkibi saqlanmagan.';

  @override
  String get shReceiptNotSaved => 'saqlanmagan';

  @override
  String shReceiptOrder(String number) {
    return 'Buyurtma: $number';
  }

  @override
  String shReceiptPayment(String payment) {
    return 'To\'lov: $payment';
  }

  @override
  String shReceiptPickup(String address) {
    return 'Olib ketish: $address';
  }

  @override
  String shReceiptService(String service) {
    return 'Xizmat: $service';
  }

  @override
  String shReceiptStop(int index, String address) {
    return 'To\'xtash $index: $address';
  }

  @override
  String shReceiptTariff(String tariff) {
    return 'Tarif: $tariff';
  }

  @override
  String shReceiptTip(String amount) {
    return 'Chaqim: +$amount';
  }

  @override
  String shReceiptTotal(String amount) {
    return 'Jami: $amount';
  }

  @override
  String shReceiptUnpaid(String amount) {
    return 'To\'lanmagan qoldiq: $amount';
  }

  @override
  String get shReconnecting => 'Aloqa yo\'q — qayta ulanmoqda…';

  @override
  String get shRetry => 'Qayta urinish';

  @override
  String shRouteFromSemantics(String address) {
    return 'Qayerdan: $address';
  }

  @override
  String get shRouteSwap => 'Manzillarni almashtirish';

  @override
  String shRouteToSemantics(String address) {
    return 'Qayerga: $address';
  }

  @override
  String shRouteToWithDistanceSemantics(String address, String distance) {
    return 'Qayerga: $address, $distance';
  }

  @override
  String get shSend => 'Yuborish';

  @override
  String get shServiceCargo => 'Yuk tashish';

  @override
  String get shServiceCargoShort => 'Yuk';

  @override
  String get shServiceFood => 'Ovqat yetkazish';

  @override
  String get shServiceFoodShort => 'Ovqat';

  @override
  String get shServiceIntercityShort => 'Shaharlararo';

  @override
  String get shServiceMarket => 'Do\'kon yetkazish';

  @override
  String get shServiceMarketShort => 'Market';

  @override
  String get shServiceParcelShort => 'Posilka';

  @override
  String get shServiceTaxi => 'Taksi';

  @override
  String get shStatusCancelled => 'Bekor qilindi';

  @override
  String get shStatusPending => 'Kutilmoqda';

  @override
  String shStatusSemantics(String status) {
    return 'Holat: $status';
  }

  @override
  String get shSupportChatEmpty =>
      'Xabar yozing — operatorlarimiz 24/7 yordam berishga tayyor';

  @override
  String get shSupportChatTitle => 'Operator bilan chat';

  @override
  String get shTripChatEmpty => 'Hali xabar yo\'q. Birinchi bo\'lib yozing!';

  @override
  String get shTripChatTitle => 'Suhbat';

  @override
  String get shTripOptionAirConditioner => 'Konditsioner';

  @override
  String get shTripOptionBigLuggage => 'Katta bagaj';

  @override
  String get shTripOptionChildSeat => 'Bola o\'rindig\'i';

  @override
  String get shTripOptionPet => 'Hayvon bilan';

  @override
  String get shTxBonus => 'Bonus';

  @override
  String get shTxTopUp => 'Hisobni to\'ldirish';

  @override
  String get shTxTrip => 'Sayohat';

  @override
  String get shTxWithdrawal => 'Pul yechish';

  @override
  String get shUpdateAction => 'Yangilash';

  @override
  String get shUpdateAvailable => 'Ilovaning yangi versiyasi chiqdi';

  @override
  String get shUpdateRequiredBody =>
      'Bu versiya endi ishlamaydi. Davom etish uchun yangi versiyani o\'rnating.';

  @override
  String get shUpdateRequiredTitle => 'Ilovani yangilang';

  @override
  String get shValDigitsOnly => 'Faqat raqamlar kiriting';

  @override
  String shValFieldRequired(String field) {
    return '$field bo\'sh bo\'lmasligi kerak';
  }

  @override
  String get shValNameRequired => 'Ismni kiriting';

  @override
  String get shValNameTooShort =>
      'Ism kamida 2 ta harfdan iborat bo\'lishi kerak';

  @override
  String get shValOtpLength => 'Kod 6 raqamdan iborat bo\'lishi kerak';

  @override
  String get shValOtpRequired => 'Kodni kiriting';

  @override
  String get shValPhoneInvalid => 'Telefon raqami noto\'g\'ri (+998XXXXXXXXX)';

  @override
  String get shValPhoneRequired => 'Telefon raqamini kiriting';

  @override
  String get shValThisFieldRequired => 'Bu maydon bo\'sh bo\'lmasligi kerak';

  @override
  String shVerifDaysLeft(int days) {
    return '$days kun qoldi';
  }

  @override
  String shVerifDaysOverdue(int days) {
    return '$days kun kechikkan';
  }

  @override
  String get shVerifDueSoon => 'Muddati tugayapti';

  @override
  String get shVerifExpiresToday => 'Bugun tugaydi';

  @override
  String get shVerifMissing => 'Yuklanmagan';

  @override
  String get shVerifOk => 'Yaroqli';

  @override
  String get shVerifOverdue => 'Muddati o\'tgan';

  @override
  String get shVerifPendingReview => 'Tekshirilmoqda';

  @override
  String get shVerifRejected => 'Rad etilgan';

  @override
  String get shVerifUnknown => 'E\'tibor talab qiladi';

  @override
  String get shfActive => 'Smena faol';

  @override
  String get shfAlreadyActive => 'Sizda allaqachon faol smena bor';

  @override
  String get shfBought => 'Smena faollashtirildi';

  @override
  String shfBuy(String price) {
    return 'Smena olish — $price';
  }

  @override
  String get shfCancel => 'Bekor qilish';

  @override
  String shfComparison(int days, String commission, String passCost) {
    return 'So\'nggi $days kunda komissiyaga $commission to\'ladingiz, smena bilan $passCost bo\'lardi.';
  }

  @override
  String shfComparisonNoTrips(int days) {
    return 'So\'nggi $days kunda safar bo\'lmadi — taqqoslash uchun ma\'lumot yo\'q.';
  }

  @override
  String get shfConfirm => 'Sotib olish';

  @override
  String shfConfirmBody(String price, int hours, String services) {
    return 'Hamyoningizdan $price yechiladi. $hours soat davomida «$services» safarlaridan komissiya olinmaydi. 1% soliq odatdagidek ushlanadi.';
  }

  @override
  String get shfConfirmTitle => 'Smena sotib olinsinmi?';

  @override
  String shfHoursMinutes(int hours, int minutes) {
    return '$hours soat $minutes daqiqa';
  }

  @override
  String shfMinutes(int minutes) {
    return '$minutes daqiqa';
  }

  @override
  String shfRemaining(String time) {
    return '$time qoldi';
  }

  @override
  String shfSubtitle(int hours) {
    return '$hours soat komissiyasiz ishlang';
  }

  @override
  String get shfTitle => 'Smena';

  @override
  String shfVerdictCommission(String amount) {
    return 'Komissiya $amount arzonroq tushdi';
  }

  @override
  String get shfVerdictEqual => 'Ikkalasi bir xil';

  @override
  String shfVerdictShift(String amount) {
    return 'Smena $amount tejardi';
  }

  @override
  String wdrAmountExceedsAvailable(String amount) {
    return 'Hozir ko\'pi bilan $amount yechish mumkin';
  }

  @override
  String wdrAvailable(String amount) {
    return 'Yechish mumkin: $amount';
  }

  @override
  String wdrBonusNote(String amount) {
    return 'Bonus $amount — komissiya va smenaga sarflanadi, yechib bo\'lmaydi';
  }

  @override
  String wdrHoldNote(String amount, String days) {
    return 'Karta orqali to\'ldirilgan $amount $days kundan keyin yechish mumkin';
  }

  @override
  String get wdrNothingAvailable => 'Hozircha yechib olinadigan mablag\' yo\'q';

  @override
  String get wltAmount => 'Summa';

  @override
  String get wltAmountHint => 'Summani kiriting';

  @override
  String wltAmountRange(String min, String max) {
    return '$min dan $max gacha';
  }

  @override
  String wltCallFailed(String phone) {
    return 'Qo\'ng\'iroq qilib bo\'lmadi. Raqam: $phone';
  }

  @override
  String wltCallOperator(String phone) {
    return 'Operatorga qo\'ng\'iroq: $phone';
  }

  @override
  String get wltContinuePending => 'To\'lovni davom ettirish';

  @override
  String get wltCurrentBalance => 'Joriy balans';

  @override
  String get wltDisabledBody =>
      'Ilovadan to\'ldirish hozircha yoqilmagan. Operatorga qo\'ng\'iroq qiling — u hamyoningizni to\'ldiradi.';

  @override
  String get wltDisabledTitle => 'Operator orqali to\'ldirish';

  @override
  String get wltDone => 'Tayyor';

  @override
  String get wltFailedBody =>
      'Pul yechilmadi. Qayta urinib ko\'ring yoki boshqa usulni tanlang.';

  @override
  String get wltFailedTitle => 'To\'lov o\'tmadi';

  @override
  String get wltHistory => 'To\'ldirishlar tarixi';

  @override
  String get wltHistoryEmpty => 'Hali to\'ldirish bo\'lmagan';

  @override
  String wltNewBalance(String balance) {
    return 'Yangi balans: $balance';
  }

  @override
  String get wltNoSupportPhone =>
      'Operator raqami topilmadi — qo\'llab-quvvatlash chatiga yozing.';

  @override
  String get wltOpenCheckoutAgain => 'To\'lov sahifasini qayta ochish';

  @override
  String wltPay(String amount) {
    return '$amount to\'lash';
  }

  @override
  String get wltProvider => 'To\'lov usuli';

  @override
  String get wltRefundClawbackFallback =>
      'Mijozga karta to\'lovi qaytarildi — shu buyurtma bo\'yicha ulushingiz hamyondan yechildi.';

  @override
  String get wltReminderFallback =>
      'Restoran va do\'kon bilan hisob-kitob hamyon orqali bo\'ladi — hamyoningizni to\'ldiring.';

  @override
  String get wltShowPending => 'Ochiq to\'lovlarni ko\'rish';

  @override
  String get wltStatusCancelled => 'Bekor qilindi';

  @override
  String get wltStatusExpired => 'Muddati o\'tdi';

  @override
  String get wltStatusFailed => 'O\'tmadi';

  @override
  String get wltStatusPaid => 'To\'landi';

  @override
  String get wltStatusPending => 'Kutilmoqda';

  @override
  String get wltStillPending =>
      'Hali tasdiqlanmadi. Pul yechilgan bo\'lsa, u avtomatik tushadi — tarixda kuzating.';

  @override
  String wltSuccessBody(String amount) {
    return '$amount hamyoningizga tushdi';
  }

  @override
  String get wltSuccessTitle => 'Hamyon to\'ldirildi';

  @override
  String wltTooManyPending(String count) {
    return 'Sizda $count ta tugallanmagan to\'lov bor. Avval ularni yakunlang yoki bekor bo\'lishini kuting.';
  }

  @override
  String get wltTooManyPendingNoCount =>
      'Sizda tugallanmagan to\'lovlar ko\'p. Avval ularni yakunlang yoki bekor bo\'lishini kuting.';

  @override
  String get wltTopUpShort => 'To\'ldirish';

  @override
  String get wltTopUpTitle => 'Hamyonni to\'ldirish';

  @override
  String get wltTryAgain => 'Qayta urinish';

  @override
  String wltUpdGeneric(String amount) {
    return 'Hamyon yangilandi: $amount';
  }

  @override
  String wltUpdManual(String amount) {
    return 'Operator hamyonni tuzatdi: $amount';
  }

  @override
  String wltUpdRefundClawback(String amount) {
    return 'To\'lov mijozga qaytarildi — ulush hamyondan yechildi: $amount';
  }

  @override
  String wltUpdShiftRefund(String amount) {
    return 'Smena puli qaytarildi: $amount';
  }

  @override
  String wltUpdTopup(String amount) {
    return 'Hamyon to\'ldirildi: $amount';
  }

  @override
  String wltUpdTopupReversal(String amount) {
    return 'To\'ldirish bekor qilindi: $amount';
  }

  @override
  String wltUpdVendorReversal(String amount) {
    return 'Do\'konga o\'tkazma qaytarildi: $amount';
  }

  @override
  String get wltValAmountEmpty => 'Summani kiriting';

  @override
  String get wltValAmountInvalid => 'Faqat raqam kiriting';

  @override
  String wltValAmountMax(String max) {
    return 'Eng ko\'p summa — $max';
  }

  @override
  String wltValAmountMin(String min) {
    return 'Eng kam summa — $min';
  }

  @override
  String get wltVendorInsufficientBody =>
      'Naqd buyurtmada tovar puli do\'konga hamyoningizdan o\'tkaziladi. Hamyonni to\'ldirib, qayta qabul qiling.';

  @override
  String get wltVendorInsufficientTitle => 'Hamyonda mablag\' yetarli emas';

  @override
  String get wltWaitingBody =>
      'To\'lov tizimi tasdiqlashi bilan pul hamyonga tushadi. Odatda bir necha soniya.';

  @override
  String get wltWaitingTitle => 'To\'lov tasdiqlanishi kutilmoqda';
}
