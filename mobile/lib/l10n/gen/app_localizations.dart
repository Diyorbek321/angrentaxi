import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ru'),
    Locale('uz')
  ];

  /// No description provided for @accDeleteBlockedTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hozir o\'chirib bo\'lmaydi'**
  String get accDeleteBlockedTitle;

  /// No description provided for @accDeleteBody.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqamingiz, ismingiz va kirish ma\'lumotlari o\'chiriladi, barcha qurilmalarda tizimdan chiqasiz. Buni qaytarib bo\'lmaydi. Safar va to\'lov yozuvlari qonun bo\'yicha shaxssiz holda saqlanadi.'**
  String get accDeleteBody;

  /// No description provided for @accDeleteButton.
  ///
  /// In uz, this message translates to:
  /// **'Hisobni o\'chirish'**
  String get accDeleteButton;

  /// No description provided for @accDeleteConfirm.
  ///
  /// In uz, this message translates to:
  /// **'O\'chirish'**
  String get accDeleteConfirm;

  /// No description provided for @accDeleteOk.
  ///
  /// In uz, this message translates to:
  /// **'Tushunarli'**
  String get accDeleteOk;

  /// No description provided for @accDeleteTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hisobni o\'chirasizmi?'**
  String get accDeleteTitle;

  /// No description provided for @accDeleted.
  ///
  /// In uz, this message translates to:
  /// **'Hisobingiz o\'chirildi'**
  String get accDeleted;

  /// No description provided for @accPrivacyPolicy.
  ///
  /// In uz, this message translates to:
  /// **'Maxfiylik siyosati'**
  String get accPrivacyPolicy;

  /// No description provided for @addCardCodeInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Kodni kiriting'**
  String get addCardCodeInvalid;

  /// No description provided for @addCardCodeLabel.
  ///
  /// In uz, this message translates to:
  /// **'SMS kod'**
  String get addCardCodeLabel;

  /// No description provided for @addCardCodeSentTo.
  ///
  /// In uz, this message translates to:
  /// **'Kod {phone} raqamiga yuborildi'**
  String addCardCodeSentTo(String phone);

  /// No description provided for @addCardCodeTitle.
  ///
  /// In uz, this message translates to:
  /// **'SMS kodni kiriting'**
  String get addCardCodeTitle;

  /// No description provided for @addCardConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlash'**
  String get addCardConfirm;

  /// No description provided for @addCardContinue.
  ///
  /// In uz, this message translates to:
  /// **'Davom etish'**
  String get addCardContinue;

  /// No description provided for @addCardExpiryInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Muddatni OO/YY ko\'rinishida kiriting'**
  String get addCardExpiryInvalid;

  /// No description provided for @addCardExpiryLabel.
  ///
  /// In uz, this message translates to:
  /// **'Amal qilish muddati (OO/YY)'**
  String get addCardExpiryLabel;

  /// No description provided for @addCardNumberInvalid.
  ///
  /// In uz, this message translates to:
  /// **'16 xonali karta raqamini kiriting'**
  String get addCardNumberInvalid;

  /// No description provided for @addCardNumberLabel.
  ///
  /// In uz, this message translates to:
  /// **'Karta raqami'**
  String get addCardNumberLabel;

  /// No description provided for @addCardResend.
  ///
  /// In uz, this message translates to:
  /// **'Kodni qayta yuborish'**
  String get addCardResend;

  /// No description provided for @addCardResendIn.
  ///
  /// In uz, this message translates to:
  /// **'Qayta yuborish: {seconds} s'**
  String addCardResendIn(int seconds);

  /// No description provided for @addCardSecureNote.
  ///
  /// In uz, this message translates to:
  /// **'Karta ma\'lumotlari to\'g\'ridan-to\'g\'ri Payme\'ga yuboriladi. Angren Taxi karta raqamini saqlamaydi.'**
  String get addCardSecureNote;

  /// No description provided for @addCardSuccess.
  ///
  /// In uz, this message translates to:
  /// **'Karta qo\'shildi'**
  String get addCardSuccess;

  /// No description provided for @addCardTitle.
  ///
  /// In uz, this message translates to:
  /// **'Karta qo\'shish'**
  String get addCardTitle;

  /// No description provided for @appLanguage.
  ///
  /// In uz, this message translates to:
  /// **'Ilova tili'**
  String get appLanguage;

  /// No description provided for @authWrongAppDriver.
  ///
  /// In uz, this message translates to:
  /// **'Bu raqam haydovchi sifatida ro\'yxatdan o\'tgan. Haydovchi ilovasidan foydalaning yoki yo\'lovchi sifatida boshqa raqam bilan kiring.'**
  String get authWrongAppDriver;

  /// No description provided for @authWrongAppStaff.
  ///
  /// In uz, this message translates to:
  /// **'Bu raqam xodim hisobi — haydovchi ilovasida ishlamaydi. Boshqaruv panelidan yoki yo\'lovchi ilovasidan foydalaning.'**
  String get authWrongAppStaff;

  /// No description provided for @cardsActionFailed.
  ///
  /// In uz, this message translates to:
  /// **'Bajarib bo\'lmadi: {reason}'**
  String cardsActionFailed(String reason);

  /// No description provided for @cardsAdd.
  ///
  /// In uz, this message translates to:
  /// **'Karta qo\'shish'**
  String get cardsAdd;

  /// No description provided for @cardsAutoChargeNote.
  ///
  /// In uz, this message translates to:
  /// **'Karta bilan safarlarda yo\'l haqi asosiy kartadan avtomatik yechiladi.'**
  String get cardsAutoChargeNote;

  /// No description provided for @cardsCancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get cardsCancel;

  /// No description provided for @cardsDefaultBadge.
  ///
  /// In uz, this message translates to:
  /// **'Asosiy'**
  String get cardsDefaultBadge;

  /// No description provided for @cardsEmptyMessage.
  ///
  /// In uz, this message translates to:
  /// **'Kartani bir marta bog\'lang — safar tugaganda yo\'l haqi o\'zi yechiladi.'**
  String get cardsEmptyMessage;

  /// No description provided for @cardsEmptyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hali karta yo\'q'**
  String get cardsEmptyTitle;

  /// No description provided for @cardsErrInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Karta tasdiqlanmadi. Qaytadan urinib ko\'ring.'**
  String get cardsErrInvalid;

  /// No description provided for @cardsErrLimit.
  ///
  /// In uz, this message translates to:
  /// **'Ko\'pi bilan {max} ta karta bog\'lash mumkin.'**
  String cardsErrLimit(int max);

  /// No description provided for @cardsErrUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'Karta bog\'lash hozircha mavjud emas.'**
  String get cardsErrUnavailable;

  /// No description provided for @cardsLoadFailed.
  ///
  /// In uz, this message translates to:
  /// **'Kartalarni yuklab bo\'lmadi'**
  String get cardsLoadFailed;

  /// No description provided for @cardsMakeDefault.
  ///
  /// In uz, this message translates to:
  /// **'Asosiy qilish'**
  String get cardsMakeDefault;

  /// No description provided for @cardsRemove.
  ///
  /// In uz, this message translates to:
  /// **'O\'chirish'**
  String get cardsRemove;

  /// No description provided for @cardsRemoveConfirmMessage.
  ///
  /// In uz, this message translates to:
  /// **'{card} endi to\'lov uchun ishlatilmaydi.'**
  String cardsRemoveConfirmMessage(String card);

  /// No description provided for @cardsRemoveConfirmTitle.
  ///
  /// In uz, this message translates to:
  /// **'Kartani o\'chirasizmi?'**
  String get cardsRemoveConfirmTitle;

  /// No description provided for @cardsRetry.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get cardsRetry;

  /// No description provided for @cardsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Mening kartalarim'**
  String get cardsTitle;

  /// No description provided for @commonCancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get commonCancel;

  /// No description provided for @commonDone.
  ///
  /// In uz, this message translates to:
  /// **'Tayyor'**
  String get commonDone;

  /// No description provided for @commonErrorTitle.
  ///
  /// In uz, this message translates to:
  /// **'Xatolik yuz berdi'**
  String get commonErrorTitle;

  /// No description provided for @commonRetry.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get commonRetry;

  /// No description provided for @commonSave.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get commonSave;

  /// No description provided for @commonSend.
  ///
  /// In uz, this message translates to:
  /// **'Yuborish'**
  String get commonSend;

  /// No description provided for @courierApplicationIntro.
  ///
  /// In uz, this message translates to:
  /// **'{phone} raqami bilan kuryer sifatida ariza bering. Admin tasdiqlagach buyurtmalar kela boshlaydi.'**
  String courierApplicationIntro(String phone);

  /// No description provided for @courierApplicationTitle.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer bo\'lish'**
  String get courierApplicationTitle;

  /// No description provided for @courierBicycleDocsInfo.
  ///
  /// In uz, this message translates to:
  /// **'Guvohnoma kerak emas: pasport, selfi va velosipedning bitta rasmi yetarli.'**
  String get courierBicycleDocsInfo;

  /// No description provided for @courierBirthDate.
  ///
  /// In uz, this message translates to:
  /// **'Tug\'ilgan sana'**
  String get courierBirthDate;

  /// No description provided for @courierBirthDateHint.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer kamida 18 yoshda bo\'lishi kerak'**
  String get courierBirthDateHint;

  /// No description provided for @courierBirthDatePick.
  ///
  /// In uz, this message translates to:
  /// **'Sanani tanlang'**
  String get courierBirthDatePick;

  /// No description provided for @courierBirthDateRequired.
  ///
  /// In uz, this message translates to:
  /// **'Tug\'ilgan sanangizni tanlang'**
  String get courierBirthDateRequired;

  /// No description provided for @courierChooseTransport.
  ///
  /// In uz, this message translates to:
  /// **'Nimada yetkazasiz?'**
  String get courierChooseTransport;

  /// No description provided for @courierFootDocsInfo.
  ///
  /// In uz, this message translates to:
  /// **'Transport hujjati kerak emas: pasport va selfi yetarli.'**
  String get courierFootDocsInfo;

  /// No description provided for @courierMotoModel.
  ///
  /// In uz, this message translates to:
  /// **'Moped / mototsikl modeli'**
  String get courierMotoModel;

  /// No description provided for @courierMotoModelHint.
  ///
  /// In uz, this message translates to:
  /// **'Masalan: Honda Dio'**
  String get courierMotoModelHint;

  /// No description provided for @courierTooYoung.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer bo\'lish uchun kamida 18 yoshda bo\'lishingiz kerak'**
  String get courierTooYoung;

  /// No description provided for @courierTransportBicycle.
  ///
  /// In uz, this message translates to:
  /// **'Velosiped'**
  String get courierTransportBicycle;

  /// No description provided for @courierTransportBicycleHint.
  ///
  /// In uz, this message translates to:
  /// **'Elektrovelosiped ham, ~5 km'**
  String get courierTransportBicycleHint;

  /// No description provided for @courierTransportCar.
  ///
  /// In uz, this message translates to:
  /// **'Mashina'**
  String get courierTransportCar;

  /// No description provided for @courierTransportCarHint.
  ///
  /// In uz, this message translates to:
  /// **'Masofa cheklovi yo\'q'**
  String get courierTransportCarHint;

  /// No description provided for @courierTransportFoot.
  ///
  /// In uz, this message translates to:
  /// **'Piyoda'**
  String get courierTransportFoot;

  /// No description provided for @courierTransportFootHint.
  ///
  /// In uz, this message translates to:
  /// **'Yaqin manzillar, ~2 km'**
  String get courierTransportFootHint;

  /// No description provided for @courierTransportMoto.
  ///
  /// In uz, this message translates to:
  /// **'Moped / moto'**
  String get courierTransportMoto;

  /// No description provided for @courierTransportMotoHint.
  ///
  /// In uz, this message translates to:
  /// **'~12 km, guvohnoma kerak'**
  String get courierTransportMotoHint;

  /// No description provided for @drvAbout.
  ///
  /// In uz, this message translates to:
  /// **'Dastur haqida'**
  String get drvAbout;

  /// No description provided for @drvAccept.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qilish'**
  String get drvAccept;

  /// No description provided for @drvAcceptFailed.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani qabul qilib bo\'lmadi'**
  String get drvAcceptFailed;

  /// No description provided for @drvAcceptedOrders.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qilinadigan buyurtmalar'**
  String get drvAcceptedOrders;

  /// No description provided for @drvAmenitiesIntro.
  ///
  /// In uz, this message translates to:
  /// **'Mashinangizda bor narsalarni belgilang — yo\'lovchi shularni so\'rasa, buyurtma sizga keladi.'**
  String get drvAmenitiesIntro;

  /// No description provided for @drvAmenitiesTitle.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'shimcha imkoniyatlar'**
  String get drvAmenitiesTitle;

  /// No description provided for @drvAmenitiesWarning.
  ///
  /// In uz, this message translates to:
  /// **'Mashinada yo\'q narsani belgilamang: yo\'lovchi bola o\'rindig\'i kutib chiqadi va safarni bekor qiladi.'**
  String get drvAmenitiesWarning;

  /// No description provided for @drvAmount.
  ///
  /// In uz, this message translates to:
  /// **'Summa'**
  String get drvAmount;

  /// No description provided for @drvAmountExceedsWallet.
  ///
  /// In uz, this message translates to:
  /// **'Summa hamyondan oshib ketdi. Hamyon: {balance}'**
  String drvAmountExceedsWallet(String balance);

  /// No description provided for @drvAmountHint.
  ///
  /// In uz, this message translates to:
  /// **'Masalan: 60000'**
  String get drvAmountHint;

  /// No description provided for @drvAppName.
  ///
  /// In uz, this message translates to:
  /// **'Angren Taxi - Haydovchi'**
  String get drvAppName;

  /// No description provided for @drvApplicationIntro.
  ///
  /// In uz, this message translates to:
  /// **'{phone} raqami hali haydovchi sifatida ro\'yxatdan o\'tmagan. Mashina ma\'lumotlarini kiriting — admin tasdiqlagach onlayn bo\'la olasiz.'**
  String drvApplicationIntro(String phone);

  /// No description provided for @drvApplicationPending.
  ///
  /// In uz, this message translates to:
  /// **'Ariza ko\'rib chiqilmoqda'**
  String get drvApplicationPending;

  /// No description provided for @drvApplicationPendingBody.
  ///
  /// In uz, this message translates to:
  /// **'Sizning haydovchilik arizangiz admin tomonidan tasdiqlanishini kutmoqda. Tasdiqlangach shu yerdan avtomatik davom etasiz.'**
  String get drvApplicationPendingBody;

  /// No description provided for @drvApplicationRoleWarning.
  ///
  /// In uz, this message translates to:
  /// **'Diqqat: ariza yuborilgach bu raqam haydovchi hisobiga aylanadi va u bilan yo\'lovchi ilovasida taksi, ovqat yoki market buyurtma qila olmaysiz. Yo\'lovchi sifatida foydalanish uchun boshqa raqam kerak bo\'ladi.'**
  String get drvApplicationRoleWarning;

  /// No description provided for @drvApplicationTitle.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi bo\'lish uchun ariza'**
  String get drvApplicationTitle;

  /// No description provided for @drvArrivedCargo.
  ///
  /// In uz, this message translates to:
  /// **'Yuk olish joyidasiz!'**
  String get drvArrivedCargo;

  /// No description provided for @drvArrivedParcel.
  ///
  /// In uz, this message translates to:
  /// **'Posilka olish joyidasiz!'**
  String get drvArrivedParcel;

  /// No description provided for @drvArrivedRestaurant.
  ///
  /// In uz, this message translates to:
  /// **'Restorandasiz!'**
  String get drvArrivedRestaurant;

  /// No description provided for @drvArrivedShop.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kondasiz!'**
  String get drvArrivedShop;

  /// No description provided for @drvArrivedTaxi.
  ///
  /// In uz, this message translates to:
  /// **'Olish joyida turibsiz!'**
  String get drvArrivedTaxi;

  /// No description provided for @drvArrivedTitle.
  ///
  /// In uz, this message translates to:
  /// **'Yetib keldim'**
  String get drvArrivedTitle;

  /// No description provided for @drvBack.
  ///
  /// In uz, this message translates to:
  /// **'Orqaga'**
  String get drvBack;

  /// No description provided for @drvBalanceNegative.
  ///
  /// In uz, this message translates to:
  /// **'Hisobingiz manfiy ({balance}). Avval qarzni yoping.'**
  String drvBalanceNegative(String balance);

  /// No description provided for @drvBankAndWithdraw.
  ///
  /// In uz, this message translates to:
  /// **'Bank hisobi va pul yechish'**
  String get drvBankAndWithdraw;

  /// No description provided for @drvBonusDone.
  ///
  /// In uz, this message translates to:
  /// **'Bajarildi — {amount}'**
  String drvBonusDone(String amount);

  /// No description provided for @drvBonusProgram.
  ///
  /// In uz, this message translates to:
  /// **'Bonus dasturi'**
  String get drvBonusProgram;

  /// No description provided for @drvBonusRemaining.
  ///
  /// In uz, this message translates to:
  /// **'Yana {count} ta safar — {amount}'**
  String drvBonusRemaining(int count, String amount);

  /// No description provided for @drvBonusTrips.
  ///
  /// In uz, this message translates to:
  /// **'{current}/{threshold} safar'**
  String drvBonusTrips(int current, int threshold);

  /// No description provided for @drvCall.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'ng\'iroq'**
  String get drvCall;

  /// No description provided for @drvCallCustomer.
  ///
  /// In uz, this message translates to:
  /// **'Mijozga qo\'ng\'iroq'**
  String get drvCallCustomer;

  /// No description provided for @drvCallFailed.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'ng\'iroq qilib bo\'lmadi'**
  String get drvCallFailed;

  /// No description provided for @drvCallRecipient.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qiluvchiga qo\'ng\'iroq'**
  String get drvCallRecipient;

  /// No description provided for @drvCallSeller.
  ///
  /// In uz, this message translates to:
  /// **'Sotuvchiga qo\'ng\'iroq'**
  String get drvCallSeller;

  /// No description provided for @drvCamera.
  ///
  /// In uz, this message translates to:
  /// **'Kamera'**
  String get drvCamera;

  /// No description provided for @drvCameraAhead.
  ///
  /// In uz, this message translates to:
  /// **'Kamera'**
  String get drvCameraAhead;

  /// No description provided for @drvCameraLimit.
  ///
  /// In uz, this message translates to:
  /// **'Chegara {speed}'**
  String drvCameraLimit(int speed);

  /// No description provided for @drvCameraSem.
  ///
  /// In uz, this message translates to:
  /// **'Oldinda tezlik kamerasi, {distance}'**
  String drvCameraSem(String distance);

  /// No description provided for @drvCameraSpeak.
  ///
  /// In uz, this message translates to:
  /// **'Oldinda kamera. Tezlik chegarasi {speed}.'**
  String drvCameraSpeak(int speed);

  /// No description provided for @drvCameraSpeakNoLimit.
  ///
  /// In uz, this message translates to:
  /// **'Oldinda kamera.'**
  String get drvCameraSpeakNoLimit;

  /// No description provided for @drvCancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get drvCancel;

  /// No description provided for @drvCancelFailed.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilib bo\'lmadi'**
  String get drvCancelFailed;

  /// No description provided for @drvCarColor.
  ///
  /// In uz, this message translates to:
  /// **'Rangi'**
  String get drvCarColor;

  /// No description provided for @drvCarDetails.
  ///
  /// In uz, this message translates to:
  /// **'Mashina ma\'lumotlari'**
  String get drvCarDetails;

  /// No description provided for @drvCarModel.
  ///
  /// In uz, this message translates to:
  /// **'Rusumi'**
  String get drvCarModel;

  /// No description provided for @drvCarModelField.
  ///
  /// In uz, this message translates to:
  /// **'Mashina modeli'**
  String get drvCarModelField;

  /// No description provided for @drvCarModelHint.
  ///
  /// In uz, this message translates to:
  /// **'Masalan: Chevrolet Cobalt'**
  String get drvCarModelHint;

  /// No description provided for @drvCarModelRequired.
  ///
  /// In uz, this message translates to:
  /// **'Mashina rusumini kiriting'**
  String get drvCarModelRequired;

  /// No description provided for @drvCarYear.
  ///
  /// In uz, this message translates to:
  /// **'Ishlab chiqarilgan yili'**
  String get drvCarYear;

  /// No description provided for @drvCarYearField.
  ///
  /// In uz, this message translates to:
  /// **'Mashina ishlab chiqarilgan yili'**
  String get drvCarYearField;

  /// No description provided for @drvCarYearHelper.
  ///
  /// In uz, this message translates to:
  /// **'Qaysi tarif darajasida ishlay olishingiz shu ma\'lumot asosida ko\'rib chiqiladi'**
  String get drvCarYearHelper;

  /// No description provided for @drvCarYearHint.
  ///
  /// In uz, this message translates to:
  /// **'Masalan: 2019'**
  String get drvCarYearHint;

  /// No description provided for @drvCarYearOptional.
  ///
  /// In uz, this message translates to:
  /// **'Ishlab chiqarilgan yili (ixtiyoriy)'**
  String get drvCarYearOptional;

  /// No description provided for @drvCarYearRange.
  ///
  /// In uz, this message translates to:
  /// **'1990 dan {max} gacha yil kiriting'**
  String drvCarYearRange(int max);

  /// No description provided for @drvCardOrPhone.
  ///
  /// In uz, this message translates to:
  /// **'Karta yoki telefon raqami'**
  String get drvCardOrPhone;

  /// No description provided for @drvCargo.
  ///
  /// In uz, this message translates to:
  /// **'Yuk'**
  String get drvCargo;

  /// No description provided for @drvCargoDelivered.
  ///
  /// In uz, this message translates to:
  /// **'Yuk muvaffaqiyatli yetkazildi!'**
  String get drvCargoDelivered;

  /// No description provided for @drvCargoInProgress.
  ///
  /// In uz, this message translates to:
  /// **'Yuk yetkazilmoqda'**
  String get drvCargoInProgress;

  /// No description provided for @drvCargoNotGiven.
  ///
  /// In uz, this message translates to:
  /// **'Yuk berilmadi'**
  String get drvCargoNotGiven;

  /// No description provided for @drvCargoPickupPlace.
  ///
  /// In uz, this message translates to:
  /// **'Yukni olish joyi'**
  String get drvCargoPickupPlace;

  /// No description provided for @drvChatCustomer.
  ///
  /// In uz, this message translates to:
  /// **'Mijoz bilan yozishish'**
  String get drvChatCustomer;

  /// No description provided for @drvChatPassenger.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchi bilan yozishish'**
  String get drvChatPassenger;

  /// No description provided for @drvCheckStatus.
  ///
  /// In uz, this message translates to:
  /// **'Holatni tekshirish'**
  String get drvCheckStatus;

  /// No description provided for @drvCollectCash.
  ///
  /// In uz, this message translates to:
  /// **'Mijozdan naqd oling'**
  String get drvCollectCash;

  /// No description provided for @drvCompleteCargoConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Yukni topshirganingizni tasdiqlaysizmi?'**
  String get drvCompleteCargoConfirm;

  /// No description provided for @drvCompleteDelivery.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazishni yakunlash'**
  String get drvCompleteDelivery;

  /// No description provided for @drvCompleteFailed.
  ///
  /// In uz, this message translates to:
  /// **'Yakunlab bo\'lmadi'**
  String get drvCompleteFailed;

  /// No description provided for @drvCompleteOrderConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani mijozga topshirganingizni tasdiqlaysizmi?'**
  String get drvCompleteOrderConfirm;

  /// No description provided for @drvCompleteParcelConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qiluvchidan 4 xonali PIN kodni so\'rang va kiriting.'**
  String get drvCompleteParcelConfirm;

  /// No description provided for @drvCompleteTrip.
  ///
  /// In uz, this message translates to:
  /// **'Safarni yakunlash'**
  String get drvCompleteTrip;

  /// No description provided for @drvCompleteTripConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Safarni yakunlashni tasdiqlaysizmi?'**
  String get drvCompleteTripConfirm;

  /// No description provided for @drvCompletedTrips.
  ///
  /// In uz, this message translates to:
  /// **'Yakunlangan safarlar'**
  String get drvCompletedTrips;

  /// No description provided for @drvContinue.
  ///
  /// In uz, this message translates to:
  /// **'Davom etish'**
  String get drvContinue;

  /// No description provided for @drvCurrentCar.
  ///
  /// In uz, this message translates to:
  /// **'Hozirgi mashina'**
  String get drvCurrentCar;

  /// No description provided for @drvCustomer.
  ///
  /// In uz, this message translates to:
  /// **'Mijoz'**
  String get drvCustomer;

  /// No description provided for @drvDataNotLoaded.
  ///
  /// In uz, this message translates to:
  /// **'Ma\'lumot yuklanmadi'**
  String get drvDataNotLoaded;

  /// No description provided for @drvDeadlineApproaching.
  ///
  /// In uz, this message translates to:
  /// **'Muddat yaqinlashmoqda'**
  String get drvDeadlineApproaching;

  /// No description provided for @drvDebt.
  ///
  /// In uz, this message translates to:
  /// **'Qarz'**
  String get drvDebt;

  /// No description provided for @drvDebtAmount.
  ///
  /// In uz, this message translates to:
  /// **'Qarz: {amount}'**
  String drvDebtAmount(String amount);

  /// No description provided for @drvDebtConsequence.
  ///
  /// In uz, this message translates to:
  /// **'Naqd safarlar komissiyasi. Qarz yopilmaguncha onlayn chiqib bo\'lmaydi.'**
  String get drvDebtConsequence;

  /// No description provided for @drvDecline.
  ///
  /// In uz, this message translates to:
  /// **'Rad etish'**
  String get drvDecline;

  /// No description provided for @drvDeliveryAddress.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazish manzili'**
  String get drvDeliveryAddress;

  /// No description provided for @drvDeliveryFailed.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib bo\'lmadi'**
  String get drvDeliveryFailed;

  /// No description provided for @drvDeliveryFailedHint.
  ///
  /// In uz, this message translates to:
  /// **'Tovar olingan joyga qaytariladi. Mijoz yetkazish va qaytarish haqini to\'laydi.'**
  String get drvDeliveryFailedHint;

  /// No description provided for @drvDeliveryFailedLocked.
  ///
  /// In uz, this message translates to:
  /// **'Bepul kutish tugagach ochiladi'**
  String get drvDeliveryFailedLocked;

  /// No description provided for @drvDeliveryFailedTitle.
  ///
  /// In uz, this message translates to:
  /// **'Nima bo\'ldi?'**
  String get drvDeliveryFailedTitle;

  /// No description provided for @drvDemandEvenMessage.
  ///
  /// In uz, this message translates to:
  /// **'Zonalar orasida farq yo‘q — istalgan joyda kutishingiz mumkin. Maʼlumot har daqiqada yangilanadi.'**
  String get drvDemandEvenMessage;

  /// No description provided for @drvDemandEvenTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hozir talab hamma joyda oddiy'**
  String get drvDemandEvenTitle;

  /// No description provided for @drvDemandHigh.
  ///
  /// In uz, this message translates to:
  /// **'Talab yuqori'**
  String get drvDemandHigh;

  /// No description provided for @drvDemandLoadFailed.
  ///
  /// In uz, this message translates to:
  /// **'Talab maʼlumoti olinmadi'**
  String get drvDemandLoadFailed;

  /// No description provided for @drvDemandMapLinkSem.
  ///
  /// In uz, this message translates to:
  /// **'Talab xaritasi, qayerda buyurtma ko\'pligini ko\'rish'**
  String get drvDemandMapLinkSem;

  /// No description provided for @drvDemandMapTitle.
  ///
  /// In uz, this message translates to:
  /// **'Talab xaritasi'**
  String get drvDemandMapTitle;

  /// No description provided for @drvDemandNormal.
  ///
  /// In uz, this message translates to:
  /// **'Talab oddiy'**
  String get drvDemandNormal;

  /// No description provided for @drvDemandPaintedMore.
  ///
  /// In uz, this message translates to:
  /// **'Bo‘yalgan joylarda buyurtma ko‘proq'**
  String get drvDemandPaintedMore;

  /// No description provided for @drvDemandRowSem.
  ///
  /// In uz, this message translates to:
  /// **'{title}, {count}'**
  String drvDemandRowSem(String title, String count);

  /// No description provided for @drvDemandRowSemNearest.
  ///
  /// In uz, this message translates to:
  /// **'{title}, {count}, eng yaqini {distance}'**
  String drvDemandRowSemNearest(String title, String count, String distance);

  /// No description provided for @drvDemandStayNear.
  ///
  /// In uz, this message translates to:
  /// **'Shu zonalarga yaqin turing — buyurtma tezroq keladi.'**
  String get drvDemandStayNear;

  /// No description provided for @drvDemandUnpaintedNormal.
  ///
  /// In uz, this message translates to:
  /// **'Bo‘yalmagan joylarda talab odatdagidek.'**
  String get drvDemandUnpaintedNormal;

  /// No description provided for @drvDemandVeryHigh.
  ///
  /// In uz, this message translates to:
  /// **'Talab juda yuqori'**
  String get drvDemandVeryHigh;

  /// No description provided for @drvDemandZone.
  ///
  /// In uz, this message translates to:
  /// **'Talab zonasi'**
  String get drvDemandZone;

  /// No description provided for @drvDestination.
  ///
  /// In uz, this message translates to:
  /// **'Manzil'**
  String get drvDestination;

  /// No description provided for @drvDispatchersNotified.
  ///
  /// In uz, this message translates to:
  /// **'Dispetcherlarga xabar yuborildi'**
  String get drvDispatchersNotified;

  /// No description provided for @drvDistanceToCargo.
  ///
  /// In uz, this message translates to:
  /// **'Yukkacha'**
  String get drvDistanceToCargo;

  /// No description provided for @drvDistanceToParcel.
  ///
  /// In uz, this message translates to:
  /// **'Posilkagacha'**
  String get drvDistanceToParcel;

  /// No description provided for @drvDistanceToPassenger.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchigacha'**
  String get drvDistanceToPassenger;

  /// No description provided for @drvDistanceToRestaurant.
  ///
  /// In uz, this message translates to:
  /// **'Restorangacha'**
  String get drvDistanceToRestaurant;

  /// No description provided for @drvDistanceToShop.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kongacha'**
  String get drvDistanceToShop;

  /// No description provided for @drvDocApproved.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlangan'**
  String get drvDocApproved;

  /// No description provided for @drvDocLicenseBack.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchilik guvohnomasi (orqa tomoni)'**
  String get drvDocLicenseBack;

  /// No description provided for @drvDocLicenseFront.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchilik guvohnomasi (old tomoni)'**
  String get drvDocLicenseFront;

  /// No description provided for @drvDocPassport.
  ///
  /// In uz, this message translates to:
  /// **'Pasport'**
  String get drvDocPassport;

  /// No description provided for @drvDocRejectedReupload.
  ///
  /// In uz, this message translates to:
  /// **'Rad etilgan — qayta yuklang'**
  String get drvDocRejectedReupload;

  /// No description provided for @drvDocUnderReview.
  ///
  /// In uz, this message translates to:
  /// **'Tekshirilmoqda'**
  String get drvDocUnderReview;

  /// No description provided for @drvDocVehicleRegistration.
  ///
  /// In uz, this message translates to:
  /// **'Texnik pasport'**
  String get drvDocVehicleRegistration;

  /// No description provided for @drvDocsExpiringSoon.
  ///
  /// In uz, this message translates to:
  /// **'Ba\'zi hujjatlarning muddati tugayapti. Ishingiz to\'xtab qolmasligi uchun oldindan yangilang.'**
  String get drvDocsExpiringSoon;

  /// No description provided for @drvDocsExpiringSoonShort.
  ///
  /// In uz, this message translates to:
  /// **'Ba\'zi hujjatlarning muddati tugayapti. Oldindan yangilab qo\'ying.'**
  String get drvDocsExpiringSoonShort;

  /// No description provided for @drvDriver.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi'**
  String get drvDriver;

  /// No description provided for @drvDropoffArrived.
  ///
  /// In uz, this message translates to:
  /// **'Manzilga yetib keldim'**
  String get drvDropoffArrived;

  /// No description provided for @drvDropoffWaitCashNote.
  ///
  /// In uz, this message translates to:
  /// **'Kutish haqi naqd summaga qo\'shiladi — mijozdan jami {amount} oling'**
  String drvDropoffWaitCashNote(String amount);

  /// No description provided for @drvDropoffWaitFree.
  ///
  /// In uz, this message translates to:
  /// **'Bepul kutish: {time}'**
  String drvDropoffWaitFree(String time);

  /// No description provided for @drvDropoffWaitPaid.
  ///
  /// In uz, this message translates to:
  /// **'Pullik kutish: {minutes} daq · {amount}'**
  String drvDropoffWaitPaid(int minutes, String amount);

  /// No description provided for @drvEarnings.
  ///
  /// In uz, this message translates to:
  /// **'Daromad'**
  String get drvEarnings;

  /// No description provided for @drvEditProfile.
  ///
  /// In uz, this message translates to:
  /// **'Ma\'lumotlarni tahrirlash'**
  String get drvEditProfile;

  /// No description provided for @drvEmergencyCall.
  ///
  /// In uz, this message translates to:
  /// **'Favqulodda chaqiruv (102/103)'**
  String get drvEmergencyCall;

  /// No description provided for @drvEmergencyHelp.
  ///
  /// In uz, this message translates to:
  /// **'Favqulodda yordam'**
  String get drvEmergencyHelp;

  /// No description provided for @drvEmergencySos.
  ///
  /// In uz, this message translates to:
  /// **'Favqulodda yordam (SOS)'**
  String get drvEmergencySos;

  /// No description provided for @drvEnable.
  ///
  /// In uz, this message translates to:
  /// **'Yoqish'**
  String get drvEnable;

  /// No description provided for @drvEnterCardOrPhone.
  ///
  /// In uz, this message translates to:
  /// **'Karta yoki telefon raqamini kiriting'**
  String get drvEnterCardOrPhone;

  /// No description provided for @drvEnterValidAmount.
  ///
  /// In uz, this message translates to:
  /// **'To\'g\'ri summa kiriting'**
  String get drvEnterValidAmount;

  /// No description provided for @drvErrorOccurred.
  ///
  /// In uz, this message translates to:
  /// **'Xatolik yuz berdi'**
  String get drvErrorOccurred;

  /// No description provided for @drvEstimatedEarnings.
  ///
  /// In uz, this message translates to:
  /// **'Taxminiy daromad'**
  String get drvEstimatedEarnings;

  /// No description provided for @drvEstimatedPrice.
  ///
  /// In uz, this message translates to:
  /// **'Taxminiy narx:'**
  String get drvEstimatedPrice;

  /// No description provided for @drvFindMyLocation.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuvimni topish'**
  String get drvFindMyLocation;

  /// No description provided for @drvFitZones.
  ///
  /// In uz, this message translates to:
  /// **'Zonalarni ekranga sig\'dirish'**
  String get drvFitZones;

  /// No description provided for @drvForegroundChannel.
  ///
  /// In uz, this message translates to:
  /// **'Onlayn holat'**
  String get drvForegroundChannel;

  /// No description provided for @drvForegroundText.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma va safar uchun joylashuvingiz yuborilmoqda'**
  String get drvForegroundText;

  /// No description provided for @drvForegroundTitle.
  ///
  /// In uz, this message translates to:
  /// **'Angren Taxi — siz onlaynsiz'**
  String get drvForegroundTitle;

  /// No description provided for @drvFreeWait.
  ///
  /// In uz, this message translates to:
  /// **'Bepul kutish'**
  String get drvFreeWait;

  /// No description provided for @drvGallery.
  ///
  /// In uz, this message translates to:
  /// **'Galereya'**
  String get drvGallery;

  /// No description provided for @drvGoOffline.
  ///
  /// In uz, this message translates to:
  /// **'Oflayn bo\'lish'**
  String get drvGoOffline;

  /// No description provided for @drvGoOnline.
  ///
  /// In uz, this message translates to:
  /// **'Onlayn bo\'lish'**
  String get drvGoOnline;

  /// No description provided for @drvGoOnlineBlocked.
  ///
  /// In uz, this message translates to:
  /// **'Onlayn bo\'lish yopiq'**
  String get drvGoOnlineBlocked;

  /// No description provided for @drvGoToNearestZone.
  ///
  /// In uz, this message translates to:
  /// **'Eng yaqin zonaga yo‘l olish'**
  String get drvGoToNearestZone;

  /// No description provided for @drvGoToNearestZoneSem.
  ///
  /// In uz, this message translates to:
  /// **'Eng yaqin talab zonasiga navigatsiyani ochish, {level}, {distance}'**
  String drvGoToNearestZoneSem(String level, String distance);

  /// No description provided for @drvGpsDisabled.
  ///
  /// In uz, this message translates to:
  /// **'Telefoningizda joylashuv (GPS) o\'chirilgan — xarita to\'g\'ri ishlashi uchun uni yoqing.'**
  String get drvGpsDisabled;

  /// No description provided for @drvHandoverCodeHint.
  ///
  /// In uz, this message translates to:
  /// **'4 xonali kod mijozning ilovasida ko\'rinadi.'**
  String get drvHandoverCodeHint;

  /// No description provided for @drvHandoverCodeTitle.
  ///
  /// In uz, this message translates to:
  /// **'Mijozdan topshirish kodini so\'rang'**
  String get drvHandoverCodeTitle;

  /// No description provided for @drvHelp.
  ///
  /// In uz, this message translates to:
  /// **'Yordam'**
  String get drvHelp;

  /// No description provided for @drvHeroSemBonus.
  ///
  /// In uz, this message translates to:
  /// **'{name}: {threshold} tadan {count} ta bajarildi'**
  String drvHeroSemBonus(String name, int threshold, int count);

  /// No description provided for @drvHeroSemEarnings.
  ///
  /// In uz, this message translates to:
  /// **'Bugungi daromad {amount}'**
  String drvHeroSemEarnings(String amount);

  /// No description provided for @drvHeroSemOpenHistory.
  ///
  /// In uz, this message translates to:
  /// **'Daromad tarixini ochish'**
  String get drvHeroSemOpenHistory;

  /// No description provided for @drvInterruptAccident.
  ///
  /// In uz, this message translates to:
  /// **'Avariya'**
  String get drvInterruptAccident;

  /// No description provided for @drvInterruptAction.
  ///
  /// In uz, this message translates to:
  /// **'Safar uzildi (avariya, buzilish)'**
  String get drvInterruptAction;

  /// No description provided for @drvInterruptBody.
  ///
  /// In uz, this message translates to:
  /// **'Safar shu nuqtagacha bo\'lgan narx bilan yakunlanadi, yo\'lovchiga shu joydan yangi taksi taklif qilinadi.'**
  String get drvInterruptBody;

  /// No description provided for @drvInterruptBreakdown.
  ///
  /// In uz, this message translates to:
  /// **'Mashina buzildi'**
  String get drvInterruptBreakdown;

  /// No description provided for @drvInterruptConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Safarni yakunlash'**
  String get drvInterruptConfirm;

  /// No description provided for @drvInterruptDone.
  ///
  /// In uz, this message translates to:
  /// **'Safar uzildi. Undirildi: {price}'**
  String drvInterruptDone(String price);

  /// No description provided for @drvInterruptFailed.
  ///
  /// In uz, this message translates to:
  /// **'Safarni yakunlab bo\'lmadi. Dispetcherga qo\'ng\'iroq qiling.'**
  String get drvInterruptFailed;

  /// No description provided for @drvInterruptNoteHint.
  ///
  /// In uz, this message translates to:
  /// **'Izoh (ixtiyoriy)'**
  String get drvInterruptNoteHint;

  /// No description provided for @drvInterruptOther.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa sabab'**
  String get drvInterruptOther;

  /// No description provided for @drvInterruptTitle.
  ///
  /// In uz, this message translates to:
  /// **'Safar uzildi'**
  String get drvInterruptTitle;

  /// No description provided for @drvItemsCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta mahsulot'**
  String drvItemsCount(int count);

  /// No description provided for @drvLast30Days.
  ///
  /// In uz, this message translates to:
  /// **'So\'nggi 30 kun'**
  String get drvLast30Days;

  /// No description provided for @drvLast7Days.
  ///
  /// In uz, this message translates to:
  /// **'So\'nggi 7 kun'**
  String get drvLast7Days;

  /// No description provided for @drvLoading.
  ///
  /// In uz, this message translates to:
  /// **'Yuklanmoqda'**
  String get drvLoading;

  /// No description provided for @drvLocationDenied.
  ///
  /// In uz, this message translates to:
  /// **'Ilova joylashuvga ruxsat olmadi — xaritada aniq joyingizni ko\'rish uchun ruxsat bering.'**
  String get drvLocationDenied;

  /// No description provided for @drvLocationFailed.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuvni aniqlab bo\'lmadi. Ochiq joyga o\'ting yoki qayta urinib ko\'ring.'**
  String get drvLocationFailed;

  /// No description provided for @drvLocationUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuvingiz aniqlanmadi. GPS yoqilganini va ilovaga ruxsat berilganini tekshiring.'**
  String get drvLocationUnavailable;

  /// No description provided for @drvLogout.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get drvLogout;

  /// No description provided for @drvLogoutConfirmBody.
  ///
  /// In uz, this message translates to:
  /// **'Hisobdan chiqmoqchimisiz?'**
  String get drvLogoutConfirmBody;

  /// No description provided for @drvLogoutConfirmTitle.
  ///
  /// In uz, this message translates to:
  /// **'Chiqishni tasdiqlang'**
  String get drvLogoutConfirmTitle;

  /// No description provided for @drvLostItems.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'qolgan buyumlar'**
  String get drvLostItems;

  /// No description provided for @drvMenu.
  ///
  /// In uz, this message translates to:
  /// **'Menyu'**
  String get drvMenu;

  /// No description provided for @drvMessage.
  ///
  /// In uz, this message translates to:
  /// **'Xabar'**
  String get drvMessage;

  /// No description provided for @drvMoreActions.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'shimcha amallar'**
  String get drvMoreActions;

  /// No description provided for @drvNavAppNotFound.
  ///
  /// In uz, this message translates to:
  /// **'Navigatsiya ilovasi topilmadi'**
  String get drvNavAppNotFound;

  /// No description provided for @drvNeedsAttention.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta e\'tibor talab qiladi'**
  String drvNeedsAttention(int count);

  /// No description provided for @drvNetEarnings.
  ///
  /// In uz, this message translates to:
  /// **'Sof daromad · {period}'**
  String drvNetEarnings(String period);

  /// No description provided for @drvNewCar.
  ///
  /// In uz, this message translates to:
  /// **'Yangi mashina'**
  String get drvNewCar;

  /// No description provided for @drvNewOrder.
  ///
  /// In uz, this message translates to:
  /// **'Yangi buyurtma!'**
  String get drvNewOrder;

  /// No description provided for @drvNoFundsToWithdraw.
  ///
  /// In uz, this message translates to:
  /// **'Yechish uchun mablag\' yo\'q'**
  String get drvNoFundsToWithdraw;

  /// No description provided for @drvNoKeepWaiting.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'q, kutaman'**
  String get drvNoKeepWaiting;

  /// No description provided for @drvNoOrderHistory.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalar tarixi yo\'q'**
  String get drvNoOrderHistory;

  /// No description provided for @drvNoRequestsYet.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha so\'rovlar yo\'q'**
  String get drvNoRequestsYet;

  /// No description provided for @drvNoShowConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani bekor qilmoqchimisiz?'**
  String get drvNoShowConfirm;

  /// No description provided for @drvNoShowConfirmWaited.
  ///
  /// In uz, this message translates to:
  /// **'{elapsed} kutdingiz. Buyurtmani bekor qilmoqchimisiz?'**
  String drvNoShowConfirmWaited(String elapsed);

  /// No description provided for @drvNoShowConfirmWaitedFee.
  ///
  /// In uz, this message translates to:
  /// **'{elapsed} kutdingiz, {fare} kutish haqi yig\'ildi. Buyurtmani bekor qilmoqchimisiz?'**
  String drvNoShowConfirmWaitedFee(String elapsed, String fare);

  /// No description provided for @drvNoShowFeeNote.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchidan jarima olinadi va to\'liq sizga o\'tkaziladi. Kutish vaqtini server tekshiradi.'**
  String get drvNoShowFeeNote;

  /// No description provided for @drvNotUpdated.
  ///
  /// In uz, this message translates to:
  /// **'Yangilanmadi: {message}'**
  String drvNotUpdated(String message);

  /// No description provided for @drvNotUploaded.
  ///
  /// In uz, this message translates to:
  /// **'Yuklanmagan'**
  String get drvNotUploaded;

  /// No description provided for @drvNotifications.
  ///
  /// In uz, this message translates to:
  /// **'Bildirishnomalar'**
  String get drvNotifications;

  /// No description provided for @drvNotifyDispatchers.
  ///
  /// In uz, this message translates to:
  /// **'Dispetcherlarga xabar berish'**
  String get drvNotifyDispatchers;

  /// No description provided for @drvOfferNotificationChannel.
  ///
  /// In uz, this message translates to:
  /// **'Yangi buyurtmalar'**
  String get drvOfferNotificationChannel;

  /// No description provided for @drvOfferNotificationTitle.
  ///
  /// In uz, this message translates to:
  /// **'Yangi buyurtma'**
  String get drvOfferNotificationTitle;

  /// No description provided for @drvOffline.
  ///
  /// In uz, this message translates to:
  /// **'Oflayn'**
  String get drvOffline;

  /// No description provided for @drvOfflineLower.
  ///
  /// In uz, this message translates to:
  /// **'offline'**
  String get drvOfflineLower;

  /// No description provided for @drvOnline.
  ///
  /// In uz, this message translates to:
  /// **'Onlayn'**
  String get drvOnline;

  /// No description provided for @drvOnlineLower.
  ///
  /// In uz, this message translates to:
  /// **'online'**
  String get drvOnlineLower;

  /// No description provided for @drvOpenNavigation.
  ///
  /// In uz, this message translates to:
  /// **'Navigatsiyani ochish'**
  String get drvOpenNavigation;

  /// No description provided for @drvOpenOrder.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani ochish'**
  String get drvOpenOrder;

  /// No description provided for @drvOpenOrderSem.
  ///
  /// In uz, this message translates to:
  /// **'{type} buyurtmasini ochish'**
  String drvOpenOrderSem(String type);

  /// No description provided for @drvOpenVerification.
  ///
  /// In uz, this message translates to:
  /// **'Tekshiruvni ochish'**
  String get drvOpenVerification;

  /// No description provided for @drvOptional.
  ///
  /// In uz, this message translates to:
  /// **'Majburiy emas'**
  String get drvOptional;

  /// No description provided for @drvOrderDelivered.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma muvaffaqiyatli yetkazildi!'**
  String get drvOrderDelivered;

  /// No description provided for @drvOrderDetails.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma ma\'lumotlari'**
  String get drvOrderDetails;

  /// No description provided for @drvOrderHistory.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalar tarixi'**
  String get drvOrderHistory;

  /// No description provided for @drvOrderInProgress.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma yetkazilmoqda'**
  String get drvOrderInProgress;

  /// No description provided for @drvOrderNotGiven.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma berilmadi'**
  String get drvOrderNotGiven;

  /// No description provided for @drvPaidOnline.
  ///
  /// In uz, this message translates to:
  /// **'Onlayn to\'langan — pul olmaysiz'**
  String get drvPaidOnline;

  /// No description provided for @drvParcel.
  ///
  /// In uz, this message translates to:
  /// **'Posilka'**
  String get drvParcel;

  /// No description provided for @drvParcelDelivered.
  ///
  /// In uz, this message translates to:
  /// **'Posilka topshirildi!'**
  String get drvParcelDelivered;

  /// No description provided for @drvParcelInProgress.
  ///
  /// In uz, this message translates to:
  /// **'Posilka yetkazilmoqda'**
  String get drvParcelInProgress;

  /// No description provided for @drvParcelNotGiven.
  ///
  /// In uz, this message translates to:
  /// **'Posilka berilmadi'**
  String get drvParcelNotGiven;

  /// No description provided for @drvParcelPickupPlace.
  ///
  /// In uz, this message translates to:
  /// **'Posilkani olish joyi'**
  String get drvParcelPickupPlace;

  /// No description provided for @drvParcelPinHint.
  ///
  /// In uz, this message translates to:
  /// **'4 xonali kod — yuboruvchi uni qabul qiluvchiga aytgan.'**
  String get drvParcelPinHint;

  /// No description provided for @drvParcelPinSubmit.
  ///
  /// In uz, this message translates to:
  /// **'Topshirish'**
  String get drvParcelPinSubmit;

  /// No description provided for @drvParcelPinTitle.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qiluvchidan PIN kodni so\'rang'**
  String get drvParcelPinTitle;

  /// No description provided for @drvParcelRecipient.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qiluvchi'**
  String get drvParcelRecipient;

  /// No description provided for @drvParcelSizeLarge.
  ///
  /// In uz, this message translates to:
  /// **'Katta'**
  String get drvParcelSizeLarge;

  /// No description provided for @drvParcelSizeMedium.
  ///
  /// In uz, this message translates to:
  /// **'O\'rta'**
  String get drvParcelSizeMedium;

  /// No description provided for @drvParcelSizeSmall.
  ///
  /// In uz, this message translates to:
  /// **'Kichik'**
  String get drvParcelSizeSmall;

  /// No description provided for @drvPassenger.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchi'**
  String get drvPassenger;

  /// No description provided for @drvPassengerNoShow.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchi kelmadi'**
  String get drvPassengerNoShow;

  /// No description provided for @drvPassengerRequested.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchi so\'ragan: {options}'**
  String drvPassengerRequested(String options);

  /// No description provided for @drvPayVendor.
  ///
  /// In uz, this message translates to:
  /// **'Do\'konga o\'zingiz to\'laysiz'**
  String get drvPayVendor;

  /// No description provided for @drvPayVendorHint.
  ///
  /// In uz, this message translates to:
  /// **'Tovarni olayotganda to\'lang — mijozdan yetkazish haqi bilan birga qaytarib olasiz.'**
  String get drvPayVendorHint;

  /// No description provided for @drvPayment.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov'**
  String get drvPayment;

  /// No description provided for @drvPeriodEarningsSem.
  ///
  /// In uz, this message translates to:
  /// **'{period} daromadi'**
  String drvPeriodEarningsSem(String period);

  /// No description provided for @drvPeriodMonth.
  ///
  /// In uz, this message translates to:
  /// **'Oy'**
  String get drvPeriodMonth;

  /// No description provided for @drvPeriodWeek.
  ///
  /// In uz, this message translates to:
  /// **'Hafta'**
  String get drvPeriodWeek;

  /// No description provided for @drvPickupCargo.
  ///
  /// In uz, this message translates to:
  /// **'Yukni oling'**
  String get drvPickupCargo;

  /// No description provided for @drvPickupOrder.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani oling'**
  String get drvPickupOrder;

  /// No description provided for @drvPickupParcel.
  ///
  /// In uz, this message translates to:
  /// **'Posilkani oling'**
  String get drvPickupParcel;

  /// No description provided for @drvPickupPassenger.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchini oling'**
  String get drvPickupPassenger;

  /// No description provided for @drvPickupPlace.
  ///
  /// In uz, this message translates to:
  /// **'Olish joyi'**
  String get drvPickupPlace;

  /// No description provided for @drvPlateHint.
  ///
  /// In uz, this message translates to:
  /// **'Masalan: 01 A 123 BC'**
  String get drvPlateHint;

  /// No description provided for @drvPlateNumber.
  ///
  /// In uz, this message translates to:
  /// **'Davlat raqami'**
  String get drvPlateNumber;

  /// No description provided for @drvPlateRequired.
  ///
  /// In uz, this message translates to:
  /// **'Davlat raqamini kiriting'**
  String get drvPlateRequired;

  /// No description provided for @drvPlatformCommission.
  ///
  /// In uz, this message translates to:
  /// **'Platforma komissiyasi'**
  String get drvPlatformCommission;

  /// No description provided for @drvPleaseRate.
  ///
  /// In uz, this message translates to:
  /// **'Iltimos, baho bering'**
  String get drvPleaseRate;

  /// No description provided for @drvProfileTitle.
  ///
  /// In uz, this message translates to:
  /// **'Profil'**
  String get drvProfileTitle;

  /// No description provided for @drvRateCommentHint.
  ///
  /// In uz, this message translates to:
  /// **'{client} haqida izoh...'**
  String drvRateCommentHint(String client);

  /// No description provided for @drvRateHowWas.
  ///
  /// In uz, this message translates to:
  /// **'{client} qanday edi?'**
  String drvRateHowWas(String client);

  /// No description provided for @drvRateStars.
  ///
  /// In uz, this message translates to:
  /// **'{count} yulduz'**
  String drvRateStars(int count);

  /// No description provided for @drvRating1.
  ///
  /// In uz, this message translates to:
  /// **'Juda yomon'**
  String get drvRating1;

  /// No description provided for @drvRating2.
  ///
  /// In uz, this message translates to:
  /// **'Yomon'**
  String get drvRating2;

  /// No description provided for @drvRating3.
  ///
  /// In uz, this message translates to:
  /// **'Oddiy'**
  String get drvRating3;

  /// No description provided for @drvRating4.
  ///
  /// In uz, this message translates to:
  /// **'Yaxshi'**
  String get drvRating4;

  /// No description provided for @drvRating5.
  ///
  /// In uz, this message translates to:
  /// **'Ajoyib!'**
  String get drvRating5;

  /// No description provided for @drvRatingPick.
  ///
  /// In uz, this message translates to:
  /// **'Yulduz tanlang'**
  String get drvRatingPick;

  /// No description provided for @drvRatingStarsSem.
  ///
  /// In uz, this message translates to:
  /// **'{rating} yulduz reyting'**
  String drvRatingStarsSem(String rating);

  /// No description provided for @drvRatingValue.
  ///
  /// In uz, this message translates to:
  /// **'{rating} reyting'**
  String drvRatingValue(String rating);

  /// No description provided for @drvRatingsCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta baholash'**
  String drvRatingsCount(int count);

  /// No description provided for @drvReadyAutostart.
  ///
  /// In uz, this message translates to:
  /// **'Avtozapusk'**
  String get drvReadyAutostart;

  /// No description provided for @drvReadyAutostartUnverifiable.
  ///
  /// In uz, this message translates to:
  /// **'Telefon bu sozlamani tekshirishga ruxsat bermaydi — ochilgan sahifada Angren Taxi Driver yoqilganiga ishonch hosil qiling.'**
  String get drvReadyAutostartUnverifiable;

  /// No description provided for @drvReadyAutostartWhy.
  ///
  /// In uz, this message translates to:
  /// **'Bu telefon yopilgan ilovani uyg\'otmaydi — ilova yopiq bo\'lsa zakaz kelmaydi. Sozlamalarda Angren Taxi Driver uchun avtozapuskni yoqing.'**
  String get drvReadyAutostartWhy;

  /// No description provided for @drvReadyBattery.
  ///
  /// In uz, this message translates to:
  /// **'Batareya cheklovisiz'**
  String get drvReadyBattery;

  /// No description provided for @drvReadyBatteryWhy.
  ///
  /// In uz, this message translates to:
  /// **'Telefon ilovani fonda o\'chirib qo\'ymasligi uchun. Sozlamalarda: Batareya → Cheklovsiz.'**
  String get drvReadyBatteryWhy;

  /// No description provided for @drvReadyDone.
  ///
  /// In uz, this message translates to:
  /// **'Bajarildi'**
  String get drvReadyDone;

  /// No description provided for @drvReadyEnable.
  ///
  /// In uz, this message translates to:
  /// **'Yoqish'**
  String get drvReadyEnable;

  /// No description provided for @drvReadyFullScreen.
  ///
  /// In uz, this message translates to:
  /// **'Qulflangan ekranda ochilish'**
  String get drvReadyFullScreen;

  /// No description provided for @drvReadyFullScreenWhy.
  ///
  /// In uz, this message translates to:
  /// **'Telefon qulflangan bo\'lsa zakaz qo\'ng\'iroq kabi ekranni yoqib ochiladi. Sozlamalarda «To\'liq ekranli bildirishnomalar» ni yoqing.'**
  String get drvReadyFullScreenWhy;

  /// No description provided for @drvReadyGoOnline.
  ///
  /// In uz, this message translates to:
  /// **'Onlayn bo\'lish'**
  String get drvReadyGoOnline;

  /// No description provided for @drvReadyGps.
  ///
  /// In uz, this message translates to:
  /// **'GPS yoqilgan'**
  String get drvReadyGps;

  /// No description provided for @drvReadyGpsWhy.
  ///
  /// In uz, this message translates to:
  /// **'Telefon joylashuvingizni aniqlay olishi uchun.'**
  String get drvReadyGpsWhy;

  /// No description provided for @drvReadyGrant.
  ///
  /// In uz, this message translates to:
  /// **'Ruxsat berish'**
  String get drvReadyGrant;

  /// No description provided for @drvReadyLocation.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuv ruxsati'**
  String get drvReadyLocation;

  /// No description provided for @drvReadyLocationWhy.
  ///
  /// In uz, this message translates to:
  /// **'Yaqin buyurtmalarni olish va yo\'lovchiga qayerdaligingizni ko\'rsatish uchun.'**
  String get drvReadyLocationWhy;

  /// No description provided for @drvReadyMissing.
  ///
  /// In uz, this message translates to:
  /// **'Bajarilmagan'**
  String get drvReadyMissing;

  /// No description provided for @drvReadyNotifications.
  ///
  /// In uz, this message translates to:
  /// **'Bildirishnomalar'**
  String get drvReadyNotifications;

  /// No description provided for @drvReadyNotificationsWhy.
  ///
  /// In uz, this message translates to:
  /// **'Ilova fonda ishlayotganini ko\'rsatish va yangi buyurtma haqida xabar berish uchun.'**
  String get drvReadyNotificationsWhy;

  /// No description provided for @drvReadyOfferAlerts.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma ovozi'**
  String get drvReadyOfferAlerts;

  /// No description provided for @drvReadyOfferAlertsWhy.
  ///
  /// In uz, this message translates to:
  /// **'«Yangi buyurtmalar» bildirishnomasi jim qilingan — ilova fonda bo\'lsa zakazni eshitmaysiz. Sozlamalarda ovoz va qalqib chiqishni yoqing.'**
  String get drvReadyOfferAlertsWhy;

  /// No description provided for @drvReadyOpenSettings.
  ///
  /// In uz, this message translates to:
  /// **'Sozlamalar'**
  String get drvReadyOpenSettings;

  /// No description provided for @drvReadyOverlay.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa ilovalar ustida ko\'rsatish'**
  String get drvReadyOverlay;

  /// No description provided for @drvReadyOverlayWhy.
  ///
  /// In uz, this message translates to:
  /// **'Ilovadan chiqib ketganingizda zakaz kelsa, ilova o\'zi ochiladi. Ekran chetida kichik tugma turadi — bosib qaytasiz.'**
  String get drvReadyOverlayWhy;

  /// No description provided for @drvReadyOverlayXiaomi.
  ///
  /// In uz, this message translates to:
  /// **'Xiaomi/Redmi: Sozlamalar → Ilovalar → Angren Taxi Driver → Boshqa ruxsatlar → «Fonda ishlayotganda qalqib chiquvchi oynalarni ko\'rsatish» ni ham yoqing.'**
  String get drvReadyOverlayXiaomi;

  /// No description provided for @drvReadyPrecise.
  ///
  /// In uz, this message translates to:
  /// **'Aniq joylashuv'**
  String get drvReadyPrecise;

  /// No description provided for @drvReadyPreciseWhy.
  ///
  /// In uz, this message translates to:
  /// **'Taksometr va «yetib keldim» tekshiruvi uchun. «Taxminiy» joylashuv taxminan 1 km xato beradi.'**
  String get drvReadyPreciseWhy;

  /// No description provided for @drvReadyRecommended.
  ///
  /// In uz, this message translates to:
  /// **'Tavsiya'**
  String get drvReadyRecommended;

  /// No description provided for @drvReadySubtitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma olish uchun quyidagilar kerak. Belgilanganlarsiz onlayn bo\'lib bo\'lmaydi.'**
  String get drvReadySubtitle;

  /// No description provided for @drvReadyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Ishga tayyorlik'**
  String get drvReadyTitle;

  /// No description provided for @drvReason.
  ///
  /// In uz, this message translates to:
  /// **'Sabab: {reason}'**
  String drvReason(String reason);

  /// No description provided for @drvRefreshDemand.
  ///
  /// In uz, this message translates to:
  /// **'Talab maʼlumotini yangilash'**
  String get drvRefreshDemand;

  /// No description provided for @drvRefreshing.
  ///
  /// In uz, this message translates to:
  /// **'Yangilanmoqda…'**
  String get drvRefreshing;

  /// No description provided for @drvRequestApproved.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlandi — profil yangilandi'**
  String get drvRequestApproved;

  /// No description provided for @drvRequestPending.
  ///
  /// In uz, this message translates to:
  /// **'So\'rov ko\'rib chiqilmoqda'**
  String get drvRequestPending;

  /// No description provided for @drvRequestRejected.
  ///
  /// In uz, this message translates to:
  /// **'Rad etildi'**
  String get drvRequestRejected;

  /// No description provided for @drvRequirementsNeeded.
  ///
  /// In uz, this message translates to:
  /// **'Kerak: {items}'**
  String drvRequirementsNeeded(String items);

  /// No description provided for @drvRestaurant.
  ///
  /// In uz, this message translates to:
  /// **'Restoran'**
  String get drvRestaurant;

  /// No description provided for @drvRetry.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get drvRetry;

  /// No description provided for @drvReturnBannerHint.
  ///
  /// In uz, this message translates to:
  /// **'Tovarni olingan joyga olib boring. Qaytarishni sotuvchi (posilkada — yuboruvchi) tasdiqlaydi, shundan keyin safar yopiladi va to\'lov hisoblanadi.'**
  String get drvReturnBannerHint;

  /// No description provided for @drvReturnBannerTitle.
  ///
  /// In uz, this message translates to:
  /// **'Tovarni qaytaring'**
  String get drvReturnBannerTitle;

  /// No description provided for @drvReturnDestination.
  ///
  /// In uz, this message translates to:
  /// **'Qaytarish manzili'**
  String get drvReturnDestination;

  /// No description provided for @drvReturnedSuccess.
  ///
  /// In uz, this message translates to:
  /// **'Qaytarish tasdiqlandi!'**
  String get drvReturnedSuccess;

  /// No description provided for @drvReupload.
  ///
  /// In uz, this message translates to:
  /// **'Qayta yuklash'**
  String get drvReupload;

  /// No description provided for @drvRoleCourier.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer'**
  String get drvRoleCourier;

  /// No description provided for @drvRoleCourierHint.
  ///
  /// In uz, this message translates to:
  /// **'Ovqat, market va posilka yetkazish'**
  String get drvRoleCourierHint;

  /// No description provided for @drvRoleTaxi.
  ///
  /// In uz, this message translates to:
  /// **'Taksi haydovchi'**
  String get drvRoleTaxi;

  /// No description provided for @drvRoleTaxiHint.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchi tashish, mashina kerak'**
  String get drvRoleTaxiHint;

  /// No description provided for @drvRouteToCargo.
  ///
  /// In uz, this message translates to:
  /// **'Yukka yo\'l'**
  String get drvRouteToCargo;

  /// No description provided for @drvRouteToParcel.
  ///
  /// In uz, this message translates to:
  /// **'Posilkaga yo\'l'**
  String get drvRouteToParcel;

  /// No description provided for @drvRouteToPassenger.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchiga yo\'l'**
  String get drvRouteToPassenger;

  /// No description provided for @drvRouteToRestaurant.
  ///
  /// In uz, this message translates to:
  /// **'Restoranga yo\'l'**
  String get drvRouteToRestaurant;

  /// No description provided for @drvRouteToShop.
  ///
  /// In uz, this message translates to:
  /// **'Do\'konga yo\'l'**
  String get drvRouteToShop;

  /// No description provided for @drvSafetyNote.
  ///
  /// In uz, this message translates to:
  /// **'Xavfsizligingiz biz uchun muhim. Kerak bo\'lsa, quyidagi tugmalardan birini bosing.'**
  String get drvSafetyNote;

  /// No description provided for @drvSave.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get drvSave;

  /// No description provided for @drvSaved.
  ///
  /// In uz, this message translates to:
  /// **'Saqlandi'**
  String get drvSaved;

  /// No description provided for @drvSecondsToAccept.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qilish uchun {seconds} soniya qoldi'**
  String drvSecondsToAccept(int seconds);

  /// No description provided for @drvSeller.
  ///
  /// In uz, this message translates to:
  /// **'Sotuvchi'**
  String get drvSeller;

  /// No description provided for @drvSend.
  ///
  /// In uz, this message translates to:
  /// **'Yuborish'**
  String get drvSend;

  /// No description provided for @drvSendRequest.
  ///
  /// In uz, this message translates to:
  /// **'So\'rov yuborish'**
  String get drvSendRequest;

  /// No description provided for @drvServiceBlockedDefault.
  ///
  /// In uz, this message translates to:
  /// **'Bu turni yoqish uchun tekshiruv talablari bajarilishi kerak.'**
  String get drvServiceBlockedDefault;

  /// No description provided for @drvServiceChipOff.
  ///
  /// In uz, this message translates to:
  /// **'{label}, o\'chirilgan. Xizmat turlarini ochish'**
  String drvServiceChipOff(String label);

  /// No description provided for @drvServiceChipOn.
  ///
  /// In uz, this message translates to:
  /// **'{label}, yoqilgan. Xizmat turlarini ochish'**
  String drvServiceChipOn(String label);

  /// No description provided for @drvServiceChipUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'{label}, mavjud emas. Xizmat turlarini ochish'**
  String drvServiceChipUnavailable(String label);

  /// No description provided for @drvServiceChipUnavailableReason.
  ///
  /// In uz, this message translates to:
  /// **'{label}, mavjud emas: {reason}. Xizmat turlarini ochish'**
  String drvServiceChipUnavailableReason(String label, String reason);

  /// No description provided for @drvServicesEmptyMessage.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha sizga hech qanday xizmat turi taklif qilinmayapti. Yangisi paydo bo\'lsa shu yerda ko\'rinadi.'**
  String get drvServicesEmptyMessage;

  /// No description provided for @drvServicesEmptySelection.
  ///
  /// In uz, this message translates to:
  /// **'Kamida bitta xizmat turi yoqilgan bo\'lishi kerak — aks holda sizga buyurtma kelmaydi.'**
  String get drvServicesEmptySelection;

  /// No description provided for @drvServicesEmptyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Xizmat turi yo\'q'**
  String get drvServicesEmptyTitle;

  /// No description provided for @drvServicesHeading.
  ///
  /// In uz, this message translates to:
  /// **'Qaysi buyurtmalarni olasiz'**
  String get drvServicesHeading;

  /// No description provided for @drvServicesSaved.
  ///
  /// In uz, this message translates to:
  /// **'Xizmat turlari saqlandi'**
  String get drvServicesSaved;

  /// No description provided for @drvServicesSubtitle.
  ///
  /// In uz, this message translates to:
  /// **'Faqat yoqilgan turlar bo\'yicha buyurtma keladi. Talablari bajarilmagan turni yoqib bo\'lmaydi.'**
  String get drvServicesSubtitle;

  /// No description provided for @drvServicesTitle.
  ///
  /// In uz, this message translates to:
  /// **'Xizmat turlari'**
  String get drvServicesTitle;

  /// No description provided for @drvSettings.
  ///
  /// In uz, this message translates to:
  /// **'Sozlamalar'**
  String get drvSettings;

  /// No description provided for @drvShop.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon'**
  String get drvShop;

  /// No description provided for @drvSkip.
  ///
  /// In uz, this message translates to:
  /// **'O\'tkazib yuborish'**
  String get drvSkip;

  /// No description provided for @drvSom.
  ///
  /// In uz, this message translates to:
  /// **'so\'m'**
  String get drvSom;

  /// No description provided for @drvSosSem.
  ///
  /// In uz, this message translates to:
  /// **'SOS — favqulodda yordam'**
  String get drvSosSem;

  /// No description provided for @drvStartDelivery.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazishni boshlash'**
  String get drvStartDelivery;

  /// No description provided for @drvStartTrip.
  ///
  /// In uz, this message translates to:
  /// **'Safarni boshlash'**
  String get drvStartTrip;

  /// No description provided for @drvSubmitApplication.
  ///
  /// In uz, this message translates to:
  /// **'Arizani yuborish'**
  String get drvSubmitApplication;

  /// No description provided for @drvToday.
  ///
  /// In uz, this message translates to:
  /// **'Bugun'**
  String get drvToday;

  /// No description provided for @drvTodayEarnings.
  ///
  /// In uz, this message translates to:
  /// **'Bugungi daromad'**
  String get drvTodayEarnings;

  /// No description provided for @drvTotalTrips.
  ///
  /// In uz, this message translates to:
  /// **'Jami safarlar'**
  String get drvTotalTrips;

  /// No description provided for @drvTripCompleted.
  ///
  /// In uz, this message translates to:
  /// **'Safar muvaffaqiyatli yakunlandi!'**
  String get drvTripCompleted;

  /// No description provided for @drvTripInProgress.
  ///
  /// In uz, this message translates to:
  /// **'Safar davom etmoqda'**
  String get drvTripInProgress;

  /// No description provided for @drvTripLength.
  ///
  /// In uz, this message translates to:
  /// **'Safar'**
  String get drvTripLength;

  /// No description provided for @drvTripsCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta safar'**
  String drvTripsCount(int count);

  /// No description provided for @drvTripsGross.
  ///
  /// In uz, this message translates to:
  /// **'Safarlardan jami'**
  String get drvTripsGross;

  /// No description provided for @drvTypeCargo.
  ///
  /// In uz, this message translates to:
  /// **'Yuk tashish'**
  String get drvTypeCargo;

  /// No description provided for @drvTypeFood.
  ///
  /// In uz, this message translates to:
  /// **'Ovqat yetkazish'**
  String get drvTypeFood;

  /// No description provided for @drvTypeMarket.
  ///
  /// In uz, this message translates to:
  /// **'Market yetkazish'**
  String get drvTypeMarket;

  /// No description provided for @drvTypeParcel.
  ///
  /// In uz, this message translates to:
  /// **'Posilka'**
  String get drvTypeParcel;

  /// No description provided for @drvTypeTaxi.
  ///
  /// In uz, this message translates to:
  /// **'Taksi'**
  String get drvTypeTaxi;

  /// No description provided for @drvUpdatedAt.
  ///
  /// In uz, this message translates to:
  /// **'Yangilandi: {time}'**
  String drvUpdatedAt(String time);

  /// No description provided for @drvUpload.
  ///
  /// In uz, this message translates to:
  /// **'Yuklash'**
  String get drvUpload;

  /// No description provided for @drvUploadDocuments.
  ///
  /// In uz, this message translates to:
  /// **'Hujjatlarni yuklang'**
  String get drvUploadDocuments;

  /// No description provided for @drvUploadDocumentsHint.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlash tezroq bo\'lishi uchun quyidagi hujjatlarning aniq suratlarini yuklang.'**
  String get drvUploadDocumentsHint;

  /// No description provided for @drvUploadError.
  ///
  /// In uz, this message translates to:
  /// **'Yuklashda xatolik'**
  String get drvUploadError;

  /// No description provided for @drvUploadNew.
  ///
  /// In uz, this message translates to:
  /// **'Yangisini yuklash'**
  String get drvUploadNew;

  /// No description provided for @drvUploadingPercent.
  ///
  /// In uz, this message translates to:
  /// **'Yuklanmoqda... {percent}%'**
  String drvUploadingPercent(String percent);

  /// No description provided for @drvUploadingPercentSem.
  ///
  /// In uz, this message translates to:
  /// **'Yuklanmoqda, {percent} foiz'**
  String drvUploadingPercentSem(String percent);

  /// No description provided for @drvVehicleChangeNote.
  ///
  /// In uz, this message translates to:
  /// **'Menejer tasdiqlaguncha profilingizda hozirgi mashina qoladi. Yangi mashina fotolarini tekshiruv bo\'limidan so\'rashlari mumkin.'**
  String get drvVehicleChangeNote;

  /// No description provided for @drvVehicleChangeTitle.
  ///
  /// In uz, this message translates to:
  /// **'Mashinani almashtirish'**
  String get drvVehicleChangeTitle;

  /// No description provided for @drvVehicleRequestSent.
  ///
  /// In uz, this message translates to:
  /// **'So\'rov yuborildi — menejer tekshiradi'**
  String get drvVehicleRequestSent;

  /// No description provided for @drvVendorPaidAction.
  ///
  /// In uz, this message translates to:
  /// **'Do\'konga {amount} to\'ladim'**
  String drvVendorPaidAction(String amount);

  /// No description provided for @drvVendorPaidDone.
  ///
  /// In uz, this message translates to:
  /// **'Do\'konga to\'landi'**
  String get drvVendorPaidDone;

  /// No description provided for @drvVendorPayFirst.
  ///
  /// In uz, this message translates to:
  /// **'Avval do\'konga to\'lang va tasdiqlang'**
  String get drvVendorPayFirst;

  /// No description provided for @drvVerificationEmptyMessage.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha sizdan hech qanday hujjat yoki surat talab qilinmayapti. Yangi talab paydo bo\'lsa shu yerda ko\'rinadi.'**
  String get drvVerificationEmptyMessage;

  /// No description provided for @drvVerificationEmptyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Talab yo\'q'**
  String get drvVerificationEmptyTitle;

  /// No description provided for @drvVerificationIncomplete.
  ///
  /// In uz, this message translates to:
  /// **'Tekshiruv to\'liq emas — quyidagi talablarni bajaring.'**
  String get drvVerificationIncomplete;

  /// No description provided for @drvVerificationIncompleteShort.
  ///
  /// In uz, this message translates to:
  /// **'Tekshiruv to\'liq emas — talablarni bajaring.'**
  String get drvVerificationIncompleteShort;

  /// No description provided for @drvVerificationTitle.
  ///
  /// In uz, this message translates to:
  /// **'Tekshiruv'**
  String get drvVerificationTitle;

  /// No description provided for @drvView.
  ///
  /// In uz, this message translates to:
  /// **'Ko\'rish'**
  String get drvView;

  /// No description provided for @drvWaitBillingCaption.
  ///
  /// In uz, this message translates to:
  /// **'Jami {elapsed} · {perMinute}/daqiqa'**
  String drvWaitBillingCaption(String elapsed, String perMinute);

  /// No description provided for @drvWaitBillingSem.
  ///
  /// In uz, this message translates to:
  /// **'Kutish haqi {fare}, jami {elapsed} kutildi'**
  String drvWaitBillingSem(String fare, String elapsed);

  /// No description provided for @drvWaitFee.
  ///
  /// In uz, this message translates to:
  /// **'Kutish haqi'**
  String get drvWaitFee;

  /// No description provided for @drvWaitFreeCaption.
  ///
  /// In uz, this message translates to:
  /// **'Keyin {perMinute}/daqiqa'**
  String drvWaitFreeCaption(String perMinute);

  /// No description provided for @drvWaitFreeSem.
  ///
  /// In uz, this message translates to:
  /// **'Bepul kutish tugashiga {remaining} qoldi, keyin {perMinute} har daqiqa uchun'**
  String drvWaitFreeSem(String remaining, String perMinute);

  /// No description provided for @drvWallet.
  ///
  /// In uz, this message translates to:
  /// **'Hamyon'**
  String get drvWallet;

  /// No description provided for @drvWalletAmount.
  ///
  /// In uz, this message translates to:
  /// **'Hamyon: {amount}'**
  String drvWalletAmount(String amount);

  /// No description provided for @drvWeekAmount.
  ///
  /// In uz, this message translates to:
  /// **'Hafta: {amount}'**
  String drvWeekAmount(String amount);

  /// No description provided for @drvWhereMoreOrders.
  ///
  /// In uz, this message translates to:
  /// **'Qayerda buyurtma ko\'p'**
  String get drvWhereMoreOrders;

  /// No description provided for @drvWithdraw.
  ///
  /// In uz, this message translates to:
  /// **'Pul yechish'**
  String get drvWithdraw;

  /// No description provided for @drvWithdrawApproved.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlandi'**
  String get drvWithdrawApproved;

  /// No description provided for @drvWithdrawPaid.
  ///
  /// In uz, this message translates to:
  /// **'To\'landi'**
  String get drvWithdrawPaid;

  /// No description provided for @drvWithdrawPending.
  ///
  /// In uz, this message translates to:
  /// **'Kutilmoqda'**
  String get drvWithdrawPending;

  /// No description provided for @drvWithdrawRequests.
  ///
  /// In uz, this message translates to:
  /// **'Pul yechish so\'rovlari'**
  String get drvWithdrawRequests;

  /// No description provided for @drvYesCancel.
  ///
  /// In uz, this message translates to:
  /// **'Ha, bekor qilaman'**
  String get drvYesCancel;

  /// No description provided for @drvYouKeep.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'lingizga qoladi'**
  String get drvYouKeep;

  /// No description provided for @drvZonesCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} zona'**
  String drvZonesCount(int count);

  /// No description provided for @ernNetFromFares.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'l haqidan sof'**
  String get ernNetFromFares;

  /// No description provided for @ernNetWithTips.
  ///
  /// In uz, this message translates to:
  /// **'Jami sof tushum'**
  String get ernNetWithTips;

  /// No description provided for @ernShiftPass.
  ///
  /// In uz, this message translates to:
  /// **'Smena'**
  String get ernShiftPass;

  /// No description provided for @ernTaxWithheld.
  ///
  /// In uz, this message translates to:
  /// **'Soliq (1%)'**
  String get ernTaxWithheld;

  /// No description provided for @ernTips.
  ///
  /// In uz, this message translates to:
  /// **'Chaqim (komissiyasiz)'**
  String get ernTips;

  /// No description provided for @errBalanceIs.
  ///
  /// In uz, this message translates to:
  /// **'Balans: {balance}'**
  String errBalanceIs(String balance);

  /// No description provided for @errNeedVsBalance.
  ///
  /// In uz, this message translates to:
  /// **'Kerak: {required}, balans: {balance}'**
  String errNeedVsBalance(String required, String balance);

  /// No description provided for @errPriceVsBalance.
  ///
  /// In uz, this message translates to:
  /// **'Narxi: {price}, balans: {balance}'**
  String errPriceVsBalance(String price, String balance);

  /// No description provided for @fmtCurrencySom.
  ///
  /// In uz, this message translates to:
  /// **'{amount} so\'m'**
  String fmtCurrencySom(String amount);

  /// No description provided for @fmtDaysAgo.
  ///
  /// In uz, this message translates to:
  /// **'{days} kun oldin'**
  String fmtDaysAgo(int days);

  /// No description provided for @fmtHours.
  ///
  /// In uz, this message translates to:
  /// **'{hours} soat'**
  String fmtHours(int hours);

  /// No description provided for @fmtHoursAgo.
  ///
  /// In uz, this message translates to:
  /// **'{hours} soat oldin'**
  String fmtHoursAgo(int hours);

  /// No description provided for @fmtHoursMinutes.
  ///
  /// In uz, this message translates to:
  /// **'{hours} soat {minutes} daqiqa'**
  String fmtHoursMinutes(int hours, int minutes);

  /// No description provided for @fmtJustNow.
  ///
  /// In uz, this message translates to:
  /// **'Hozirgina'**
  String get fmtJustNow;

  /// No description provided for @fmtMillionUzs.
  ///
  /// In uz, this message translates to:
  /// **'{value} mln so\'m'**
  String fmtMillionUzs(String value);

  /// No description provided for @fmtMinutes.
  ///
  /// In uz, this message translates to:
  /// **'{minutes} daqiqa'**
  String fmtMinutes(int minutes);

  /// No description provided for @fmtMinutesAgo.
  ///
  /// In uz, this message translates to:
  /// **'{minutes} daqiqa oldin'**
  String fmtMinutesAgo(int minutes);

  /// No description provided for @fmtMonthsShort.
  ///
  /// In uz, this message translates to:
  /// **'yan,fev,mar,apr,may,iyn,iyl,avg,sen,okt,noy,dek'**
  String get fmtMonthsShort;

  /// No description provided for @fmtThousandUzs.
  ///
  /// In uz, this message translates to:
  /// **'{value} ming so\'m'**
  String fmtThousandUzs(String value);

  /// No description provided for @fmtToday.
  ///
  /// In uz, this message translates to:
  /// **'Bugun'**
  String get fmtToday;

  /// No description provided for @fmtTodayAt.
  ///
  /// In uz, this message translates to:
  /// **'Bugun, {time}'**
  String fmtTodayAt(String time);

  /// No description provided for @fmtTomorrow.
  ///
  /// In uz, this message translates to:
  /// **'Ertaga'**
  String get fmtTomorrow;

  /// No description provided for @fmtYesterdayAt.
  ///
  /// In uz, this message translates to:
  /// **'Kecha, {time}'**
  String fmtYesterdayAt(String time);

  /// No description provided for @icAddressFilterClear.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni tozalash'**
  String get icAddressFilterClear;

  /// No description provided for @icAddressFilterDropoff.
  ///
  /// In uz, this message translates to:
  /// **'Tushish manzilim (ixtiyoriy)'**
  String get icAddressFilterDropoff;

  /// No description provided for @icAddressFilterHint.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni tanlasangiz, sizning tomonga boradigan qatnovlar belgilanadi'**
  String get icAddressFilterHint;

  /// No description provided for @icAddressFilterPickup.
  ///
  /// In uz, this message translates to:
  /// **'Olinish manzilim (ixtiyoriy)'**
  String get icAddressFilterPickup;

  /// No description provided for @icAllDistricts.
  ///
  /// In uz, this message translates to:
  /// **'Hamma tumanlar'**
  String get icAllDistricts;

  /// No description provided for @icBasePrice.
  ///
  /// In uz, this message translates to:
  /// **'Qatnov narxi'**
  String get icBasePrice;

  /// No description provided for @icBookTitle.
  ///
  /// In uz, this message translates to:
  /// **'Joy band qilish'**
  String get icBookTitle;

  /// No description provided for @icBooked.
  ///
  /// In uz, this message translates to:
  /// **'Joy band qilindi'**
  String get icBooked;

  /// No description provided for @icBookingRestricted.
  ///
  /// In uz, this message translates to:
  /// **'Ko\'p marta kech bekor qilgansiz yoki kelmagansiz — band vaqtincha yopiq. Qo\'llab-quvvatlash xizmatiga yozing'**
  String get icBookingRestricted;

  /// No description provided for @icCallDriver.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchiga qo\'ng\'iroq'**
  String get icCallDriver;

  /// No description provided for @icCancelBooking.
  ///
  /// In uz, this message translates to:
  /// **'Bandni bekor qilish'**
  String get icCancelBooking;

  /// No description provided for @icCancelConfirmNo.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'q'**
  String get icCancelConfirmNo;

  /// No description provided for @icCancelConfirmTitle.
  ///
  /// In uz, this message translates to:
  /// **'Bandni bekor qilasizmi?'**
  String get icCancelConfirmTitle;

  /// No description provided for @icCancelConfirmYes.
  ///
  /// In uz, this message translates to:
  /// **'Ha, bekor qilish'**
  String get icCancelConfirmYes;

  /// No description provided for @icCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Band bekor qilindi'**
  String get icCancelled;

  /// No description provided for @icChooseOnMap.
  ///
  /// In uz, this message translates to:
  /// **'Xaritadan tanlang'**
  String get icChooseOnMap;

  /// No description provided for @icClassComfort.
  ///
  /// In uz, this message translates to:
  /// **'Comfort'**
  String get icClassComfort;

  /// No description provided for @icClassStart.
  ///
  /// In uz, this message translates to:
  /// **'Start'**
  String get icClassStart;

  /// No description provided for @icConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Band qilish'**
  String get icConfirm;

  /// No description provided for @icDepartsIn.
  ///
  /// In uz, this message translates to:
  /// **'Jo\'nashga {time} qoldi'**
  String icDepartsIn(String time);

  /// No description provided for @icDeparture.
  ///
  /// In uz, this message translates to:
  /// **'Jo\'nash'**
  String get icDeparture;

  /// No description provided for @icDriverPhoneHidden.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi raqami jo\'nashdan 1 soat oldin ochiladi'**
  String get icDriverPhoneHidden;

  /// No description provided for @icDriverUnknown.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi'**
  String get icDriverUnknown;

  /// No description provided for @icDropoff.
  ///
  /// In uz, this message translates to:
  /// **'Tushish joyi'**
  String get icDropoff;

  /// No description provided for @icDropoffFixed.
  ///
  /// In uz, this message translates to:
  /// **'{place} — qat\'iy to\'xtash joyi. Shahar ichiga kirish alohida hisoblanadi.'**
  String icDropoffFixed(String place);

  /// No description provided for @icDrvCancelReasonHint.
  ///
  /// In uz, this message translates to:
  /// **'Sabab (masalan: mashina buzildi)'**
  String get icDrvCancelReasonHint;

  /// No description provided for @icDrvCancelReasonRequired.
  ///
  /// In uz, this message translates to:
  /// **'Sababni yozing'**
  String get icDrvCancelReasonRequired;

  /// No description provided for @icDrvCancelTrip.
  ///
  /// In uz, this message translates to:
  /// **'Qatnovni bekor qilish'**
  String get icDrvCancelTrip;

  /// No description provided for @icDrvCancelTripBody.
  ///
  /// In uz, this message translates to:
  /// **'Barcha yo\'lovchilar bandi bekor qilinadi va ularga xabar boradi. Tez-tez bekor qilish reytingga ta\'sir qiladi.'**
  String get icDrvCancelTripBody;

  /// No description provided for @icDrvClass.
  ///
  /// In uz, this message translates to:
  /// **'Klass'**
  String get icDrvClass;

  /// No description provided for @icDrvComfortUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'Bu yo\'nalishda Comfort narxi yo\'q'**
  String get icDrvComfortUnavailable;

  /// No description provided for @icDrvDeparture.
  ///
  /// In uz, this message translates to:
  /// **'Jo\'nash vaqti'**
  String get icDrvDeparture;

  /// No description provided for @icDrvEntrySubtitle.
  ///
  /// In uz, this message translates to:
  /// **'Qatnov e\'lon qiling — yo\'lovchilar o\'zi yoziladi'**
  String get icDrvEntrySubtitle;

  /// No description provided for @icDrvEntryTitle.
  ///
  /// In uz, this message translates to:
  /// **'Shaharlararo qatnovlarim'**
  String get icDrvEntryTitle;

  /// No description provided for @icDrvInFlight.
  ///
  /// In uz, this message translates to:
  /// **'Qatnovingizda yo\'lovchilar kutmoqda'**
  String get icDrvInFlight;

  /// No description provided for @icDrvMyTripsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Qatnovlarim'**
  String get icDrvMyTripsTitle;

  /// No description provided for @icDrvNewTrip.
  ///
  /// In uz, this message translates to:
  /// **'Yangi qatnov'**
  String get icDrvNewTrip;

  /// No description provided for @icDrvNextTrip.
  ///
  /// In uz, this message translates to:
  /// **'Keyingi qatnov'**
  String get icDrvNextTrip;

  /// No description provided for @icDrvNoTrips.
  ///
  /// In uz, this message translates to:
  /// **'Hali qatnov yo\'q'**
  String get icDrvNoTrips;

  /// No description provided for @icDrvNoTripsHint.
  ///
  /// In uz, this message translates to:
  /// **'Birinchi qatnovingizni e\'lon qiling'**
  String get icDrvNoTripsHint;

  /// No description provided for @icDrvPast.
  ///
  /// In uz, this message translates to:
  /// **'O\'tgan'**
  String get icDrvPast;

  /// No description provided for @icDrvPickDeparture.
  ///
  /// In uz, this message translates to:
  /// **'Sana va vaqtni tanlang'**
  String get icDrvPickDeparture;

  /// No description provided for @icDrvPrice.
  ///
  /// In uz, this message translates to:
  /// **'Narx (yo\'lovchi to\'laydi)'**
  String get icDrvPrice;

  /// No description provided for @icDrvPublish.
  ///
  /// In uz, this message translates to:
  /// **'E\'lon qilish'**
  String get icDrvPublish;

  /// No description provided for @icDrvPublishTitle.
  ///
  /// In uz, this message translates to:
  /// **'Qatnov e\'lon qilish'**
  String get icDrvPublishTitle;

  /// No description provided for @icDrvPublished.
  ///
  /// In uz, this message translates to:
  /// **'Qatnov e\'lon qilindi'**
  String get icDrvPublished;

  /// No description provided for @icDrvRoute.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'nalish'**
  String get icDrvRoute;

  /// No description provided for @icDrvSeats.
  ///
  /// In uz, this message translates to:
  /// **'Joylar soni'**
  String get icDrvSeats;

  /// No description provided for @icDrvSeatsTaken.
  ///
  /// In uz, this message translates to:
  /// **'{taken}/{total} joy band'**
  String icDrvSeatsTaken(int taken, int total);

  /// No description provided for @icDrvTooFar.
  ///
  /// In uz, this message translates to:
  /// **'Qatnov ko\'pi bilan {days} kun oldin e\'lon qilinadi'**
  String icDrvTooFar(int days);

  /// No description provided for @icDrvTooSoon.
  ///
  /// In uz, this message translates to:
  /// **'Jo\'nash kamida {minutes} daqiqadan keyin bo\'lishi kerak'**
  String icDrvTooSoon(int minutes);

  /// No description provided for @icDrvTripCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Qatnov bekor qilindi'**
  String get icDrvTripCancelled;

  /// No description provided for @icDrvUpcoming.
  ///
  /// In uz, this message translates to:
  /// **'Kelgusi'**
  String get icDrvUpcoming;

  /// No description provided for @icDrvWholeCarBooked.
  ///
  /// In uz, this message translates to:
  /// **'Butun mashina band'**
  String get icDrvWholeCarBooked;

  /// No description provided for @icDurationHm.
  ///
  /// In uz, this message translates to:
  /// **'{hours} soat {minutes} daq'**
  String icDurationHm(int hours, int minutes);

  /// No description provided for @icDurationM.
  ///
  /// In uz, this message translates to:
  /// **'{minutes} daq'**
  String icDurationM(int minutes);

  /// No description provided for @icErrAlreadyBooked.
  ///
  /// In uz, this message translates to:
  /// **'Siz bu qatnovda allaqachon joy band qilgansiz'**
  String get icErrAlreadyBooked;

  /// No description provided for @icErrDetourTooLong.
  ///
  /// In uz, this message translates to:
  /// **'Bu qatnov sizning manzilingizga katta aylanma qiladi (+{minutes} daq). Boshqa qatnovni tanlang.'**
  String icErrDetourTooLong(int minutes);

  /// No description provided for @icErrDisabled.
  ///
  /// In uz, this message translates to:
  /// **'Shaharlararo xizmati hozircha o\'chirilgan'**
  String get icErrDisabled;

  /// No description provided for @icErrDriverBusy.
  ///
  /// In uz, this message translates to:
  /// **'Avval faol shahar safarini yakunlang'**
  String get icErrDriverBusy;

  /// No description provided for @icErrGeneric.
  ///
  /// In uz, this message translates to:
  /// **'Amalni bajarib bo\'lmadi. Qayta urinib ko\'ring'**
  String get icErrGeneric;

  /// No description provided for @icErrNotCancellable.
  ///
  /// In uz, this message translates to:
  /// **'Bu bandni endi bekor qilib bo\'lmaydi'**
  String get icErrNotCancellable;

  /// No description provided for @icErrOutOfZone.
  ///
  /// In uz, this message translates to:
  /// **'Bu qatnov sizning tumaningizga bormaydi ({zones}). Boshqa qatnovni tanlang.'**
  String icErrOutOfZone(String zones);

  /// No description provided for @icErrRequestAlreadyOpen.
  ///
  /// In uz, this message translates to:
  /// **'Sizda allaqachon ochiq so\'rov bor — avval uni bekor qiling yoki narxini oshiring'**
  String get icErrRequestAlreadyOpen;

  /// No description provided for @icErrRequestClosed.
  ///
  /// In uz, this message translates to:
  /// **'So\'rov endi ochiq emas: uni boshqa haydovchi oldi yoki muddati tugadi'**
  String get icErrRequestClosed;

  /// No description provided for @icErrRequestNotFound.
  ///
  /// In uz, this message translates to:
  /// **'So\'rov topilmadi'**
  String get icErrRequestNotFound;

  /// No description provided for @icErrSeatsUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'Afsus, bu joylar band bo\'lib qoldi. Ma\'lumot yangilandi.'**
  String get icErrSeatsUnavailable;

  /// No description provided for @icErrServiceNotEnabled.
  ///
  /// In uz, this message translates to:
  /// **'Avval \"Xizmat turlari\" bo\'limida Shaharlararo xizmatini yoqing'**
  String get icErrServiceNotEnabled;

  /// No description provided for @icErrTripActionNotAllowed.
  ///
  /// In uz, this message translates to:
  /// **'Bu amal qatnovning hozirgi holatida mumkin emas'**
  String get icErrTripActionNotAllowed;

  /// No description provided for @icErrTripNotCancellable.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lga chiqqan qatnovni bekor qilib bo\'lmaydi'**
  String get icErrTripNotCancellable;

  /// No description provided for @icErrTripOverlap.
  ///
  /// In uz, this message translates to:
  /// **'Bu vaqtga yaqin (±3 soat) sizda boshqa qatnov bor'**
  String get icErrTripOverlap;

  /// No description provided for @icExtensionDropoffLine.
  ///
  /// In uz, this message translates to:
  /// **'{place} → manzil: {km} km × {price}'**
  String icExtensionDropoffLine(String place, String km, String price);

  /// No description provided for @icExtensionEstimated.
  ///
  /// In uz, this message translates to:
  /// **'taxminiy masofa'**
  String get icExtensionEstimated;

  /// No description provided for @icExtensionHint.
  ///
  /// In uz, this message translates to:
  /// **'{place}dan {maxKm} km gacha · {price}/km qo\'shiladi'**
  String icExtensionHint(String place, String maxKm, String price);

  /// No description provided for @icExtensionPickupLine.
  ///
  /// In uz, this message translates to:
  /// **'Manzil → {place}: {km} km × {price}'**
  String icExtensionPickupLine(String place, String km, String price);

  /// No description provided for @icFitDetour.
  ///
  /// In uz, this message translates to:
  /// **'+{minutes} daq aylanma'**
  String icFitDetour(int minutes);

  /// No description provided for @icFitOtherDistrict.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa tumanga'**
  String get icFitOtherDistrict;

  /// No description provided for @icFitYourWay.
  ///
  /// In uz, this message translates to:
  /// **'Sizning tomonga'**
  String get icFitYourWay;

  /// No description provided for @icFreeCancelUntil.
  ///
  /// In uz, this message translates to:
  /// **'{time} gacha bepul bekor qilish mumkin'**
  String icFreeCancelUntil(String time);

  /// No description provided for @icFrom.
  ///
  /// In uz, this message translates to:
  /// **'Qayerdan'**
  String get icFrom;

  /// No description provided for @icFrontSurchargeLine.
  ///
  /// In uz, this message translates to:
  /// **'Old o\'rindiq ustamasi'**
  String get icFrontSurchargeLine;

  /// No description provided for @icInsideArea.
  ///
  /// In uz, this message translates to:
  /// **'{place} ichida'**
  String icInsideArea(String place);

  /// No description provided for @icKindSeat.
  ///
  /// In uz, this message translates to:
  /// **'Joy'**
  String get icKindSeat;

  /// No description provided for @icKindWholeCar.
  ///
  /// In uz, this message translates to:
  /// **'Butun mashina'**
  String get icKindWholeCar;

  /// No description provided for @icLateCancelWarning.
  ///
  /// In uz, this message translates to:
  /// **'Bepul bekor qilish muddati o\'tgan. Bekor qilish qayd etiladi — ko\'p takrorlansa band qilish cheklanishi mumkin.'**
  String get icLateCancelWarning;

  /// No description provided for @icLoadError.
  ///
  /// In uz, this message translates to:
  /// **'Ma\'lumot yuklanmadi'**
  String get icLoadError;

  /// No description provided for @icMyBookings.
  ///
  /// In uz, this message translates to:
  /// **'Mening bandlarim'**
  String get icMyBookings;

  /// No description provided for @icNoBookings.
  ///
  /// In uz, this message translates to:
  /// **'Hali band qilingan qatnov yo\'q'**
  String get icNoBookings;

  /// No description provided for @icNoRoutes.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha yo\'nalishlar yo\'q'**
  String get icNoRoutes;

  /// No description provided for @icNoSeatsLeft.
  ///
  /// In uz, this message translates to:
  /// **'Joy qolmagan'**
  String get icNoSeatsLeft;

  /// No description provided for @icNoTripsHint.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa kunni tanlab ko\'ring'**
  String get icNoTripsHint;

  /// No description provided for @icNoTripsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Bu kunga qatnov yo\'q'**
  String get icNoTripsTitle;

  /// No description provided for @icOfferedSeatsCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta joy sotuvda'**
  String icOfferedSeatsCount(int count);

  /// No description provided for @icOfferedSeatsHint.
  ///
  /// In uz, this message translates to:
  /// **'Masalan, yoningizga oilangizdan kimdir o\'tirsa, old o\'rindiqni o\'chiring'**
  String get icOfferedSeatsHint;

  /// No description provided for @icOfferedSeatsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Qaysi joylarni sotasiz?'**
  String get icOfferedSeatsTitle;

  /// No description provided for @icOutsideArea.
  ///
  /// In uz, this message translates to:
  /// **'Manzil {place} hududidan tashqarida'**
  String icOutsideArea(String place);

  /// No description provided for @icOutsideExtension.
  ///
  /// In uz, this message translates to:
  /// **'Manzil {place}dan {maxKm} km dan uzoqda'**
  String icOutsideExtension(String place, String maxKm);

  /// No description provided for @icPaymentCash.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov: naqd, haydovchiga'**
  String get icPaymentCash;

  /// No description provided for @icPickAnotherTrip.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa qatnovni yoki manzilni tanlang'**
  String get icPickAnotherTrip;

  /// No description provided for @icPickup.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketish manzili'**
  String get icPickup;

  /// No description provided for @icPlaceAtPoint.
  ///
  /// In uz, this message translates to:
  /// **'{place}da'**
  String icPlaceAtPoint(String place);

  /// No description provided for @icPlaceFromAddress.
  ///
  /// In uz, this message translates to:
  /// **'Manzilimdan'**
  String get icPlaceFromAddress;

  /// No description provided for @icPlaceToAddress.
  ///
  /// In uz, this message translates to:
  /// **'Manzilimgacha'**
  String get icPlaceToAddress;

  /// No description provided for @icPublishDistrictsDestination.
  ///
  /// In uz, this message translates to:
  /// **'Tushirish tumanlari ({place})'**
  String icPublishDistrictsDestination(String place);

  /// No description provided for @icPublishDistrictsHint.
  ///
  /// In uz, this message translates to:
  /// **'Faqat tanlangan tumanlardagi yo\'lovchilar band qila oladi — mashina shahar bo\'ylab tarqalib ketmaydi'**
  String get icPublishDistrictsHint;

  /// No description provided for @icPublishDistrictsOrigin.
  ///
  /// In uz, this message translates to:
  /// **'Olish tumanlari ({place})'**
  String icPublishDistrictsOrigin(String place);

  /// No description provided for @icQuoteDetour.
  ///
  /// In uz, this message translates to:
  /// **'Manzilingiz mashinani +{minutes} daq aylantiradi (ko\'pi bilan {limit} daq)'**
  String icQuoteDetour(int minutes, int limit);

  /// No description provided for @icQuoteFailed.
  ///
  /// In uz, this message translates to:
  /// **'Narxni hisoblab bo\'lmadi'**
  String get icQuoteFailed;

  /// No description provided for @icQuoteLoading.
  ///
  /// In uz, this message translates to:
  /// **'Narx hisoblanmoqda…'**
  String get icQuoteLoading;

  /// No description provided for @icQuoteOutOfZone.
  ///
  /// In uz, this message translates to:
  /// **'Bu qatnov faqat shu tumanlarga boradi: {zones}'**
  String icQuoteOutOfZone(String zones);

  /// No description provided for @icQuoteRetry.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get icQuoteRetry;

  /// No description provided for @icReqAccept.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qilish'**
  String get icReqAccept;

  /// No description provided for @icReqAcceptConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qilish'**
  String get icReqAcceptConfirm;

  /// No description provided for @icReqAcceptNewTripHint.
  ///
  /// In uz, this message translates to:
  /// **'Shu vaqtga yangi qatnov ochiladi; qolgan joylar boshqa yo\'lovchilarga ochiq bo\'ladi.'**
  String get icReqAcceptNewTripHint;

  /// No description provided for @icReqAcceptNoRoom.
  ///
  /// In uz, this message translates to:
  /// **'Joy yetmaydi'**
  String get icReqAcceptNoRoom;

  /// No description provided for @icReqAcceptNoRoomHint.
  ///
  /// In uz, this message translates to:
  /// **'Bu oraliqdagi qatnovingizda joy yetmaydi, shuning uchun so\'rovni qabul qilib bo\'lmaydi.'**
  String get icReqAcceptNoRoomHint;

  /// No description provided for @icReqAcceptOverlap.
  ///
  /// In uz, this message translates to:
  /// **'Bu oraliq boshqa qatnovingiz bilan to\'qnashadi (orada kamida 3 soat bo\'lishi kerak)'**
  String get icReqAcceptOverlap;

  /// No description provided for @icReqAcceptPickTime.
  ///
  /// In uz, this message translates to:
  /// **'Jo\'nash vaqtini tanlang'**
  String get icReqAcceptPickTime;

  /// No description provided for @icReqAcceptPickTrip.
  ///
  /// In uz, this message translates to:
  /// **'Qaysi qatnovingizga qo\'shilsin'**
  String get icReqAcceptPickTrip;

  /// No description provided for @icReqAcceptSlotPassed.
  ///
  /// In uz, this message translates to:
  /// **'Tanlangan vaqt o\'tib ketdi — kechroq vaqtni tanlang'**
  String get icReqAcceptSlotPassed;

  /// No description provided for @icReqAcceptTitle.
  ///
  /// In uz, this message translates to:
  /// **'So\'rovni qabul qilish'**
  String get icReqAcceptTitle;

  /// No description provided for @icReqAcceptTooLate.
  ///
  /// In uz, this message translates to:
  /// **'Bu oraliqqa ulgurib bo\'lmaydi'**
  String get icReqAcceptTooLate;

  /// No description provided for @icReqAcceptedExisting.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchi qatnovingizga qo\'shildi'**
  String get icReqAcceptedExisting;

  /// No description provided for @icReqAcceptedNewTrip.
  ///
  /// In uz, this message translates to:
  /// **'Yangi qatnov ochildi, yo\'lovchi qo\'shildi'**
  String get icReqAcceptedNewTrip;

  /// No description provided for @icReqBoardBonus.
  ///
  /// In uz, this message translates to:
  /// **'shundan qo\'shimcha {amount}'**
  String icReqBoardBonus(String amount);

  /// No description provided for @icReqBoardEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha ochiq so\'rov yo\'q'**
  String get icReqBoardEmpty;

  /// No description provided for @icReqBoardEmptyHint.
  ///
  /// In uz, this message translates to:
  /// **'Yangi so\'rov tushsa, push keladi va ro\'yxat o\'zi yangilanadi'**
  String get icReqBoardEmptyHint;

  /// No description provided for @icReqBoardShort.
  ///
  /// In uz, this message translates to:
  /// **'So\'rovlar'**
  String get icReqBoardShort;

  /// No description provided for @icReqBoardTitle.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchi so\'rovlari'**
  String get icReqBoardTitle;

  /// No description provided for @icReqBonusDecrease.
  ///
  /// In uz, this message translates to:
  /// **'Narxni kamaytirish'**
  String get icReqBonusDecrease;

  /// No description provided for @icReqBonusHint.
  ///
  /// In uz, this message translates to:
  /// **'Ixtiyoriy: haydovchi tezroq topiladi'**
  String get icReqBonusHint;

  /// No description provided for @icReqBonusIncrease.
  ///
  /// In uz, this message translates to:
  /// **'Narxni oshirish'**
  String get icReqBonusIncrease;

  /// No description provided for @icReqBonusTitle.
  ///
  /// In uz, this message translates to:
  /// **'Narxni oshirish'**
  String get icReqBonusTitle;

  /// No description provided for @icReqCancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get icReqCancel;

  /// No description provided for @icReqCancelBody.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchilar uni endi ko\'rmaydi.'**
  String get icReqCancelBody;

  /// No description provided for @icReqCancelConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Ha, bekor qilish'**
  String get icReqCancelConfirm;

  /// No description provided for @icReqCancelKeep.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'q'**
  String get icReqCancelKeep;

  /// No description provided for @icReqCancelTitle.
  ///
  /// In uz, this message translates to:
  /// **'So\'rovni bekor qilasizmi?'**
  String get icReqCancelTitle;

  /// No description provided for @icReqCancelled.
  ///
  /// In uz, this message translates to:
  /// **'So\'rov bekor qilindi'**
  String get icReqCancelled;

  /// No description provided for @icReqCreated.
  ///
  /// In uz, this message translates to:
  /// **'So\'rov yuborildi — haydovchi topilsa xabar beramiz'**
  String get icReqCreated;

  /// No description provided for @icReqCtaSubtitle.
  ///
  /// In uz, this message translates to:
  /// **'So\'rov qoldiring — haydovchilar o\'zlari taklif qiladi'**
  String get icReqCtaSubtitle;

  /// No description provided for @icReqCtaTitle.
  ///
  /// In uz, this message translates to:
  /// **'Mos vaqt topilmadimi?'**
  String get icReqCtaTitle;

  /// No description provided for @icReqFound.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi topildi — band yaratildi'**
  String get icReqFound;

  /// No description provided for @icReqIntro.
  ///
  /// In uz, this message translates to:
  /// **'Mos qatnov topilmasa, so\'rov qoldiring: haydovchilarga xabar boradi va birinchi qabul qilgan haydovchi sizni olib ketadi.'**
  String get icReqIntro;

  /// No description provided for @icReqMineEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha so\'rovlar yo\'q'**
  String get icReqMineEmpty;

  /// No description provided for @icReqMineEmptyHint.
  ///
  /// In uz, this message translates to:
  /// **'Mos qatnov topilmasa, qidiruv ekranidan so\'rov qoldiring'**
  String get icReqMineEmptyHint;

  /// No description provided for @icReqMineTitle.
  ///
  /// In uz, this message translates to:
  /// **'Mening so\'rovlarim'**
  String get icReqMineTitle;

  /// No description provided for @icReqNoTripsHint.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa kunni tanlang yoki so\'rov qoldiring'**
  String get icReqNoTripsHint;

  /// No description provided for @icReqOpenBooking.
  ///
  /// In uz, this message translates to:
  /// **'Bandni ko\'rish'**
  String get icReqOpenBooking;

  /// No description provided for @icReqRaise.
  ///
  /// In uz, this message translates to:
  /// **'Narxni oshirish'**
  String get icReqRaise;

  /// No description provided for @icReqRaiseConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Oshirish'**
  String get icReqRaiseConfirm;

  /// No description provided for @icReqRaiseHint.
  ///
  /// In uz, this message translates to:
  /// **'Narxni faqat oshirish mumkin; yangi narx haydovchilar doskasida darhol ko\'rinadi.'**
  String get icReqRaiseHint;

  /// No description provided for @icReqRaiseTitle.
  ///
  /// In uz, this message translates to:
  /// **'Narxni oshirish'**
  String get icReqRaiseTitle;

  /// No description provided for @icReqRaised.
  ///
  /// In uz, this message translates to:
  /// **'Narx oshirildi'**
  String get icReqRaised;

  /// No description provided for @icReqSeats.
  ///
  /// In uz, this message translates to:
  /// **'{count} joy'**
  String icReqSeats(int count);

  /// No description provided for @icReqStatusAccepted.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qilindi'**
  String get icReqStatusAccepted;

  /// No description provided for @icReqStatusCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilindi'**
  String get icReqStatusCancelled;

  /// No description provided for @icReqStatusExpired.
  ///
  /// In uz, this message translates to:
  /// **'Muddati tugadi'**
  String get icReqStatusExpired;

  /// No description provided for @icReqStatusOpen.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi kutilmoqda'**
  String get icReqStatusOpen;

  /// No description provided for @icReqSubmit.
  ///
  /// In uz, this message translates to:
  /// **'So\'rov qoldirish'**
  String get icReqSubmit;

  /// No description provided for @icReqTitle.
  ///
  /// In uz, this message translates to:
  /// **'So\'rov qoldirish'**
  String get icReqTitle;

  /// No description provided for @icReqWaiting.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchilar ko\'rmoqda'**
  String get icReqWaiting;

  /// No description provided for @icReqWindowFrom.
  ///
  /// In uz, this message translates to:
  /// **'Dan'**
  String get icReqWindowFrom;

  /// No description provided for @icReqWindowHint.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi shu oraliqdagi istalgan vaqtda jo\'naydi. Oraliq tugaguncha haydovchi topilmasa, so\'rov o\'zi yopiladi.'**
  String get icReqWindowHint;

  /// No description provided for @icReqWindowInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Oraliq oxiri boshidan keyin bo\'lishi kerak'**
  String get icReqWindowInvalid;

  /// No description provided for @icReqWindowTitle.
  ///
  /// In uz, this message translates to:
  /// **'Qachon jo\'nash qulay'**
  String get icReqWindowTitle;

  /// No description provided for @icReqWindowTo.
  ///
  /// In uz, this message translates to:
  /// **'Gacha'**
  String get icReqWindowTo;

  /// No description provided for @icReqWindowTooFar.
  ///
  /// In uz, this message translates to:
  /// **'So\'rovni ko\'pi bilan {days} kun oldinga qoldirish mumkin'**
  String icReqWindowTooFar(int days);

  /// No description provided for @icReqWindowTooLong.
  ///
  /// In uz, this message translates to:
  /// **'Oraliq ko\'pi bilan {hours} soat bo\'lishi mumkin'**
  String icReqWindowTooLong(int hours);

  /// No description provided for @icReqWindowTooShort.
  ///
  /// In uz, this message translates to:
  /// **'Oraliq kamida {minutes} daqiqa bo\'lishi kerak'**
  String icReqWindowTooShort(int minutes);

  /// No description provided for @icReqWindowTooSoon.
  ///
  /// In uz, this message translates to:
  /// **'Oraliq juda erta tugaydi — kechroq vaqtni tanlang'**
  String get icReqWindowTooSoon;

  /// No description provided for @icRetry.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get icRetry;

  /// No description provided for @icRunArrived.
  ///
  /// In uz, this message translates to:
  /// **'Yetib keldim'**
  String get icRunArrived;

  /// No description provided for @icRunCall.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'ng\'iroq qilish'**
  String get icRunCall;

  /// No description provided for @icRunCancelledTitle.
  ///
  /// In uz, this message translates to:
  /// **'Qatnov bekor qilingan'**
  String get icRunCancelledTitle;

  /// No description provided for @icRunClose.
  ///
  /// In uz, this message translates to:
  /// **'Yopish'**
  String get icRunClose;

  /// No description provided for @icRunCollectCash.
  ///
  /// In uz, this message translates to:
  /// **'Naqd oling: {amount}'**
  String icRunCollectCash(String amount);

  /// No description provided for @icRunCompletedTitle.
  ///
  /// In uz, this message translates to:
  /// **'Qatnov yakunlandi'**
  String get icRunCompletedTitle;

  /// No description provided for @icRunDepart.
  ///
  /// In uz, this message translates to:
  /// **'Surib yo\'lga chiqing'**
  String get icRunDepart;

  /// No description provided for @icRunDepartHint.
  ///
  /// In uz, this message translates to:
  /// **'Avval har bir yo\'lovchini oling yoki «Kelmadi» deb belgilang'**
  String get icRunDepartHint;

  /// No description provided for @icRunDropOff.
  ///
  /// In uz, this message translates to:
  /// **'Tushirdim'**
  String get icRunDropOff;

  /// No description provided for @icRunEtaFromPrev.
  ///
  /// In uz, this message translates to:
  /// **'~{minutes} daq'**
  String icRunEtaFromPrev(int minutes);

  /// No description provided for @icRunExtension.
  ///
  /// In uz, this message translates to:
  /// **'Shahar ichida +{km} km ({place})'**
  String icRunExtension(String km, String place);

  /// No description provided for @icRunNavigate.
  ///
  /// In uz, this message translates to:
  /// **'Navigatsiya'**
  String get icRunNavigate;

  /// No description provided for @icRunNoBookings.
  ///
  /// In uz, this message translates to:
  /// **'Hali hech kim band qilmagan'**
  String get icRunNoBookings;

  /// No description provided for @icRunNoShow.
  ///
  /// In uz, this message translates to:
  /// **'Kelmadi'**
  String get icRunNoShow;

  /// No description provided for @icRunNoShowBody.
  ///
  /// In uz, this message translates to:
  /// **'Band bekor qilinadi, joy qaytarilmaydi. Yo\'lovchiga qo\'ng\'iroq qilib ko\'rdingizmi?'**
  String get icRunNoShowBody;

  /// No description provided for @icRunNoShowConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Ha, kelmadi'**
  String get icRunNoShowConfirm;

  /// No description provided for @icRunNoShowTitle.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchi kelmadimi?'**
  String get icRunNoShowTitle;

  /// No description provided for @icRunOrderNearest.
  ///
  /// In uz, this message translates to:
  /// **'Eng yaqindan tartib'**
  String get icRunOrderNearest;

  /// No description provided for @icRunOrderOptimized.
  ///
  /// In uz, this message translates to:
  /// **'Eng qisqa yo\'l tartibi · jami ~{minutes} daq'**
  String icRunOrderOptimized(int minutes);

  /// No description provided for @icRunPassengers.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchilar'**
  String get icRunPassengers;

  /// No description provided for @icRunPhoneLater.
  ///
  /// In uz, this message translates to:
  /// **'Raqam jo\'nashga 60 daqiqa qolganda ochiladi'**
  String get icRunPhoneLater;

  /// No description provided for @icRunPickedUp.
  ///
  /// In uz, this message translates to:
  /// **'Olindi'**
  String get icRunPickedUp;

  /// No description provided for @icRunReasonNoBookings.
  ///
  /// In uz, this message translates to:
  /// **'Qatnovda faol yo\'lovchi yo\'q'**
  String get icRunReasonNoBookings;

  /// No description provided for @icRunReasonPending.
  ///
  /// In uz, this message translates to:
  /// **'Hali olinmagan yo\'lovchi bor — oling yoki «Kelmadi» deb belgilang'**
  String get icRunReasonPending;

  /// No description provided for @icRunReasonTooEarly.
  ///
  /// In uz, this message translates to:
  /// **'Yig\'ish jo\'nashdan 60 daqiqa oldin ochiladi'**
  String get icRunReasonTooEarly;

  /// No description provided for @icRunReasonWrongStatus.
  ///
  /// In uz, this message translates to:
  /// **'Qatnov holati o\'zgargan, ro\'yxat yangilandi'**
  String get icRunReasonWrongStatus;

  /// No description provided for @icRunSeats.
  ///
  /// In uz, this message translates to:
  /// **'{count} joy'**
  String icRunSeats(int count);

  /// No description provided for @icRunStartBoarding.
  ///
  /// In uz, this message translates to:
  /// **'Yig\'ishni boshlash'**
  String get icRunStartBoarding;

  /// No description provided for @icRunStartBoardingHint.
  ///
  /// In uz, this message translates to:
  /// **'Jo\'nashdan 60 daqiqa oldin yoki mashina to\'lganda ochiladi'**
  String get icRunStartBoardingHint;

  /// No description provided for @icRunTerminal.
  ///
  /// In uz, this message translates to:
  /// **'Keyin {place}: ~{minutes} daq'**
  String icRunTerminal(String place, int minutes);

  /// No description provided for @icRunTitle.
  ///
  /// In uz, this message translates to:
  /// **'Qatnov'**
  String get icRunTitle;

  /// No description provided for @icRunTotalCash.
  ///
  /// In uz, this message translates to:
  /// **'Jami naqd: {amount}'**
  String icRunTotalCash(String amount);

  /// No description provided for @icRunWholeCar.
  ///
  /// In uz, this message translates to:
  /// **'Butun mashina'**
  String get icRunWholeCar;

  /// No description provided for @icSearchTitle.
  ///
  /// In uz, this message translates to:
  /// **'Shaharlararo'**
  String get icSearchTitle;

  /// No description provided for @icSeatBackLeft.
  ///
  /// In uz, this message translates to:
  /// **'Orqa chap'**
  String get icSeatBackLeft;

  /// No description provided for @icSeatBackMiddle.
  ///
  /// In uz, this message translates to:
  /// **'Orqa o\'rta'**
  String get icSeatBackMiddle;

  /// No description provided for @icSeatBackRight.
  ///
  /// In uz, this message translates to:
  /// **'Orqa o\'ng'**
  String get icSeatBackRight;

  /// No description provided for @icSeatDriver.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi'**
  String get icSeatDriver;

  /// No description provided for @icSeatFree.
  ///
  /// In uz, this message translates to:
  /// **'Bo\'sh'**
  String get icSeatFree;

  /// No description provided for @icSeatFront.
  ///
  /// In uz, this message translates to:
  /// **'Old o\'rindiq'**
  String get icSeatFront;

  /// No description provided for @icSeatMapHint.
  ///
  /// In uz, this message translates to:
  /// **'Bir yoki bir nechta joyni bosing'**
  String get icSeatMapHint;

  /// No description provided for @icSeatMapTitle.
  ///
  /// In uz, this message translates to:
  /// **'O\'rindiqni tanlang'**
  String get icSeatMapTitle;

  /// No description provided for @icSeatNotOffered.
  ///
  /// In uz, this message translates to:
  /// **'Sotilmaydi'**
  String get icSeatNotOffered;

  /// No description provided for @icSeatPickFirst.
  ///
  /// In uz, this message translates to:
  /// **'Avval o\'rindiq tanlang'**
  String get icSeatPickFirst;

  /// No description provided for @icSeatPrice.
  ///
  /// In uz, this message translates to:
  /// **'1 joy — {price}'**
  String icSeatPrice(String price);

  /// No description provided for @icSeatSelected.
  ///
  /// In uz, this message translates to:
  /// **'Tanlangan'**
  String get icSeatSelected;

  /// No description provided for @icSeatSemantic.
  ///
  /// In uz, this message translates to:
  /// **'{seat}, {state}'**
  String icSeatSemantic(String seat, String state);

  /// No description provided for @icSeatSurcharge.
  ///
  /// In uz, this message translates to:
  /// **'+{amount}'**
  String icSeatSurcharge(String amount);

  /// No description provided for @icSeatTaken.
  ///
  /// In uz, this message translates to:
  /// **'Band'**
  String get icSeatTaken;

  /// No description provided for @icSeatTakenRefresh.
  ///
  /// In uz, this message translates to:
  /// **'Bu joyni hozirgina boshqa yo\'lovchi oldi — sxema yangilandi'**
  String get icSeatTakenRefresh;

  /// No description provided for @icSeatsBooked.
  ///
  /// In uz, this message translates to:
  /// **'{count} joy'**
  String icSeatsBooked(int count);

  /// No description provided for @icSeatsChosen.
  ///
  /// In uz, this message translates to:
  /// **'Joylar: {seats}'**
  String icSeatsChosen(String seats);

  /// No description provided for @icSeatsCount.
  ///
  /// In uz, this message translates to:
  /// **'Joylar soni'**
  String get icSeatsCount;

  /// No description provided for @icSeatsDecrease.
  ///
  /// In uz, this message translates to:
  /// **'Joyni kamaytirish'**
  String get icSeatsDecrease;

  /// No description provided for @icSeatsIncrease.
  ///
  /// In uz, this message translates to:
  /// **'Joyni ko\'paytirish'**
  String get icSeatsIncrease;

  /// No description provided for @icSeatsLeft.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta joy bo\'sh'**
  String icSeatsLeft(int count);

  /// No description provided for @icStatusAccepted.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi yig\'ishni boshladi'**
  String get icStatusAccepted;

  /// No description provided for @icStatusArrived.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi keldi'**
  String get icStatusArrived;

  /// No description provided for @icStatusCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilingan'**
  String get icStatusCancelled;

  /// No description provided for @icStatusCompleted.
  ///
  /// In uz, this message translates to:
  /// **'Yakunlandi'**
  String get icStatusCompleted;

  /// No description provided for @icStatusInProgress.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lda'**
  String get icStatusInProgress;

  /// No description provided for @icStatusScheduled.
  ///
  /// In uz, this message translates to:
  /// **'Band qilingan'**
  String get icStatusScheduled;

  /// No description provided for @icSwap.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'nalishni almashtirish'**
  String get icSwap;

  /// No description provided for @icTileSubtitle.
  ///
  /// In uz, this message translates to:
  /// **'Toshkent, Olmaliq, Ohangaron — joy yoki butun mashina'**
  String get icTileSubtitle;

  /// No description provided for @icTileTitle.
  ///
  /// In uz, this message translates to:
  /// **'Shaharlararo'**
  String get icTileTitle;

  /// No description provided for @icTo.
  ///
  /// In uz, this message translates to:
  /// **'Qayerga'**
  String get icTo;

  /// No description provided for @icToday.
  ///
  /// In uz, this message translates to:
  /// **'Bugun'**
  String get icToday;

  /// No description provided for @icTomorrow.
  ///
  /// In uz, this message translates to:
  /// **'Ertaga'**
  String get icTomorrow;

  /// No description provided for @icTotal.
  ///
  /// In uz, this message translates to:
  /// **'Jami'**
  String get icTotal;

  /// No description provided for @icTripBoarding.
  ///
  /// In uz, this message translates to:
  /// **'Yig\'ilmoqda'**
  String get icTripBoarding;

  /// No description provided for @icTripCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Qatnov bekor qilindi'**
  String get icTripCancelled;

  /// No description provided for @icTripCancelledStatus.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilingan'**
  String get icTripCancelledStatus;

  /// No description provided for @icTripCompleted.
  ///
  /// In uz, this message translates to:
  /// **'Yakunlangan'**
  String get icTripCompleted;

  /// No description provided for @icTripDistricts.
  ///
  /// In uz, this message translates to:
  /// **'Tumanlar: {zones}'**
  String icTripDistricts(String zones);

  /// No description provided for @icTripFull.
  ///
  /// In uz, this message translates to:
  /// **'To\'la'**
  String get icTripFull;

  /// No description provided for @icTripInProgress.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lda'**
  String get icTripInProgress;

  /// No description provided for @icTripOpen.
  ///
  /// In uz, this message translates to:
  /// **'Ochiq'**
  String get icTripOpen;

  /// No description provided for @icWholeCarPrice.
  ///
  /// In uz, this message translates to:
  /// **'Butun mashina — {price}'**
  String icWholeCarPrice(String price);

  /// No description provided for @icWholeCarUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'Butun mashina: joylar allaqachon band'**
  String get icWholeCarUnavailable;

  /// No description provided for @incAddPhoto.
  ///
  /// In uz, this message translates to:
  /// **'Foto qo\'shish'**
  String get incAddPhoto;

  /// No description provided for @incAppealAction.
  ///
  /// In uz, this message translates to:
  /// **'E\'tiroz bildirish'**
  String get incAppealAction;

  /// No description provided for @incAppealDeadline.
  ///
  /// In uz, this message translates to:
  /// **'E\'tiroz muddati: {date}'**
  String incAppealDeadline(String date);

  /// No description provided for @incAppealHint.
  ///
  /// In uz, this message translates to:
  /// **'Nega qaror noto\'g\'ri deb hisoblaysiz?'**
  String get incAppealHint;

  /// No description provided for @incAppealOverturned.
  ///
  /// In uz, this message translates to:
  /// **'E\'tiroz qabul qilindi — chora bekor qilindi'**
  String get incAppealOverturned;

  /// No description provided for @incAppealPending.
  ///
  /// In uz, this message translates to:
  /// **'E\'tiroz admin tomonidan ko\'rib chiqilmoqda'**
  String get incAppealPending;

  /// No description provided for @incAppealSent.
  ///
  /// In uz, this message translates to:
  /// **'E\'tirozingiz adminga yuborildi'**
  String get incAppealSent;

  /// No description provided for @incAppealTitle.
  ///
  /// In uz, this message translates to:
  /// **'E\'tiroz'**
  String get incAppealTitle;

  /// No description provided for @incAppealUpheld.
  ///
  /// In uz, this message translates to:
  /// **'E\'tiroz rad etildi — chora o\'z kuchida'**
  String get incAppealUpheld;

  /// No description provided for @incCancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get incCancel;

  /// No description provided for @incCatColdFood.
  ///
  /// In uz, this message translates to:
  /// **'Sovuq ovqat'**
  String get incCatColdFood;

  /// No description provided for @incCatDamagedGoods.
  ///
  /// In uz, this message translates to:
  /// **'Buzilgan tovar'**
  String get incCatDamagedGoods;

  /// No description provided for @incCatDangerousDriving.
  ///
  /// In uz, this message translates to:
  /// **'Xavfli haydash'**
  String get incCatDangerousDriving;

  /// No description provided for @incCatDetour.
  ///
  /// In uz, this message translates to:
  /// **'Aylanma yo\'l'**
  String get incCatDetour;

  /// No description provided for @incCatDidNotPay.
  ///
  /// In uz, this message translates to:
  /// **'To\'lamadi'**
  String get incCatDidNotPay;

  /// No description provided for @incCatDirtyCar.
  ///
  /// In uz, this message translates to:
  /// **'Iflos mashina'**
  String get incCatDirtyCar;

  /// No description provided for @incCatDrunkPassenger.
  ///
  /// In uz, this message translates to:
  /// **'Mast yo\'lovchi'**
  String get incCatDrunkPassenger;

  /// No description provided for @incCatHarassment.
  ///
  /// In uz, this message translates to:
  /// **'Bezorilik / ta\'qib'**
  String get incCatHarassment;

  /// No description provided for @incCatLostCargo.
  ///
  /// In uz, this message translates to:
  /// **'Yuk yo\'qoldi'**
  String get incCatLostCargo;

  /// No description provided for @incCatLowRating.
  ///
  /// In uz, this message translates to:
  /// **'Past baho'**
  String get incCatLowRating;

  /// No description provided for @incCatNoShow.
  ///
  /// In uz, this message translates to:
  /// **'Kelmadi'**
  String get incCatNoShow;

  /// No description provided for @incCatOther.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa'**
  String get incCatOther;

  /// No description provided for @incCatOvercharge.
  ///
  /// In uz, this message translates to:
  /// **'Ortiqcha narx'**
  String get incCatOvercharge;

  /// No description provided for @incCatRatingSignal.
  ///
  /// In uz, this message translates to:
  /// **'Past reyting'**
  String get incCatRatingSignal;

  /// No description provided for @incCatRude.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'pollik'**
  String get incCatRude;

  /// No description provided for @incCatSafety.
  ///
  /// In uz, this message translates to:
  /// **'Xavfsizlikka tahdid'**
  String get incCatSafety;

  /// No description provided for @incCatSmoking.
  ///
  /// In uz, this message translates to:
  /// **'Chekish'**
  String get incCatSmoking;

  /// No description provided for @incCatVehicleDamage.
  ///
  /// In uz, this message translates to:
  /// **'Mashinaga zarar'**
  String get incCatVehicleDamage;

  /// No description provided for @incCatWrongItems.
  ///
  /// In uz, this message translates to:
  /// **'Noto\'g\'ri yoki kam tovar'**
  String get incCatWrongItems;

  /// No description provided for @incCategoryLabel.
  ///
  /// In uz, this message translates to:
  /// **'Nima bo\'ldi?'**
  String get incCategoryLabel;

  /// No description provided for @incClose.
  ///
  /// In uz, this message translates to:
  /// **'Yopish'**
  String get incClose;

  /// No description provided for @incComplainAction.
  ///
  /// In uz, this message translates to:
  /// **'Shikoyat qoldirish'**
  String get incComplainAction;

  /// No description provided for @incDescriptionHint.
  ///
  /// In uz, this message translates to:
  /// **'Batafsil yozing (kamida 3 belgi)'**
  String get incDescriptionHint;

  /// No description provided for @incEmptyAboutMe.
  ///
  /// In uz, this message translates to:
  /// **'Sizga nisbatan chora yo\'q'**
  String get incEmptyAboutMe;

  /// No description provided for @incEmptyAboutMeBody.
  ///
  /// In uz, this message translates to:
  /// **'Ogohlantirish yoki to\'xtatish bo\'lsa, sababi bilan shu yerda ko\'rinadi.'**
  String get incEmptyAboutMeBody;

  /// No description provided for @incEmptyMine.
  ///
  /// In uz, this message translates to:
  /// **'Hali murojaat yo\'q'**
  String get incEmptyMine;

  /// No description provided for @incEmptyMineBody.
  ///
  /// In uz, this message translates to:
  /// **'Safar yoki buyurtmada muammo bo\'lsa, chek yoki buyurtma sahifasidagi «Muammo bor» tugmasini bosing.'**
  String get incEmptyMineBody;

  /// No description provided for @incMyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Murojaatlarim'**
  String get incMyTitle;

  /// No description provided for @incOpenDetails.
  ///
  /// In uz, this message translates to:
  /// **'Batafsil'**
  String get incOpenDetails;

  /// No description provided for @incPhotoCount.
  ///
  /// In uz, this message translates to:
  /// **'Foto: {count}'**
  String incPhotoCount(int count);

  /// No description provided for @incPhotosLabel.
  ///
  /// In uz, this message translates to:
  /// **'Foto (ixtiyoriy, 3 tagacha)'**
  String get incPhotosLabel;

  /// No description provided for @incPickCategory.
  ///
  /// In uz, this message translates to:
  /// **'Sababni tanlang'**
  String get incPickCategory;

  /// No description provided for @incProblemButton.
  ///
  /// In uz, this message translates to:
  /// **'Muammo bor'**
  String get incProblemButton;

  /// No description provided for @incReason.
  ///
  /// In uz, this message translates to:
  /// **'Sabab: {reason}'**
  String incReason(String reason);

  /// No description provided for @incRefunded.
  ///
  /// In uz, this message translates to:
  /// **'Hamyoningizga qaytarildi: {amount}'**
  String incRefunded(String amount);

  /// No description provided for @incRemovePhoto.
  ///
  /// In uz, this message translates to:
  /// **'Fotoni olib tashlash'**
  String get incRemovePhoto;

  /// No description provided for @incReportClient.
  ///
  /// In uz, this message translates to:
  /// **'{client} haqida shikoyat'**
  String incReportClient(String client);

  /// No description provided for @incReportSafetyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Xavfsizlik shikoyati'**
  String get incReportSafetyTitle;

  /// No description provided for @incReportTitle.
  ///
  /// In uz, this message translates to:
  /// **'Muammo haqida xabar'**
  String get incReportTitle;

  /// No description provided for @incResolution.
  ///
  /// In uz, this message translates to:
  /// **'Qaror: {note}'**
  String incResolution(String note);

  /// No description provided for @incSafetyNote.
  ///
  /// In uz, this message translates to:
  /// **'Xavf ostida bo\'lsangiz avval 102 ga qo\'ng\'iroq qiling. Xavfsizlik shikoyatini admin darhol ko\'radi.'**
  String get incSafetyNote;

  /// No description provided for @incSafetySuspended.
  ///
  /// In uz, this message translates to:
  /// **'Xavfsizlik shikoyati — admin ko\'rib chiqquncha ishlash to\'xtatilgan'**
  String get incSafetySuspended;

  /// No description provided for @incSanctionBlock.
  ///
  /// In uz, this message translates to:
  /// **'Hisob bloklandi'**
  String get incSanctionBlock;

  /// No description provided for @incSanctionPenalty.
  ///
  /// In uz, this message translates to:
  /// **'Jarima: {amount}'**
  String incSanctionPenalty(String amount);

  /// No description provided for @incSanctionSuspension.
  ///
  /// In uz, this message translates to:
  /// **'To\'xtatish: {days} kun ({until} gacha)'**
  String incSanctionSuspension(int days, String until);

  /// No description provided for @incSanctionWarning.
  ///
  /// In uz, this message translates to:
  /// **'Ogohlantirish'**
  String get incSanctionWarning;

  /// No description provided for @incSent.
  ///
  /// In uz, this message translates to:
  /// **'Murojaatingiz qabul qilindi. Natijani «Murojaatlarim» bo\'limida ko\'rasiz.'**
  String get incSent;

  /// No description provided for @incSentPhotosFailed.
  ///
  /// In uz, this message translates to:
  /// **'Murojaat qabul qilindi, lekin ba\'zi fotolar yuklanmadi'**
  String get incSentPhotosFailed;

  /// No description provided for @incStatusInvestigating.
  ///
  /// In uz, this message translates to:
  /// **'Ko\'rib chiqilmoqda'**
  String get incStatusInvestigating;

  /// No description provided for @incStatusOpen.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qilindi'**
  String get incStatusOpen;

  /// No description provided for @incStatusRejected.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlanmadi'**
  String get incStatusRejected;

  /// No description provided for @incStatusResolved.
  ///
  /// In uz, this message translates to:
  /// **'Hal qilindi'**
  String get incStatusResolved;

  /// No description provided for @incSubjectCourier.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer'**
  String get incSubjectCourier;

  /// No description provided for @incSubjectLabel.
  ///
  /// In uz, this message translates to:
  /// **'Kim haqida?'**
  String get incSubjectLabel;

  /// No description provided for @incSubjectVendor.
  ///
  /// In uz, this message translates to:
  /// **'Restoran / do\'kon'**
  String get incSubjectVendor;

  /// No description provided for @incSubmit.
  ///
  /// In uz, this message translates to:
  /// **'Yuborish'**
  String get incSubmit;

  /// No description provided for @incSuspendedBanner.
  ///
  /// In uz, this message translates to:
  /// **'Hisobingiz {until} gacha vaqtincha to\'xtatilgan'**
  String incSuspendedBanner(String until);

  /// No description provided for @incSuspendedDialogBody.
  ///
  /// In uz, this message translates to:
  /// **'{until} gacha onlayn chiqa olmaysiz.'**
  String incSuspendedDialogBody(String until);

  /// No description provided for @incSuspendedDialogTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hisob vaqtincha to\'xtatilgan'**
  String get incSuspendedDialogTitle;

  /// No description provided for @incTabAboutMe.
  ///
  /// In uz, this message translates to:
  /// **'Menga nisbatan'**
  String get incTabAboutMe;

  /// No description provided for @incTabMine.
  ///
  /// In uz, this message translates to:
  /// **'Shikoyatlarim'**
  String get incTabMine;

  /// No description provided for @languageRussian.
  ///
  /// In uz, this message translates to:
  /// **'Русский'**
  String get languageRussian;

  /// No description provided for @languageUzbek.
  ///
  /// In uz, this message translates to:
  /// **'O\'zbekcha'**
  String get languageUzbek;

  /// No description provided for @lglBirthDate.
  ///
  /// In uz, this message translates to:
  /// **'Tug\'ilgan sana'**
  String get lglBirthDate;

  /// No description provided for @lglBlockedBannerBody.
  ///
  /// In uz, this message translates to:
  /// **'Huquqiy talablar bajarilmagan: {count} ta'**
  String lglBlockedBannerBody(int count);

  /// No description provided for @lglBlockedBannerTitle.
  ///
  /// In uz, this message translates to:
  /// **'Taksi uchun onlayn chiqa olmaysiz'**
  String get lglBlockedBannerTitle;

  /// No description provided for @lglClose.
  ///
  /// In uz, this message translates to:
  /// **'Yopish'**
  String get lglClose;

  /// No description provided for @lglCourierHint.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer sifatida ishlashni davom ettirish uchun «Xizmat turlari» bo\'limida taksini o\'chiring.'**
  String get lglCourierHint;

  /// No description provided for @lglDocCarrierInsurance.
  ///
  /// In uz, this message translates to:
  /// **'Tashuvchining javobgarlik sug\'urtasi'**
  String get lglDocCarrierInsurance;

  /// No description provided for @lglDocCarrierInsuranceHint.
  ///
  /// In uz, this message translates to:
  /// **'Sug\'urta polisi — amal qilish muddati ko\'rinsin'**
  String get lglDocCarrierInsuranceHint;

  /// No description provided for @lglDocMedicalCheck.
  ///
  /// In uz, this message translates to:
  /// **'Tibbiy ko\'rik ma\'lumotnomasi'**
  String get lglDocMedicalCheck;

  /// No description provided for @lglDocMedicalCheckHint.
  ///
  /// In uz, this message translates to:
  /// **'Yillik tibbiy ko\'rikdan o\'tganingiz haqida'**
  String get lglDocMedicalCheckHint;

  /// No description provided for @lglDocTaxiLicence.
  ///
  /// In uz, this message translates to:
  /// **'Taksi litsenziya varaqasi'**
  String get lglDocTaxiLicence;

  /// No description provided for @lglDocTaxiLicenceHint.
  ///
  /// In uz, this message translates to:
  /// **'Hudud va amal qilish muddati ko\'rinsin'**
  String get lglDocTaxiLicenceHint;

  /// No description provided for @lglDocTechInspection.
  ///
  /// In uz, this message translates to:
  /// **'Yillik texnik ko\'rik'**
  String get lglDocTechInspection;

  /// No description provided for @lglDocTechInspectionHint.
  ///
  /// In uz, this message translates to:
  /// **'Texnik ko\'rik guvohnomasi'**
  String get lglDocTechInspectionHint;

  /// No description provided for @lglDuplicatePinfl.
  ///
  /// In uz, this message translates to:
  /// **'Bu JShShIR boshqa haydovchi profilida ro\'yxatdan o\'tgan'**
  String get lglDuplicatePinfl;

  /// No description provided for @lglDuplicateTin.
  ///
  /// In uz, this message translates to:
  /// **'Bu STIR boshqa haydovchi profilida ro\'yxatdan o\'tgan'**
  String get lglDuplicateTin;

  /// No description provided for @lglEligibleBody.
  ///
  /// In uz, this message translates to:
  /// **'Taksi buyurtmalarini qabul qilishingiz mumkin.'**
  String get lglEligibleBody;

  /// No description provided for @lglEligibleTitle.
  ///
  /// In uz, this message translates to:
  /// **'Barcha talablar bajarilgan'**
  String get lglEligibleTitle;

  /// No description provided for @lglFill.
  ///
  /// In uz, this message translates to:
  /// **'To\'ldirish'**
  String get lglFill;

  /// No description provided for @lglGoOnlineBlockedBody.
  ///
  /// In uz, this message translates to:
  /// **'Taksi uchun quyidagi talablar bajarilmagan:'**
  String get lglGoOnlineBlockedBody;

  /// No description provided for @lglGoOnlineBlockedTitle.
  ///
  /// In uz, this message translates to:
  /// **'Onlayn chiqib bo\'lmadi'**
  String get lglGoOnlineBlockedTitle;

  /// No description provided for @lglIndividualEntrepreneur.
  ///
  /// In uz, this message translates to:
  /// **'YaTT (yakka tadbirkor)'**
  String get lglIndividualEntrepreneur;

  /// No description provided for @lglIntro.
  ///
  /// In uz, this message translates to:
  /// **'Taksi sifatida ishlash uchun Vazirlar Mahkamasining 200-son qarori talablari. Ma\'lumotlar 1% soliq hisoboti va cheklarda ishlatiladi.'**
  String get lglIntro;

  /// No description provided for @lglLegalRequirement.
  ///
  /// In uz, this message translates to:
  /// **'Taksi uchun huquqiy talab'**
  String get lglLegalRequirement;

  /// No description provided for @lglLicenceIssuedAt.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchilik guvohnomasi (B toifa) berilgan sana'**
  String get lglLicenceIssuedAt;

  /// No description provided for @lglLoadFailed.
  ///
  /// In uz, this message translates to:
  /// **'Huquqiy profilni yuklab bo\'lmadi'**
  String get lglLoadFailed;

  /// No description provided for @lglLockedNote.
  ///
  /// In uz, this message translates to:
  /// **'Hujjatingiz tasdiqlangan. JShShIR, STIR, soliq maqomi va tug\'ilgan sanani o\'zgartirish uchun operatorga murojaat qiling.'**
  String get lglLockedNote;

  /// No description provided for @lglMenuSubtitle.
  ///
  /// In uz, this message translates to:
  /// **'Soliq maqomi, JShShIR, litsenziya'**
  String get lglMenuSubtitle;

  /// No description provided for @lglNotEligibleTitle.
  ///
  /// In uz, this message translates to:
  /// **'Bajarilmagan talablar'**
  String get lglNotEligibleTitle;

  /// No description provided for @lglOpenDocuments.
  ///
  /// In uz, this message translates to:
  /// **'Hujjatlarni yuklash'**
  String get lglOpenDocuments;

  /// No description provided for @lglOpenProfile.
  ///
  /// In uz, this message translates to:
  /// **'Huquqiy profilni ochish'**
  String get lglOpenProfile;

  /// No description provided for @lglPinfl.
  ///
  /// In uz, this message translates to:
  /// **'JShShIR (PINFL)'**
  String get lglPinfl;

  /// No description provided for @lglPinflHint.
  ///
  /// In uz, this message translates to:
  /// **'14 ta raqam — pasport yoki ID-kartada'**
  String get lglPinflHint;

  /// No description provided for @lglSave.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get lglSave;

  /// No description provided for @lglSaved.
  ///
  /// In uz, this message translates to:
  /// **'Huquqiy profil saqlandi'**
  String get lglSaved;

  /// No description provided for @lglSelectDate.
  ///
  /// In uz, this message translates to:
  /// **'Sanani tanlang'**
  String get lglSelectDate;

  /// No description provided for @lglSelectRegion.
  ///
  /// In uz, this message translates to:
  /// **'Hududni tanlang'**
  String get lglSelectRegion;

  /// No description provided for @lglSelfEmployed.
  ///
  /// In uz, this message translates to:
  /// **'O\'zini o\'zi band qilgan'**
  String get lglSelfEmployed;

  /// No description provided for @lglStatusBlocking.
  ///
  /// In uz, this message translates to:
  /// **'Taksi uchun onlayn chiqish to\'xtatilgan. Quyidagilarni to\'ldiring.'**
  String get lglStatusBlocking;

  /// No description provided for @lglStatusGrace.
  ///
  /// In uz, this message translates to:
  /// **'{date} dan boshlab majburiy. Hozircha ishlashingiz mumkin.'**
  String lglStatusGrace(String date);

  /// No description provided for @lglStatusWarning.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha ogohlantirish — ishlashingizga to\'sqinlik qilmaydi.'**
  String get lglStatusWarning;

  /// No description provided for @lglTaxStatus.
  ///
  /// In uz, this message translates to:
  /// **'Soliq maqomi'**
  String get lglTaxStatus;

  /// No description provided for @lglTaxiLicenceNumber.
  ///
  /// In uz, this message translates to:
  /// **'Taksi litsenziya varaqasi raqami'**
  String get lglTaxiLicenceNumber;

  /// No description provided for @lglTaxiLicenceRegion.
  ///
  /// In uz, this message translates to:
  /// **'Litsenziya hududi'**
  String get lglTaxiLicenceRegion;

  /// No description provided for @lglTin.
  ///
  /// In uz, this message translates to:
  /// **'STIR (INN)'**
  String get lglTin;

  /// No description provided for @lglTinHintOptional.
  ///
  /// In uz, this message translates to:
  /// **'9 ta raqam — ixtiyoriy'**
  String get lglTinHintOptional;

  /// No description provided for @lglTinHintRequired.
  ///
  /// In uz, this message translates to:
  /// **'9 ta raqam — YaTT uchun majburiy'**
  String get lglTinHintRequired;

  /// No description provided for @lglTitle.
  ///
  /// In uz, this message translates to:
  /// **'Huquqiy profil'**
  String get lglTitle;

  /// No description provided for @lglValPinflFormat.
  ///
  /// In uz, this message translates to:
  /// **'JShShIR 14 ta raqamdan iborat bo\'lishi kerak'**
  String get lglValPinflFormat;

  /// No description provided for @lglValPinflRequired.
  ///
  /// In uz, this message translates to:
  /// **'JShShIR kiriting'**
  String get lglValPinflRequired;

  /// No description provided for @lglValTaxStatusRequired.
  ///
  /// In uz, this message translates to:
  /// **'Soliq maqomini tanlang'**
  String get lglValTaxStatusRequired;

  /// No description provided for @lglValTinFormat.
  ///
  /// In uz, this message translates to:
  /// **'STIR 9 ta raqamdan iborat bo\'lishi kerak'**
  String get lglValTinFormat;

  /// No description provided for @lglValTinRequired.
  ///
  /// In uz, this message translates to:
  /// **'YaTT uchun STIR majburiy'**
  String get lglValTinRequired;

  /// No description provided for @ofrAccept.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qilaman'**
  String get ofrAccept;

  /// No description provided for @ofrAcceptFailed.
  ///
  /// In uz, this message translates to:
  /// **'Saqlab bo\'lmadi. Internetni tekshirib, qayta urinib ko\'ring.'**
  String get ofrAcceptFailed;

  /// No description provided for @ofrDriverTermsLink.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi ofertasi'**
  String get ofrDriverTermsLink;

  /// No description provided for @ofrLater.
  ///
  /// In uz, this message translates to:
  /// **'Keyinroq'**
  String get ofrLater;

  /// No description provided for @ofrLogout.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get ofrLogout;

  /// No description provided for @ofrOutdatedReloaded.
  ///
  /// In uz, this message translates to:
  /// **'Hujjatning yangi tahriri chiqdi — iltimos, qaytadan ko\'rib chiqing.'**
  String get ofrOutdatedReloaded;

  /// No description provided for @ofrPrivacyLink.
  ///
  /// In uz, this message translates to:
  /// **'Maxfiylik siyosati'**
  String get ofrPrivacyLink;

  /// No description provided for @ofrReadFull.
  ///
  /// In uz, this message translates to:
  /// **'To\'liq matnni o\'qish'**
  String get ofrReadFull;

  /// No description provided for @ofrSheetIntro.
  ///
  /// In uz, this message translates to:
  /// **'Davom etish uchun quyidagi hujjatlarni o\'qing va qabul qiling.'**
  String get ofrSheetIntro;

  /// No description provided for @ofrSheetIntroDriver.
  ///
  /// In uz, this message translates to:
  /// **'Onlayn chiqish uchun haydovchi ofertasining joriy tahririni qabul qiling.'**
  String get ofrSheetIntroDriver;

  /// No description provided for @ofrSheetTitleNew.
  ///
  /// In uz, this message translates to:
  /// **'Foydalanish shartlari'**
  String get ofrSheetTitleNew;

  /// No description provided for @ofrSheetTitleUpdated.
  ///
  /// In uz, this message translates to:
  /// **'Shartlar yangilandi'**
  String get ofrSheetTitleUpdated;

  /// No description provided for @ofrTermsLink.
  ///
  /// In uz, this message translates to:
  /// **'Foydalanish shartlari'**
  String get ofrTermsLink;

  /// No description provided for @ofrVendorTermsLink.
  ///
  /// In uz, this message translates to:
  /// **'Sotuvchi shartlari'**
  String get ofrVendorTermsLink;

  /// No description provided for @ofrVersion.
  ///
  /// In uz, this message translates to:
  /// **'Tahrir {version}'**
  String ofrVersion(String version);

  /// No description provided for @ofrWhatChanged.
  ///
  /// In uz, this message translates to:
  /// **'Nima o\'zgardi'**
  String get ofrWhatChanged;

  /// No description provided for @paxAbout.
  ///
  /// In uz, this message translates to:
  /// **'Dastur haqida'**
  String get paxAbout;

  /// No description provided for @paxAddFavorite.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'shish'**
  String get paxAddFavorite;

  /// No description provided for @paxAddStop.
  ///
  /// In uz, this message translates to:
  /// **'To\'xtash qo\'shish'**
  String get paxAddStop;

  /// No description provided for @paxAddressNotFound.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni topib bo\'lmadi'**
  String get paxAddressNotFound;

  /// No description provided for @paxAddressNotFoundHint.
  ///
  /// In uz, this message translates to:
  /// **'Xaritadan aniq joyni belgilang yoki boshqacha yozib ko\'ring'**
  String get paxAddressNotFoundHint;

  /// No description provided for @paxAddressResolveFailed.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni aniqlab bo\'lmadi'**
  String get paxAddressResolveFailed;

  /// No description provided for @paxApproxDistance.
  ///
  /// In uz, this message translates to:
  /// **'taxminan {distance}'**
  String paxApproxDistance(String distance);

  /// No description provided for @paxBack.
  ///
  /// In uz, this message translates to:
  /// **'Orqaga'**
  String get paxBack;

  /// No description provided for @paxCall.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'ng\'iroq'**
  String get paxCall;

  /// No description provided for @paxCallFailed.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'ng\'iroq qilib bo\'lmadi'**
  String get paxCallFailed;

  /// No description provided for @paxCancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get paxCancel;

  /// No description provided for @paxCancelConfirmYes.
  ///
  /// In uz, this message translates to:
  /// **'Ha, bekor qilish'**
  String get paxCancelConfirmYes;

  /// No description provided for @paxCancelFailed.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilib bo\'lmadi'**
  String get paxCancelFailed;

  /// No description provided for @paxCancelFeeWarning.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi sizga vaqt sarfladi: bekor qilsangiz {fee} jarima — u to\'liq haydovchiga o\'tadi. Hamyonda yetmasa, qarz bo\'lib qoladi.'**
  String paxCancelFeeWarning(String fee);

  /// No description provided for @paxCancelFreeUntil.
  ///
  /// In uz, this message translates to:
  /// **'{time} gacha bekor qilish bepul.'**
  String paxCancelFreeUntil(String time);

  /// No description provided for @paxCancelReasonChangedMind.
  ///
  /// In uz, this message translates to:
  /// **'Fikrimni o\'zgartirdim'**
  String get paxCancelReasonChangedMind;

  /// No description provided for @paxCancelReasonHint.
  ///
  /// In uz, this message translates to:
  /// **'Sababni yozing...'**
  String get paxCancelReasonHint;

  /// No description provided for @paxCancelReasonLongWait.
  ///
  /// In uz, this message translates to:
  /// **'Juda uzoq kutdim'**
  String get paxCancelReasonLongWait;

  /// No description provided for @paxCancelReasonOther.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa sabab'**
  String get paxCancelReasonOther;

  /// No description provided for @paxCancelReasonPrompt.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani bekor qilish sababini tanlang:'**
  String get paxCancelReasonPrompt;

  /// No description provided for @paxCancelReasonTitle.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish sababi'**
  String get paxCancelReasonTitle;

  /// No description provided for @paxCancelReasonTooExpensive.
  ///
  /// In uz, this message translates to:
  /// **'Narx juda qimmat'**
  String get paxCancelReasonTooExpensive;

  /// No description provided for @paxCancelScheduleBody.
  ///
  /// In uz, this message translates to:
  /// **'{when} ga rejalashtirilgan safar bekor qilinsinmi?'**
  String paxCancelScheduleBody(String when);

  /// No description provided for @paxCancelScheduleTitle.
  ///
  /// In uz, this message translates to:
  /// **'Rejani bekor qilish'**
  String get paxCancelScheduleTitle;

  /// No description provided for @paxCancelTrip.
  ///
  /// In uz, this message translates to:
  /// **'Safarni bekor qilish'**
  String get paxCancelTrip;

  /// No description provided for @paxCancelTripUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'Safar boshlangan — endi bekor qilib bo\'lmaydi'**
  String get paxCancelTripUnavailable;

  /// No description provided for @paxCancelWithFee.
  ///
  /// In uz, this message translates to:
  /// **'Ha, {fee} to\'layman'**
  String paxCancelWithFee(String fee);

  /// No description provided for @paxCardAutoChargeHint.
  ///
  /// In uz, this message translates to:
  /// **'Safar tugaganda yo\'l haqi {card} kartadan yechiladi.'**
  String paxCardAutoChargeHint(String card);

  /// No description provided for @paxCardChip.
  ///
  /// In uz, this message translates to:
  /// **'Karta •• {lastFour}'**
  String paxCardChip(String lastFour);

  /// No description provided for @paxCardPaymentStartFailed.
  ///
  /// In uz, this message translates to:
  /// **'To\'lovni hozir boshlab bo\'lmadi: {error}. Buyurtma qabul qilindi, safar oxirida to\'lov amalga oshiriladi.'**
  String paxCardPaymentStartFailed(String error);

  /// No description provided for @paxClear.
  ///
  /// In uz, this message translates to:
  /// **'Tozalash'**
  String get paxClear;

  /// No description provided for @paxClose.
  ///
  /// In uz, this message translates to:
  /// **'Yopish'**
  String get paxClose;

  /// No description provided for @paxCoverageWarning.
  ///
  /// In uz, this message translates to:
  /// **'Bu hududda hozircha xizmat ko\'rsatilmaymiz. Eng yaqin xizmat hududi: {area}.'**
  String paxCoverageWarning(String area);

  /// No description provided for @paxCurrentLocation.
  ///
  /// In uz, this message translates to:
  /// **'Joriy joylashuv'**
  String get paxCurrentLocation;

  /// No description provided for @paxDestination.
  ///
  /// In uz, this message translates to:
  /// **'Manzil'**
  String get paxDestination;

  /// No description provided for @paxDetailCar.
  ///
  /// In uz, this message translates to:
  /// **'Mashina'**
  String get paxDetailCar;

  /// No description provided for @paxDetailDate.
  ///
  /// In uz, this message translates to:
  /// **'Sana'**
  String get paxDetailDate;

  /// No description provided for @paxDetailDistance.
  ///
  /// In uz, this message translates to:
  /// **'Masofa'**
  String get paxDetailDistance;

  /// No description provided for @paxDetailDriver.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi'**
  String get paxDetailDriver;

  /// No description provided for @paxDetailDuration.
  ///
  /// In uz, this message translates to:
  /// **'Vaqt'**
  String get paxDetailDuration;

  /// No description provided for @paxDetailFrom.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get paxDetailFrom;

  /// No description provided for @paxDetailPrice.
  ///
  /// In uz, this message translates to:
  /// **'Narx'**
  String get paxDetailPrice;

  /// No description provided for @paxDetailStatus.
  ///
  /// In uz, this message translates to:
  /// **'Holat'**
  String get paxDetailStatus;

  /// No description provided for @paxDone.
  ///
  /// In uz, this message translates to:
  /// **'Tayyor'**
  String get paxDone;

  /// No description provided for @paxDriverAlmostThere.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi deyarli yetib keldi'**
  String get paxDriverAlmostThere;

  /// No description provided for @paxDriverEta.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi {minutes} daqiqada yetib keladi'**
  String paxDriverEta(int minutes);

  /// No description provided for @paxEditProfile.
  ///
  /// In uz, this message translates to:
  /// **'Ma\'lumotlarni tahrirlash'**
  String get paxEditProfile;

  /// No description provided for @paxEnterAddress.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni kiriting'**
  String get paxEnterAddress;

  /// No description provided for @paxEtaHeroAlmost.
  ///
  /// In uz, this message translates to:
  /// **'Yetib kelyapti'**
  String get paxEtaHeroAlmost;

  /// No description provided for @paxEtaHeroAlmostCaption.
  ///
  /// In uz, this message translates to:
  /// **'Chiqishga tayyorlaning'**
  String get paxEtaHeroAlmostCaption;

  /// No description provided for @paxEtaHeroCaption.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi yo\'lda'**
  String get paxEtaHeroCaption;

  /// No description provided for @paxEtaHeroMinutes.
  ///
  /// In uz, this message translates to:
  /// **'{minutes} daq'**
  String paxEtaHeroMinutes(int minutes);

  /// No description provided for @paxExtras.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'shimcha'**
  String get paxExtras;

  /// No description provided for @paxExtrasCount.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'shimcha · {count}'**
  String paxExtrasCount(int count);

  /// No description provided for @paxExtrasListSemantics.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'shimcha talablar: {options}'**
  String paxExtrasListSemantics(String options);

  /// No description provided for @paxExtrasNoneSemantics.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'shimcha talablar: yo\'q'**
  String get paxExtrasNoneSemantics;

  /// No description provided for @paxFavoriteHome.
  ///
  /// In uz, this message translates to:
  /// **'Uy'**
  String get paxFavoriteHome;

  /// No description provided for @paxFavoriteNameHint.
  ///
  /// In uz, this message translates to:
  /// **'Nomi (masalan, Bozor)'**
  String get paxFavoriteNameHint;

  /// No description provided for @paxFavoriteWork.
  ///
  /// In uz, this message translates to:
  /// **'Ish'**
  String get paxFavoriteWork;

  /// No description provided for @paxFirstName.
  ///
  /// In uz, this message translates to:
  /// **'Ism'**
  String get paxFirstName;

  /// No description provided for @paxFirstNameHint.
  ///
  /// In uz, this message translates to:
  /// **'Ismingiz'**
  String get paxFirstNameHint;

  /// No description provided for @paxFrom.
  ///
  /// In uz, this message translates to:
  /// **'Qayerdan'**
  String get paxFrom;

  /// No description provided for @paxFromChangeSemantics.
  ///
  /// In uz, this message translates to:
  /// **'Qayerdan: {address}. O\'zgartirish'**
  String paxFromChangeSemantics(String address);

  /// No description provided for @paxGenericError.
  ///
  /// In uz, this message translates to:
  /// **'Xatolik yuz berdi'**
  String get paxGenericError;

  /// No description provided for @paxHasScheduledTrip.
  ///
  /// In uz, this message translates to:
  /// **'Rejalashtirilgan safar bor'**
  String get paxHasScheduledTrip;

  /// No description provided for @paxHelp.
  ///
  /// In uz, this message translates to:
  /// **'Yordam'**
  String get paxHelp;

  /// No description provided for @paxHighDemand.
  ///
  /// In uz, this message translates to:
  /// **'Talab yuqori'**
  String get paxHighDemand;

  /// No description provided for @paxHistoryEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Sayohat tarixi yo\'q'**
  String get paxHistoryEmpty;

  /// No description provided for @paxHistoryTitle.
  ///
  /// In uz, this message translates to:
  /// **'Sayohat tarixi'**
  String get paxHistoryTitle;

  /// No description provided for @paxInterruptedBody.
  ///
  /// In uz, this message translates to:
  /// **'Safar shu nuqtagacha bo\'lgan narx bilan yakunlandi. Shu joydan yangi taksi chaqiraylikmi?'**
  String get paxInterruptedBody;

  /// No description provided for @paxInterruptedClose.
  ///
  /// In uz, this message translates to:
  /// **'Yopish'**
  String get paxInterruptedClose;

  /// No description provided for @paxInterruptedNewSearch.
  ///
  /// In uz, this message translates to:
  /// **'Shu yerdan yangi taksi'**
  String get paxInterruptedNewSearch;

  /// No description provided for @paxInterruptedTitle.
  ///
  /// In uz, this message translates to:
  /// **'Safar uzildi'**
  String get paxInterruptedTitle;

  /// No description provided for @paxLastName.
  ///
  /// In uz, this message translates to:
  /// **'Familiya'**
  String get paxLastName;

  /// No description provided for @paxLastNameHint.
  ///
  /// In uz, this message translates to:
  /// **'Familiyangiz'**
  String get paxLastNameHint;

  /// No description provided for @paxLocatingAddress.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuv aniqlanmoqda...'**
  String get paxLocatingAddress;

  /// No description provided for @paxLocation.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuv'**
  String get paxLocation;

  /// No description provided for @paxLogout.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get paxLogout;

  /// No description provided for @paxLogoutConfirmBody.
  ///
  /// In uz, this message translates to:
  /// **'Hisobdan chiqmoqchimisiz?'**
  String get paxLogoutConfirmBody;

  /// No description provided for @paxLogoutConfirmTitle.
  ///
  /// In uz, this message translates to:
  /// **'Chiqishni tasdiqlang'**
  String get paxLogoutConfirmTitle;

  /// No description provided for @paxLostItemButton.
  ///
  /// In uz, this message translates to:
  /// **'Buyum qoldirdim'**
  String get paxLostItemButton;

  /// No description provided for @paxLostItemDialogHint.
  ///
  /// In uz, this message translates to:
  /// **'Masalan: qora hamyon, orqa o\'rindiqda'**
  String get paxLostItemDialogHint;

  /// No description provided for @paxLostItemDialogTitle.
  ///
  /// In uz, this message translates to:
  /// **'Nima qoldirdingiz?'**
  String get paxLostItemDialogTitle;

  /// No description provided for @paxLostItemSent.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchiga xabar yuborildi — javobni «Yo\'qolgan buyumlar» bo\'limida ko\'rasiz'**
  String get paxLostItemSent;

  /// No description provided for @paxLostItems.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'qolgan buyumlar'**
  String get paxLostItems;

  /// No description provided for @paxMenu.
  ///
  /// In uz, this message translates to:
  /// **'Menyu'**
  String get paxMenu;

  /// No description provided for @paxMessage.
  ///
  /// In uz, this message translates to:
  /// **'Xabar'**
  String get paxMessage;

  /// No description provided for @paxMeteredRates.
  ///
  /// In uz, this message translates to:
  /// **'Taksometr: {base} + {perKm}/km + {perMin}/daq, kamida {min}. Yakuniy narx bosib o\'tilgan yo\'l va vaqtga qarab safar oxirida hisoblanadi.'**
  String paxMeteredRates(String base, String perKm, String perMin, String min);

  /// No description provided for @paxMeteredTo.
  ///
  /// In uz, this message translates to:
  /// **'Manzilsiz — taksometr bo\'yicha'**
  String get paxMeteredTo;

  /// No description provided for @paxNearbyFreeDrivers.
  ///
  /// In uz, this message translates to:
  /// **'Yaqinda {count} ta bo\'sh haydovchi'**
  String paxNearbyFreeDrivers(int count);

  /// No description provided for @paxNearbyFreeDriversMany.
  ///
  /// In uz, this message translates to:
  /// **'Yaqinda 10 dan ortiq bo\'sh haydovchi'**
  String get paxNearbyFreeDriversMany;

  /// No description provided for @paxNearbyNone.
  ///
  /// In uz, this message translates to:
  /// **'Hozir yaqinda bo\'sh haydovchi yo\'q'**
  String get paxNearbyNone;

  /// No description provided for @paxNearbyNoneHint.
  ///
  /// In uz, this message translates to:
  /// **'Hozir yaqinda bo\'sh haydovchi yo\'q. Buyurtma bersangiz, 3 daqiqa davomida izlaymiz.'**
  String get paxNearbyNoneHint;

  /// No description provided for @paxNo.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'q'**
  String get paxNo;

  /// No description provided for @paxNoDestination.
  ///
  /// In uz, this message translates to:
  /// **'Manzilsiz'**
  String get paxNoDestination;

  /// No description provided for @paxNoDriversBody.
  ///
  /// In uz, this message translates to:
  /// **'Yaqin atrofdagi haydovchilar hozir band. Qayta izlab ko\'ring yoki boshqa tarifni tanlang.'**
  String get paxNoDriversBody;

  /// No description provided for @paxNoDriversClose.
  ///
  /// In uz, this message translates to:
  /// **'Yopish'**
  String get paxNoDriversClose;

  /// No description provided for @paxNoDriversNearby.
  ///
  /// In uz, this message translates to:
  /// **'Yaqin atrofda haydovchi topilmadi'**
  String get paxNoDriversNearby;

  /// No description provided for @paxNoDriversNearbyRetry.
  ///
  /// In uz, this message translates to:
  /// **'Yaqin atrofda haydovchi topilmadi. Birozdan so\'ng qayta urinib ko\'ring.'**
  String get paxNoDriversNearbyRetry;

  /// No description provided for @paxNoDriversOtherTariff.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa tarif'**
  String get paxNoDriversOtherTariff;

  /// No description provided for @paxNoDriversRetry.
  ///
  /// In uz, this message translates to:
  /// **'Qayta izlash'**
  String get paxNoDriversRetry;

  /// No description provided for @paxNoDriversTitle.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi topilmadi'**
  String get paxNoDriversTitle;

  /// No description provided for @paxNoResults.
  ///
  /// In uz, this message translates to:
  /// **'Natija topilmadi'**
  String get paxNoResults;

  /// No description provided for @paxNoTariffs.
  ///
  /// In uz, this message translates to:
  /// **'Tariflar mavjud emas'**
  String get paxNoTariffs;

  /// No description provided for @paxNotifications.
  ///
  /// In uz, this message translates to:
  /// **'Bildirishnomalar'**
  String get paxNotifications;

  /// No description provided for @paxNow.
  ///
  /// In uz, this message translates to:
  /// **'Hozir'**
  String get paxNow;

  /// No description provided for @paxOrderCta.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma'**
  String get paxOrderCta;

  /// No description provided for @paxOrderDetails.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma tafsilotlari'**
  String get paxOrderDetails;

  /// No description provided for @paxOrderMissingRouteOrTariff.
  ///
  /// In uz, this message translates to:
  /// **'Manzil va tarif tanlanmagan'**
  String get paxOrderMissingRouteOrTariff;

  /// No description provided for @paxOutsideServiceArea.
  ///
  /// In uz, this message translates to:
  /// **'Xizmat hududidan tashqarida'**
  String get paxOutsideServiceArea;

  /// No description provided for @paxParcelConfirmReturned.
  ///
  /// In uz, this message translates to:
  /// **'Posilka qaytib keldi'**
  String get paxParcelConfirmReturned;

  /// No description provided for @paxParcelPinHint.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qiluvchiga ayting. Haydovchi posilkani shu kodsiz topshira olmaydi.'**
  String get paxParcelPinHint;

  /// No description provided for @paxParcelPinTitle.
  ///
  /// In uz, this message translates to:
  /// **'Topshirish kodi'**
  String get paxParcelPinTitle;

  /// No description provided for @paxParcelReturnFeeExplain.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov: yetkazish haqi + qaytarish haqi (yetkazish haqining {percent}%)'**
  String paxParcelReturnFeeExplain(int percent);

  /// No description provided for @paxParcelReturningHint.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi posilkani topshira olmadi va uni sizga qaytarmoqda. Posilkani qo\'lingizga olgach, tasdiqlang.'**
  String get paxParcelReturningHint;

  /// No description provided for @paxParcelReturningTitle.
  ///
  /// In uz, this message translates to:
  /// **'Posilka qaytarilmoqda'**
  String get paxParcelReturningTitle;

  /// No description provided for @paxPaymentCard.
  ///
  /// In uz, this message translates to:
  /// **'Karta'**
  String get paxPaymentCard;

  /// No description provided for @paxPaymentCash.
  ///
  /// In uz, this message translates to:
  /// **'Naqd'**
  String get paxPaymentCash;

  /// No description provided for @paxPaymentMethods.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov usullari'**
  String get paxPaymentMethods;

  /// No description provided for @paxPickOnMap.
  ///
  /// In uz, this message translates to:
  /// **'Xaritadan tanlash'**
  String get paxPickOnMap;

  /// No description provided for @paxPickThisPlace.
  ///
  /// In uz, this message translates to:
  /// **'Shu joyni tanlash'**
  String get paxPickThisPlace;

  /// No description provided for @paxPickupPoint.
  ///
  /// In uz, this message translates to:
  /// **'Olish nuqtasi'**
  String get paxPickupPoint;

  /// No description provided for @paxPreciseLocationEnable.
  ///
  /// In uz, this message translates to:
  /// **'Yoqish'**
  String get paxPreciseLocationEnable;

  /// No description provided for @paxPreciseLocationHint.
  ///
  /// In uz, this message translates to:
  /// **'Joylashuv taxminiy — olish nuqtasi ~1 km xato bo\'lishi mumkin. Aniq joylashuvni yoqing.'**
  String get paxPreciseLocationHint;

  /// No description provided for @paxPriceLocked.
  ///
  /// In uz, this message translates to:
  /// **'Narx qotirilgan — safar paytida o\'zgarmaydi.'**
  String get paxPriceLocked;

  /// No description provided for @paxProfileSaved.
  ///
  /// In uz, this message translates to:
  /// **'Ma\'lumotlar saqlandi'**
  String get paxProfileSaved;

  /// No description provided for @paxProfileTitle.
  ///
  /// In uz, this message translates to:
  /// **'Profil'**
  String get paxProfileTitle;

  /// No description provided for @paxRateCloseWithoutTip.
  ///
  /// In uz, this message translates to:
  /// **'Chaqimsiz yopish'**
  String get paxRateCloseWithoutTip;

  /// No description provided for @paxRateCommentHint.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi haqida izoh...'**
  String get paxRateCommentHint;

  /// No description provided for @paxRateHowWasTrip.
  ///
  /// In uz, this message translates to:
  /// **'Safar qanday kechdi?'**
  String get paxRateHowWasTrip;

  /// No description provided for @paxRatePleaseRate.
  ///
  /// In uz, this message translates to:
  /// **'Iltimos, baho bering'**
  String get paxRatePleaseRate;

  /// No description provided for @paxRatePrimaryNoTipSemantics.
  ///
  /// In uz, this message translates to:
  /// **'{action}, chaqimsiz'**
  String paxRatePrimaryNoTipSemantics(String action);

  /// No description provided for @paxRatePrimaryWithTipSemantics.
  ///
  /// In uz, this message translates to:
  /// **'{action}, {amount} chaqim bilan'**
  String paxRatePrimaryWithTipSemantics(String action, String amount);

  /// No description provided for @paxRateSkip.
  ///
  /// In uz, this message translates to:
  /// **'O\'tkazib yuborish'**
  String get paxRateSkip;

  /// No description provided for @paxRateStarSemantics.
  ///
  /// In uz, this message translates to:
  /// **'{count} yulduz'**
  String paxRateStarSemantics(int count);

  /// No description provided for @paxRateThanks.
  ///
  /// In uz, this message translates to:
  /// **'Bahoyingiz uchun rahmat!'**
  String get paxRateThanks;

  /// No description provided for @paxRateTipSent.
  ///
  /// In uz, this message translates to:
  /// **'{amount} chaqim haydovchiga yuborildi. Rahmat!'**
  String paxRateTipSent(String amount);

  /// No description provided for @paxRatingBad.
  ///
  /// In uz, this message translates to:
  /// **'Yomon'**
  String get paxRatingBad;

  /// No description provided for @paxRatingExcellent.
  ///
  /// In uz, this message translates to:
  /// **'Ajoyib!'**
  String get paxRatingExcellent;

  /// No description provided for @paxRatingGood.
  ///
  /// In uz, this message translates to:
  /// **'Yaxshi'**
  String get paxRatingGood;

  /// No description provided for @paxRatingOk.
  ///
  /// In uz, this message translates to:
  /// **'Oddiy'**
  String get paxRatingOk;

  /// No description provided for @paxRatingPickStars.
  ///
  /// In uz, this message translates to:
  /// **'Yulduz tanlang'**
  String get paxRatingPickStars;

  /// No description provided for @paxRatingValue.
  ///
  /// In uz, this message translates to:
  /// **'{rating} reyting'**
  String paxRatingValue(String rating);

  /// No description provided for @paxRatingVeryBad.
  ///
  /// In uz, this message translates to:
  /// **'Juda yomon'**
  String get paxRatingVeryBad;

  /// No description provided for @paxReceiptAddressMissing.
  ///
  /// In uz, this message translates to:
  /// **'Manzil saqlanmagan'**
  String get paxReceiptAddressMissing;

  /// No description provided for @paxReceiptCopySemantics.
  ///
  /// In uz, this message translates to:
  /// **'Chek matnini nusxalash'**
  String get paxReceiptCopySemantics;

  /// No description provided for @paxReceiptDiscount.
  ///
  /// In uz, this message translates to:
  /// **'Chegirma'**
  String get paxReceiptDiscount;

  /// No description provided for @paxReceiptDiscountWithCode.
  ///
  /// In uz, this message translates to:
  /// **'Chegirma ({code})'**
  String paxReceiptDiscountWithCode(String code);

  /// No description provided for @paxReceiptDropoff.
  ///
  /// In uz, this message translates to:
  /// **'Tushish'**
  String get paxReceiptDropoff;

  /// No description provided for @paxReceiptDuration.
  ///
  /// In uz, this message translates to:
  /// **'Davomiyligi'**
  String get paxReceiptDuration;

  /// No description provided for @paxReceiptFareBreakdown.
  ///
  /// In uz, this message translates to:
  /// **'Narx tarkibi'**
  String get paxReceiptFareBreakdown;

  /// No description provided for @paxReceiptForbiddenBody.
  ///
  /// In uz, this message translates to:
  /// **'Chekni faqat safar yo\'lovchisi, tayinlangan haydovchi yoki menejer ko\'ra oladi.'**
  String get paxReceiptForbiddenBody;

  /// No description provided for @paxReceiptForbiddenTitle.
  ///
  /// In uz, this message translates to:
  /// **'Bu chek sizga tegishli emas'**
  String get paxReceiptForbiddenTitle;

  /// No description provided for @paxReceiptGrandTotal.
  ///
  /// In uz, this message translates to:
  /// **'Yakuniy'**
  String get paxReceiptGrandTotal;

  /// No description provided for @paxReceiptLoading.
  ///
  /// In uz, this message translates to:
  /// **'Chek yuklanmoqda'**
  String get paxReceiptLoading;

  /// No description provided for @paxReceiptNoBreakdown.
  ///
  /// In uz, this message translates to:
  /// **'Bu safar uchun narx tarkibi saqlanmagan. Quyida faqat yakuniy hisob ko\'rsatilgan.'**
  String get paxReceiptNoBreakdown;

  /// No description provided for @paxReceiptNoPaymentInfo.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov ma\'lumoti saqlanmagan.'**
  String get paxReceiptNoPaymentInfo;

  /// No description provided for @paxReceiptOrderNumber.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma № {number}'**
  String paxReceiptOrderNumber(String number);

  /// No description provided for @paxReceiptOrderNumberLabel.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma raqami'**
  String get paxReceiptOrderNumberLabel;

  /// No description provided for @paxReceiptParseError.
  ///
  /// In uz, this message translates to:
  /// **'Chek ma\'lumotlari o\'qilmadi'**
  String get paxReceiptParseError;

  /// No description provided for @paxReceiptPayment.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov'**
  String get paxReceiptPayment;

  /// No description provided for @paxReceiptPaymentMethod.
  ///
  /// In uz, this message translates to:
  /// **'Usul'**
  String get paxReceiptPaymentMethod;

  /// No description provided for @paxReceiptPaymentStatus.
  ///
  /// In uz, this message translates to:
  /// **'Holati'**
  String get paxReceiptPaymentStatus;

  /// No description provided for @paxReceiptPickup.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketish'**
  String get paxReceiptPickup;

  /// No description provided for @paxReceiptService.
  ///
  /// In uz, this message translates to:
  /// **'Xizmat'**
  String get paxReceiptService;

  /// No description provided for @paxReceiptStop.
  ///
  /// In uz, this message translates to:
  /// **'To\'xtash {index}'**
  String paxReceiptStop(int index);

  /// No description provided for @paxReceiptSubtotal.
  ///
  /// In uz, this message translates to:
  /// **'Jami'**
  String get paxReceiptSubtotal;

  /// No description provided for @paxReceiptTariff.
  ///
  /// In uz, this message translates to:
  /// **'Tarif'**
  String get paxReceiptTariff;

  /// No description provided for @paxReceiptTextCopied.
  ///
  /// In uz, this message translates to:
  /// **'Chek matni nusxalandi'**
  String get paxReceiptTextCopied;

  /// No description provided for @paxReceiptTip.
  ///
  /// In uz, this message translates to:
  /// **'Chaqim'**
  String get paxReceiptTip;

  /// No description provided for @paxReceiptTipHint.
  ///
  /// In uz, this message translates to:
  /// **'Komissiyasiz — to\'liq haydovchiga'**
  String get paxReceiptTipHint;

  /// No description provided for @paxReceiptTitle.
  ///
  /// In uz, this message translates to:
  /// **'Safar cheki'**
  String get paxReceiptTitle;

  /// No description provided for @paxReceiptUnpaid.
  ///
  /// In uz, this message translates to:
  /// **'To\'lanmagan qoldiq: {amount}. Hamyonni to\'ldiring — qarz yangi buyurtma berishni to\'sib qo\'yadi.'**
  String paxReceiptUnpaid(String amount);

  /// No description provided for @paxReceiptWaitingNote.
  ///
  /// In uz, this message translates to:
  /// **'Kutish haqi belgilangan narxga kirmaydi: bepul daqiqalardan keyin har boshlangan daqiqa alohida qo\'shiladi.'**
  String get paxReceiptWaitingNote;

  /// No description provided for @paxRecentPlaces.
  ///
  /// In uz, this message translates to:
  /// **'Oxirgi manzillar'**
  String get paxRecentPlaces;

  /// No description provided for @paxReferralApplied.
  ///
  /// In uz, this message translates to:
  /// **'Referral kodi qo\'llandi!'**
  String get paxReferralApplied;

  /// No description provided for @paxReferralAppliedBanner.
  ///
  /// In uz, this message translates to:
  /// **'Referral kodi muvaffaqiyatli qo\'llandi'**
  String get paxReferralAppliedBanner;

  /// No description provided for @paxReferralApply.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'llash'**
  String get paxReferralApply;

  /// No description provided for @paxReferralCardHint.
  ///
  /// In uz, this message translates to:
  /// **'Do\'stingiz ilovaga birinchi safarida ushbu kodni kiritsa, ikkovingiz ham bonus olasiz'**
  String get paxReferralCardHint;

  /// No description provided for @paxReferralCodeCopied.
  ///
  /// In uz, this message translates to:
  /// **'Kod nusxalandi'**
  String get paxReferralCodeCopied;

  /// No description provided for @paxReferralCopy.
  ///
  /// In uz, this message translates to:
  /// **'Nusxalash'**
  String get paxReferralCopy;

  /// No description provided for @paxReferralEnterCode.
  ///
  /// In uz, this message translates to:
  /// **'Kodni kiriting'**
  String get paxReferralEnterCode;

  /// No description provided for @paxReferralEnterFriendCode.
  ///
  /// In uz, this message translates to:
  /// **'Do\'stingizning kodini kiriting'**
  String get paxReferralEnterFriendCode;

  /// No description provided for @paxReferralErrAlreadyApplied.
  ///
  /// In uz, this message translates to:
  /// **'Sizda allaqachon referral kodi qo\'llangan'**
  String get paxReferralErrAlreadyApplied;

  /// No description provided for @paxReferralErrInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Bunday referral kod topilmadi'**
  String get paxReferralErrInvalid;

  /// No description provided for @paxReferralErrOwnCode.
  ///
  /// In uz, this message translates to:
  /// **'O\'zingizning kodingizni qo\'llay olmaysiz'**
  String get paxReferralErrOwnCode;

  /// No description provided for @paxReferralInvitedCount.
  ///
  /// In uz, this message translates to:
  /// **'Taklif qilinganlar'**
  String get paxReferralInvitedCount;

  /// No description provided for @paxReferralShare.
  ///
  /// In uz, this message translates to:
  /// **'Ulashish'**
  String get paxReferralShare;

  /// No description provided for @paxReferralShareCopied.
  ///
  /// In uz, this message translates to:
  /// **'Taklif matni nusxalandi — do\'stingizga yuboring'**
  String get paxReferralShareCopied;

  /// No description provided for @paxReferralShareMessage.
  ///
  /// In uz, this message translates to:
  /// **'Angren Taxi\'ga taklif qilaman! Ro\'yxatdan o\'tishda mening kodimni kiriting: {code}'**
  String paxReferralShareMessage(String code);

  /// No description provided for @paxReferralTitle.
  ///
  /// In uz, this message translates to:
  /// **'Do\'stlarni taklif qilish'**
  String get paxReferralTitle;

  /// No description provided for @paxReferralTotalBonus.
  ///
  /// In uz, this message translates to:
  /// **'Jami bonus'**
  String get paxReferralTotalBonus;

  /// No description provided for @paxReferralYourCode.
  ///
  /// In uz, this message translates to:
  /// **'SIZNING REFERRAL KODINGIZ'**
  String get paxReferralYourCode;

  /// No description provided for @paxRemoveStop.
  ///
  /// In uz, this message translates to:
  /// **'To\'xtashni olib tashlash'**
  String get paxRemoveStop;

  /// No description provided for @paxRepeatRide.
  ///
  /// In uz, this message translates to:
  /// **'Safarni takrorlash'**
  String get paxRepeatRide;

  /// No description provided for @paxResolvingAddress.
  ///
  /// In uz, this message translates to:
  /// **'Manzil aniqlanmoqda...'**
  String get paxResolvingAddress;

  /// No description provided for @paxRouteLoading.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'nalish yuklanmoqda...'**
  String get paxRouteLoading;

  /// No description provided for @paxSafetyCheckCountdown.
  ///
  /// In uz, this message translates to:
  /// **'Javob bo\'lmasa, {time} dan keyin dispetcherga xabar beriladi'**
  String paxSafetyCheckCountdown(String time);

  /// No description provided for @paxSafetyCheckEscalated.
  ///
  /// In uz, this message translates to:
  /// **'Dispetcherga xabar berildi'**
  String get paxSafetyCheckEscalated;

  /// No description provided for @paxSafetyCheckHelp.
  ///
  /// In uz, this message translates to:
  /// **'Yordam kerak'**
  String get paxSafetyCheckHelp;

  /// No description provided for @paxSafetyCheckLongStop.
  ///
  /// In uz, this message translates to:
  /// **'Mashina uzoq vaqtdan beri to\'xtab turibdi.'**
  String get paxSafetyCheckLongStop;

  /// No description provided for @paxSafetyCheckOk.
  ///
  /// In uz, this message translates to:
  /// **'Ha, hammasi yaxshi'**
  String get paxSafetyCheckOk;

  /// No description provided for @paxSafetyCheckRouteDeviation.
  ///
  /// In uz, this message translates to:
  /// **'Mashina manzildan uzoqlashmoqda.'**
  String get paxSafetyCheckRouteDeviation;

  /// No description provided for @paxSafetyCheckSignalLost.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi bilan aloqa uzildi.'**
  String get paxSafetyCheckSignalLost;

  /// No description provided for @paxSafetyCheckTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hammasi joyidami?'**
  String get paxSafetyCheckTitle;

  /// No description provided for @paxSave.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get paxSave;

  /// No description provided for @paxSaveAddress.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni saqlash'**
  String get paxSaveAddress;

  /// No description provided for @paxSaveAddressFailed.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni saqlab bo\'lmadi'**
  String get paxSaveAddressFailed;

  /// No description provided for @paxSavedAddresses.
  ///
  /// In uz, this message translates to:
  /// **'Saqlangan manzillar'**
  String get paxSavedAddresses;

  /// No description provided for @paxSavedPlaces.
  ///
  /// In uz, this message translates to:
  /// **'Saqlangan joylar'**
  String get paxSavedPlaces;

  /// No description provided for @paxScheduleCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Reja bekor qilindi'**
  String get paxScheduleCancelled;

  /// No description provided for @paxScheduleCta.
  ///
  /// In uz, this message translates to:
  /// **'Rejalashtirish'**
  String get paxScheduleCta;

  /// No description provided for @paxScheduleHint.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi belgilangan vaqtdan 10 daqiqa oldin qidiriladi. Narx hozir qotiriladi va o\'zgarmaydi.'**
  String get paxScheduleHint;

  /// No description provided for @paxScheduleNoSlots.
  ///
  /// In uz, this message translates to:
  /// **'Bu kun uchun vaqt qolmadi — keyingi kunni tanlang.'**
  String get paxScheduleNoSlots;

  /// No description provided for @paxScheduleOrderNow.
  ///
  /// In uz, this message translates to:
  /// **'Hozir buyurtma qilaman'**
  String get paxScheduleOrderNow;

  /// No description provided for @paxSchedulePickTime.
  ///
  /// In uz, this message translates to:
  /// **'Vaqtni tanlang'**
  String get paxSchedulePickTime;

  /// No description provided for @paxScheduleTitle.
  ///
  /// In uz, this message translates to:
  /// **'Safarni rejalashtirish'**
  String get paxScheduleTitle;

  /// No description provided for @paxScheduledEmptyBody.
  ///
  /// In uz, this message translates to:
  /// **'Tarif ekranida vaqtni belgilab, safarni oldindan buyurtma qilishingiz mumkin.'**
  String get paxScheduledEmptyBody;

  /// No description provided for @paxScheduledEmptyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Rejalashtirilgan safarlar yo\'q'**
  String get paxScheduledEmptyTitle;

  /// No description provided for @paxScheduledPriceNote.
  ///
  /// In uz, this message translates to:
  /// **'Narx hozir qotiriladi va safar kunida o\'zgarmaydi — kutish haqi bundan tashqari. Haydovchi belgilangan vaqtdan 10 daqiqa oldin qidiriladi.'**
  String get paxScheduledPriceNote;

  /// No description provided for @paxScheduledTripsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Rejalashtirilgan safarlar'**
  String get paxScheduledTripsTitle;

  /// No description provided for @paxSearchAddressHint.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni qidiring...'**
  String get paxSearchAddressHint;

  /// No description provided for @paxSearchAddressSemantics.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni qidiring'**
  String get paxSearchAddressSemantics;

  /// No description provided for @paxSearchElapsed.
  ///
  /// In uz, this message translates to:
  /// **'Izlanmoqda · {time}'**
  String paxSearchElapsed(String time);

  /// No description provided for @paxSearchPlaceHint.
  ///
  /// In uz, this message translates to:
  /// **'Ko\'cha, mahalla, joy nomi...'**
  String get paxSearchPlaceHint;

  /// No description provided for @paxSearchStageBusy.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha hamma band — izlashda davom etamiz'**
  String get paxSearchStageBusy;

  /// No description provided for @paxSearchStageNearby.
  ///
  /// In uz, this message translates to:
  /// **'Yaqin atrofdagi haydovchilar tekshirilmoqda'**
  String get paxSearchStageNearby;

  /// No description provided for @paxSearchStageWiden.
  ///
  /// In uz, this message translates to:
  /// **'Qidiruv hududi kengaytirilmoqda'**
  String get paxSearchStageWiden;

  /// No description provided for @paxSeats.
  ///
  /// In uz, this message translates to:
  /// **'{count} o\'rin'**
  String paxSeats(int count);

  /// No description provided for @paxSend.
  ///
  /// In uz, this message translates to:
  /// **'Yuborish'**
  String get paxSend;

  /// No description provided for @paxShareTripCopied.
  ///
  /// In uz, this message translates to:
  /// **'Safar ma\'lumoti nusxalandi'**
  String get paxShareTripCopied;

  /// No description provided for @paxShareTripDriver.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi: {name}, {car}'**
  String paxShareTripDriver(String name, String car);

  /// No description provided for @paxShareTripFrom.
  ///
  /// In uz, this message translates to:
  /// **'Qayerdan: {address}'**
  String paxShareTripFrom(String address);

  /// No description provided for @paxShareTripHeader.
  ///
  /// In uz, this message translates to:
  /// **'Angren Taxi — safarim'**
  String get paxShareTripHeader;

  /// No description provided for @paxShareTripStatus.
  ///
  /// In uz, this message translates to:
  /// **'Holat: {status}'**
  String paxShareTripStatus(String status);

  /// No description provided for @paxShareTripTo.
  ///
  /// In uz, this message translates to:
  /// **'Qayerga: {address}'**
  String paxShareTripTo(String address);

  /// No description provided for @paxSomSuffix.
  ///
  /// In uz, this message translates to:
  /// **'so\'m'**
  String get paxSomSuffix;

  /// No description provided for @paxSosAlertDispatchers.
  ///
  /// In uz, this message translates to:
  /// **'Dispetcherlarga xabar berish'**
  String get paxSosAlertDispatchers;

  /// No description provided for @paxSosBody.
  ///
  /// In uz, this message translates to:
  /// **'Xavfsizligingiz biz uchun muhim. Kerak bo\'lsa, quyidagi tugmalardan birini bosing.'**
  String get paxSosBody;

  /// No description provided for @paxSosDispatchersAlerted.
  ///
  /// In uz, this message translates to:
  /// **'Dispetcherlarga xabar yuborildi'**
  String get paxSosDispatchersAlerted;

  /// No description provided for @paxSosEmergencyCall.
  ///
  /// In uz, this message translates to:
  /// **'Favqulodda chaqiruv (102/103)'**
  String get paxSosEmergencyCall;

  /// No description provided for @paxSosSemantics.
  ///
  /// In uz, this message translates to:
  /// **'SOS — favqulodda yordam'**
  String get paxSosSemantics;

  /// No description provided for @paxSosTitle.
  ///
  /// In uz, this message translates to:
  /// **'Favqulodda yordam'**
  String get paxSosTitle;

  /// No description provided for @paxStop.
  ///
  /// In uz, this message translates to:
  /// **'To\'xtash'**
  String get paxStop;

  /// No description provided for @paxStopPoint.
  ///
  /// In uz, this message translates to:
  /// **'To\'xtash nuqtasi'**
  String get paxStopPoint;

  /// No description provided for @paxSurgeNotice.
  ///
  /// In uz, this message translates to:
  /// **'Hozir talab yuqori — narx {multiplier}x. Bir necha daqiqadan keyin arzonlashishi mumkin.'**
  String paxSurgeNotice(String multiplier);

  /// No description provided for @paxTariffWaitingNote.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi kelgach {freeMinutes} daqiqa kutish bepul, keyin har boshlangan daqiqa uchun {perMinute}. Bu haq ko\'rsatilgan narxdan alohida qo\'shiladi.'**
  String paxTariffWaitingNote(int freeMinutes, String perMinute);

  /// No description provided for @paxTipAlreadyGiven.
  ///
  /// In uz, this message translates to:
  /// **'Bu safar uchun chaqim allaqachon berilgan.'**
  String get paxTipAlreadyGiven;

  /// No description provided for @paxTipExplainer.
  ///
  /// In uz, this message translates to:
  /// **'Summa to\'liq haydovchiga o\'tadi — komissiya ushlanmaydi. Hamyoningizdan yechiladi.'**
  String get paxTipExplainer;

  /// No description provided for @paxTipInsufficientFunds.
  ///
  /// In uz, this message translates to:
  /// **'Hamyonda mablag\' yetarli emas. Hamyonni to\'ldiring yoki kichikroq summa tanlang.'**
  String get paxTipInsufficientFunds;

  /// No description provided for @paxTipNotYourTrip.
  ///
  /// In uz, this message translates to:
  /// **'Bu safar sizga tegishli emas.'**
  String get paxTipNotYourTrip;

  /// No description provided for @paxTipOptional.
  ///
  /// In uz, this message translates to:
  /// **'Ixtiyoriy'**
  String get paxTipOptional;

  /// No description provided for @paxTipOther.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa'**
  String get paxTipOther;

  /// No description provided for @paxTipRangeError.
  ///
  /// In uz, this message translates to:
  /// **'Chaqim {min} dan {max}gacha bo\'lishi kerak'**
  String paxTipRangeError(String min, String max);

  /// No description provided for @paxTipTitle.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchiga chaqim'**
  String get paxTipTitle;

  /// No description provided for @paxTo.
  ///
  /// In uz, this message translates to:
  /// **'Qayerga'**
  String get paxTo;

  /// No description provided for @paxTripOptionsFeeNote.
  ///
  /// In uz, this message translates to:
  /// **'Tanlangan opsiyalar uchun {amount} narxga qo\'shiladi.'**
  String paxTripOptionsFeeNote(String amount);

  /// No description provided for @paxTripOptionsHint.
  ///
  /// In uz, this message translates to:
  /// **'Faqat shu talablarni bajara oladigan haydovchi qidiriladi — bu biroz ko\'proq vaqt olishi mumkin.'**
  String get paxTripOptionsHint;

  /// No description provided for @paxTripOptionsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'shimcha talablar'**
  String get paxTripOptionsTitle;

  /// No description provided for @paxTripScheduled.
  ///
  /// In uz, this message translates to:
  /// **'Safar rejalashtirildi'**
  String get paxTripScheduled;

  /// No description provided for @paxTripTimeSemantics.
  ///
  /// In uz, this message translates to:
  /// **'Safar vaqti: {time}'**
  String paxTripTimeSemantics(String time);

  /// No description provided for @paxTripsStat.
  ///
  /// In uz, this message translates to:
  /// **'Sayohatlar'**
  String get paxTripsStat;

  /// No description provided for @paxUnknownAddress.
  ///
  /// In uz, this message translates to:
  /// **'Noma\'lum manzil'**
  String get paxUnknownAddress;

  /// No description provided for @paxUpcomingTrip.
  ///
  /// In uz, this message translates to:
  /// **'Kelgusi safar: {when}'**
  String paxUpcomingTrip(String when);

  /// No description provided for @paxUserFallback.
  ///
  /// In uz, this message translates to:
  /// **'Foydalanuvchi'**
  String get paxUserFallback;

  /// No description provided for @paxWaitingFree.
  ///
  /// In uz, this message translates to:
  /// **'Bepul kutish'**
  String get paxWaitingFree;

  /// No description provided for @paxWaitingFreeCaption.
  ///
  /// In uz, this message translates to:
  /// **'Keyin {perMinute}/daqiqa, safar narxiga qo\'shiladi'**
  String paxWaitingFreeCaption(String perMinute);

  /// No description provided for @paxWaitingFreeSemantics.
  ///
  /// In uz, this message translates to:
  /// **'Bepul kutish tugashiga {remaining} qoldi, keyin har daqiqa uchun {perMinute} safar narxiga qo\'shiladi'**
  String paxWaitingFreeSemantics(String remaining, String perMinute);

  /// No description provided for @paxWaitingPaid.
  ///
  /// In uz, this message translates to:
  /// **'Kutish haqi'**
  String get paxWaitingPaid;

  /// No description provided for @paxWaitingPaidCaption.
  ///
  /// In uz, this message translates to:
  /// **'Jami {elapsed} · safar narxiga qo\'shiladi'**
  String paxWaitingPaidCaption(String elapsed);

  /// No description provided for @paxWaitingPaidSemantics.
  ///
  /// In uz, this message translates to:
  /// **'Kutish haqi {amount}, jami {elapsed} kutildi. Safar narxiga qo\'shiladi.'**
  String paxWaitingPaidSemantics(String amount, String elapsed);

  /// No description provided for @paxWhereTo.
  ///
  /// In uz, this message translates to:
  /// **'Qayerga borasiz?'**
  String get paxWhereTo;

  /// No description provided for @saActiveOrderLabel.
  ///
  /// In uz, this message translates to:
  /// **'Faol buyurtma: {service}. {title}. {stage}'**
  String saActiveOrderLabel(String service, String title, String stage);

  /// No description provided for @saAdBadge.
  ///
  /// In uz, this message translates to:
  /// **'Reklama'**
  String get saAdBadge;

  /// No description provided for @saAdOpenFailed.
  ///
  /// In uz, this message translates to:
  /// **'Havolani ochib bo\'lmadi'**
  String get saAdOpenFailed;

  /// No description provided for @saAddItemToCartLabel.
  ///
  /// In uz, this message translates to:
  /// **'{name} — savatga qo\'shish'**
  String saAddItemToCartLabel(String name);

  /// No description provided for @saAddToCartWithPrice.
  ///
  /// In uz, this message translates to:
  /// **'Savatga · {price}'**
  String saAddToCartWithPrice(String price);

  /// No description provided for @saAddedToCart.
  ///
  /// In uz, this message translates to:
  /// **'Savatga qo\'shildi'**
  String get saAddedToCart;

  /// No description provided for @saAddressApartment.
  ///
  /// In uz, this message translates to:
  /// **'Xonadon'**
  String get saAddressApartment;

  /// No description provided for @saAddressCourierNote.
  ///
  /// In uz, this message translates to:
  /// **'Kuryerga izoh'**
  String get saAddressCourierNote;

  /// No description provided for @saAddressCourierNoteHint.
  ///
  /// In uz, this message translates to:
  /// **'Masalan: kelganda qo\'ng\'iroq qiling'**
  String get saAddressCourierNoteHint;

  /// No description provided for @saAddressDetailsPrefilled.
  ///
  /// In uz, this message translates to:
  /// **'Oxirgi buyurtmadan to\'ldirildi'**
  String get saAddressDetailsPrefilled;

  /// No description provided for @saAddressDetailsSubtitle.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer sizni tezroq topishi uchun'**
  String get saAddressDetailsSubtitle;

  /// No description provided for @saAddressDetailsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Manzil tafsilotlari'**
  String get saAddressDetailsTitle;

  /// No description provided for @saAddressEntrance.
  ///
  /// In uz, this message translates to:
  /// **'Podyezd'**
  String get saAddressEntrance;

  /// No description provided for @saAddressFloor.
  ///
  /// In uz, this message translates to:
  /// **'Qavat'**
  String get saAddressFloor;

  /// No description provided for @saAddressIntercom.
  ///
  /// In uz, this message translates to:
  /// **'Domofon'**
  String get saAddressIntercom;

  /// No description provided for @saAddressLabelHome.
  ///
  /// In uz, this message translates to:
  /// **'Uy'**
  String get saAddressLabelHome;

  /// No description provided for @saAddressLabelParents.
  ///
  /// In uz, this message translates to:
  /// **'Ota-onam'**
  String get saAddressLabelParents;

  /// No description provided for @saAddressLabelWork.
  ///
  /// In uz, this message translates to:
  /// **'Ish'**
  String get saAddressLabelWork;

  /// No description provided for @saAddressLandmark.
  ///
  /// In uz, this message translates to:
  /// **'Mo\'ljal'**
  String get saAddressLandmark;

  /// No description provided for @saAddressLandmarkHint.
  ///
  /// In uz, this message translates to:
  /// **'Masalan: maktab yonida, yashil darvoza'**
  String get saAddressLandmarkHint;

  /// No description provided for @saAddressResolving.
  ///
  /// In uz, this message translates to:
  /// **'Manzil aniqlanmoqda…'**
  String get saAddressResolving;

  /// No description provided for @saAddressSaveFailed.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni saqlab bo\'lmadi: {message}'**
  String saAddressSaveFailed(String message);

  /// No description provided for @saAddressSaved.
  ///
  /// In uz, this message translates to:
  /// **'Manzil saqlandi — keyingi safar bir bosishda tanlanadi'**
  String get saAddressSaved;

  /// No description provided for @saAngrenCity.
  ///
  /// In uz, this message translates to:
  /// **'Angren shahri'**
  String get saAngrenCity;

  /// No description provided for @saBack.
  ///
  /// In uz, this message translates to:
  /// **'Orqaga'**
  String get saBack;

  /// No description provided for @saBackToHome.
  ///
  /// In uz, this message translates to:
  /// **'Bosh sahifaga'**
  String get saBackToHome;

  /// No description provided for @saBadgeCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta'**
  String saBadgeCount(String count);

  /// No description provided for @saCallDriver.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchiga qo\'ng\'iroq qilish'**
  String get saCallDriver;

  /// No description provided for @saCallFailed.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'ng\'iroq qilib bo\'lmadi'**
  String get saCallFailed;

  /// No description provided for @saCallFailedDialManually.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'ng\'iroq qilib bo\'lmadi — {phone} raqamiga o\'zingiz qo\'ng\'iroq qiling'**
  String saCallFailedDialManually(String phone);

  /// No description provided for @saCancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get saCancel;

  /// No description provided for @saCancelFailed.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilib bo\'lmadi: {message}'**
  String saCancelFailed(String message);

  /// No description provided for @saCancelNotAllowedHint.
  ///
  /// In uz, this message translates to:
  /// **'Restoran buyurtmani qabul qildi — bekor qilish uchun qo\'llab-quvvatlashga yozing'**
  String get saCancelNotAllowedHint;

  /// No description provided for @saCancelNotAllowedMarketHint.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon buyurtmani qabul qildi — bekor qilish uchun qo\'llab-quvvatlashga yozing'**
  String get saCancelNotAllowedMarketHint;

  /// No description provided for @saCancelOrderAction.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani bekor qilish'**
  String get saCancelOrderAction;

  /// No description provided for @saCancelOrderConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Ha, bekor qilish'**
  String get saCancelOrderConfirm;

  /// No description provided for @saCancelOrderKeep.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'q, qoldirish'**
  String get saCancelOrderKeep;

  /// No description provided for @saCancelOrderReasonPrompt.
  ///
  /// In uz, this message translates to:
  /// **'Sababini tanlang (ixtiyoriy)'**
  String get saCancelOrderReasonPrompt;

  /// No description provided for @saCancelOrderTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani bekor qilasizmi?'**
  String get saCancelOrderTitle;

  /// No description provided for @saCancelReasonChangedMind.
  ///
  /// In uz, this message translates to:
  /// **'Fikrimni o\'zgartirdim'**
  String get saCancelReasonChangedMind;

  /// No description provided for @saCancelReasonHint.
  ///
  /// In uz, this message translates to:
  /// **'Sababni yozing'**
  String get saCancelReasonHint;

  /// No description provided for @saCancelReasonLabel.
  ///
  /// In uz, this message translates to:
  /// **'Sabab: {reason}'**
  String saCancelReasonLabel(String reason);

  /// No description provided for @saCancelReasonOther.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa sabab'**
  String get saCancelReasonOther;

  /// No description provided for @saCancelReasonTooLong.
  ///
  /// In uz, this message translates to:
  /// **'Juda uzoq kutish'**
  String get saCancelReasonTooLong;

  /// No description provided for @saCancelReasonWrongAddress.
  ///
  /// In uz, this message translates to:
  /// **'Manzil noto\'g\'ri'**
  String get saCancelReasonWrongAddress;

  /// No description provided for @saCancelReasonWrongItems.
  ///
  /// In uz, this message translates to:
  /// **'Noto\'g\'ri tanlabman'**
  String get saCancelReasonWrongItems;

  /// No description provided for @saCargoAddressHint.
  ///
  /// In uz, this message translates to:
  /// **'Manzillarni keyingi qadamda xaritadan tanlaysiz — aniq narx masofaga qarab o\'sha yerda hisoblanadi.'**
  String get saCargoAddressHint;

  /// No description provided for @saCargoCallCourier.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer chaqirish'**
  String get saCargoCallCourier;

  /// No description provided for @saCargoCourier.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer'**
  String get saCargoCourier;

  /// No description provided for @saCargoLight.
  ///
  /// In uz, this message translates to:
  /// **'Yengil'**
  String get saCargoLight;

  /// No description provided for @saCargoLoaders.
  ///
  /// In uz, this message translates to:
  /// **'Yuk ortuvchilar (ixtiyoriy)'**
  String get saCargoLoaders;

  /// No description provided for @saCargoLoadersRange.
  ///
  /// In uz, this message translates to:
  /// **'0 dan 10 tagacha'**
  String get saCargoLoadersRange;

  /// No description provided for @saCargoSubtitle.
  ///
  /// In uz, this message translates to:
  /// **'Shahar ichida tez yetkazib berish'**
  String get saCargoSubtitle;

  /// No description provided for @saCargoTitle.
  ///
  /// In uz, this message translates to:
  /// **'Cargo · Yuk yetkazish'**
  String get saCargoTitle;

  /// No description provided for @saCargoTruck.
  ///
  /// In uz, this message translates to:
  /// **'Yuk'**
  String get saCargoTruck;

  /// No description provided for @saCargoUpTo1t.
  ///
  /// In uz, this message translates to:
  /// **'1 t gacha'**
  String get saCargoUpTo1t;

  /// No description provided for @saCargoUpTo300kg.
  ///
  /// In uz, this message translates to:
  /// **'300 kg gacha'**
  String get saCargoUpTo300kg;

  /// No description provided for @saCargoUpTo5kg.
  ///
  /// In uz, this message translates to:
  /// **'5 kg gacha'**
  String get saCargoUpTo5kg;

  /// No description provided for @saCargoVehicleType.
  ///
  /// In uz, this message translates to:
  /// **'Transport turi'**
  String get saCargoVehicleType;

  /// No description provided for @saCargoWeight.
  ///
  /// In uz, this message translates to:
  /// **'Og\'irligi, kg (ixtiyoriy)'**
  String get saCargoWeight;

  /// No description provided for @saCargoWeightRange.
  ///
  /// In uz, this message translates to:
  /// **'1 dan 20 000 kg gacha'**
  String get saCargoWeightRange;

  /// No description provided for @saCart.
  ///
  /// In uz, this message translates to:
  /// **'Savat'**
  String get saCart;

  /// No description provided for @saCartBarLabel.
  ///
  /// In uz, this message translates to:
  /// **'Savatga buyurtma'**
  String get saCartBarLabel;

  /// No description provided for @saCartBarSemantics.
  ///
  /// In uz, this message translates to:
  /// **'Savat: {count} ta mahsulot, {total}. {action}'**
  String saCartBarSemantics(int count, String total, String action);

  /// No description provided for @saCartEmptyMessage.
  ///
  /// In uz, this message translates to:
  /// **'Ovqat yoki market mahsulotlarini qo\'shing va bu yerda ko\'rinadi.'**
  String get saCartEmptyMessage;

  /// No description provided for @saCartEmptyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Savat bo\'sh'**
  String get saCartEmptyTitle;

  /// No description provided for @saCartNoExtraFees.
  ///
  /// In uz, this message translates to:
  /// **'Rasmiylashtirishda qo\'shimcha haq qo\'shilmaydi.'**
  String get saCartNoExtraFees;

  /// No description provided for @saCartWithCount.
  ///
  /// In uz, this message translates to:
  /// **'Savat, {count} ta mahsulot'**
  String saCartWithCount(int count);

  /// No description provided for @saCashLimitNote.
  ///
  /// In uz, this message translates to:
  /// **'Naqd to\'lov {limit} so\'mgacha — bu buyurtma karta bilan to\'lanadi'**
  String saCashLimitNote(String limit);

  /// No description provided for @saCheckoutBlockedNoCard.
  ///
  /// In uz, this message translates to:
  /// **'Naqd to\'lov {limit} so\'mgacha, karta orqali to\'lov esa hozircha mavjud emas. Buyurtma berish uchun savatni kamaytiring.'**
  String saCheckoutBlockedNoCard(String limit);

  /// No description provided for @saCheckoutTitle.
  ///
  /// In uz, this message translates to:
  /// **'Rasmiylashtirish'**
  String get saCheckoutTitle;

  /// No description provided for @saCheckoutWithTotal.
  ///
  /// In uz, this message translates to:
  /// **'Rasmiylashtirish · {total}'**
  String saCheckoutWithTotal(String total);

  /// No description provided for @saCheckoutWithTotalLabel.
  ///
  /// In uz, this message translates to:
  /// **'Rasmiylashtirish, jami {total}'**
  String saCheckoutWithTotalLabel(String total);

  /// No description provided for @saChooseAddress.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni tanlang'**
  String get saChooseAddress;

  /// No description provided for @saChooseDeliveryAddress.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish manzilini tanlang'**
  String get saChooseDeliveryAddress;

  /// No description provided for @saChoosePaymentMethod.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov usulini tanlang'**
  String get saChoosePaymentMethod;

  /// No description provided for @saClose.
  ///
  /// In uz, this message translates to:
  /// **'Yopish'**
  String get saClose;

  /// No description provided for @saClosed.
  ///
  /// In uz, this message translates to:
  /// **'Yopiq'**
  String get saClosed;

  /// No description provided for @saCompletedAt.
  ///
  /// In uz, this message translates to:
  /// **'Yakunlandi'**
  String get saCompletedAt;

  /// No description provided for @saConfirmOrder.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani tasdiqlash'**
  String get saConfirmOrder;

  /// No description provided for @saContactOperator.
  ///
  /// In uz, this message translates to:
  /// **'Operator bilan bog\'lanish'**
  String get saContactOperator;

  /// No description provided for @saContactSupport.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'llab-quvvatlashga yozish'**
  String get saContactSupport;

  /// No description provided for @saCourierAtDoor.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer eshik oldida'**
  String get saCourierAtDoor;

  /// No description provided for @saCourierAtDoorHint.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer {minutes} daqiqa bepul kutadi, keyin kutish pullik.'**
  String saCourierAtDoorHint(int minutes);

  /// No description provided for @saCurrentAddress.
  ///
  /// In uz, this message translates to:
  /// **'Joriy manzil'**
  String get saCurrentAddress;

  /// No description provided for @saCurrentLocation.
  ///
  /// In uz, this message translates to:
  /// **'Joriy joylashuv'**
  String get saCurrentLocation;

  /// No description provided for @saDealMinOrder.
  ///
  /// In uz, this message translates to:
  /// **'{amount} dan buyurtmada'**
  String saDealMinOrder(String amount);

  /// No description provided for @saDealUntil.
  ///
  /// In uz, this message translates to:
  /// **'{date} gacha'**
  String saDealUntil(String date);

  /// No description provided for @saDealsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Chegirmalar'**
  String get saDealsTitle;

  /// No description provided for @saDebtBanner.
  ///
  /// In uz, this message translates to:
  /// **'To\'lanmagan qarz: {amount}. Yopish yo\'lini ko\'ring'**
  String saDebtBanner(String amount);

  /// No description provided for @saDebtCallSupport.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'ng\'iroq: {phone}'**
  String saDebtCallSupport(String phone);

  /// No description provided for @saDebtClose.
  ///
  /// In uz, this message translates to:
  /// **'Yopish'**
  String get saDebtClose;

  /// No description provided for @saDebtContactHint.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha ilovada karta bilan to\'lab bo\'lmaydi. Qo\'llab-quvvatlashga qo\'ng\'iroq qiling: naqd to\'lash yoki nizo bo\'lsa, xodim yordam beradi.'**
  String get saDebtContactHint;

  /// No description provided for @saDebtExplain.
  ///
  /// In uz, this message translates to:
  /// **'Qarz yopilmaguncha yangi buyurtma berib bo\'lmaydi.'**
  String get saDebtExplain;

  /// No description provided for @saDebtFailed.
  ///
  /// In uz, this message translates to:
  /// **'Amalni bajarib bo\'lmadi. Qayta urinib ko\'ring.'**
  String get saDebtFailed;

  /// No description provided for @saDebtLoadFailed.
  ///
  /// In uz, this message translates to:
  /// **'Qarz ma\'lumotini yuklab bo\'lmadi.'**
  String get saDebtLoadFailed;

  /// No description provided for @saDebtPaid.
  ///
  /// In uz, this message translates to:
  /// **'Qarz yopildi. Endi buyurtma berishingiz mumkin.'**
  String get saDebtPaid;

  /// No description provided for @saDebtPayFromWallet.
  ///
  /// In uz, this message translates to:
  /// **'Hamyondan to\'lash'**
  String get saDebtPayFromWallet;

  /// No description provided for @saDebtPaymentPending.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov hali tasdiqlanmadi. Bir ozdan keyin hamyon ekranini tekshiring.'**
  String get saDebtPaymentPending;

  /// No description provided for @saDebtReasonDelivery.
  ///
  /// In uz, this message translates to:
  /// **'Rad etilgan yetkazish haqi'**
  String get saDebtReasonDelivery;

  /// No description provided for @saDebtReasonIncident.
  ///
  /// In uz, this message translates to:
  /// **'Hodisa bo\'yicha jarima'**
  String get saDebtReasonIncident;

  /// No description provided for @saDebtReasonLateCancel.
  ///
  /// In uz, this message translates to:
  /// **'Kech bekor qilish jarimasi'**
  String get saDebtReasonLateCancel;

  /// No description provided for @saDebtReasonNoShow.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi kutdi, siz chiqmadingiz'**
  String get saDebtReasonNoShow;

  /// No description provided for @saDebtReasonOther.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa to\'lov'**
  String get saDebtReasonOther;

  /// No description provided for @saDebtReasonRide.
  ///
  /// In uz, this message translates to:
  /// **'Safar: hamyonda mablag\' yetmadi'**
  String get saDebtReasonRide;

  /// No description provided for @saDebtTitle.
  ///
  /// In uz, this message translates to:
  /// **'To\'lanmagan qarz'**
  String get saDebtTitle;

  /// No description provided for @saDebtTopUp.
  ///
  /// In uz, this message translates to:
  /// **'{amount} to\'lash'**
  String saDebtTopUp(String amount);

  /// No description provided for @saDebtTopUpHint.
  ///
  /// In uz, this message translates to:
  /// **'Pul hamyonga tushgach qarz o\'zi yopiladi.'**
  String get saDebtTopUpHint;

  /// No description provided for @saDefaultUserName.
  ///
  /// In uz, this message translates to:
  /// **'Foydalanuvchi'**
  String get saDefaultUserName;

  /// No description provided for @saDelivery.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish'**
  String get saDelivery;

  /// No description provided for @saDeliveryAddress.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berish manzili'**
  String get saDeliveryAddress;

  /// No description provided for @saDeliveryEta.
  ///
  /// In uz, this message translates to:
  /// **'{min}–{max} daq'**
  String saDeliveryEta(int min, int max);

  /// No description provided for @saDeliveryFree.
  ///
  /// In uz, this message translates to:
  /// **'Bepul'**
  String get saDeliveryFree;

  /// No description provided for @saDeliveryInfoLabel.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazish {fee}, {eta}'**
  String saDeliveryInfoLabel(String fee, String eta);

  /// No description provided for @saDestination.
  ///
  /// In uz, this message translates to:
  /// **'Manzil'**
  String get saDestination;

  /// No description provided for @saDialogCancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor'**
  String get saDialogCancel;

  /// No description provided for @saDiscountLine.
  ///
  /// In uz, this message translates to:
  /// **'Chegirma'**
  String get saDiscountLine;

  /// No description provided for @saDishesCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta taom'**
  String saDishesCount(int count);

  /// No description provided for @saDistance.
  ///
  /// In uz, this message translates to:
  /// **'Masofa'**
  String get saDistance;

  /// No description provided for @saDuration.
  ///
  /// In uz, this message translates to:
  /// **'Davomiyligi'**
  String get saDuration;

  /// No description provided for @saEditProfile.
  ///
  /// In uz, this message translates to:
  /// **'Profilni tahrirlash'**
  String get saEditProfile;

  /// No description provided for @saErrorOccurred.
  ///
  /// In uz, this message translates to:
  /// **'Xatolik yuz berdi'**
  String get saErrorOccurred;

  /// No description provided for @saFaqCancelA.
  ///
  /// In uz, this message translates to:
  /// **'Faol buyurtma ekranida \"Bekor qilish\" tugmasini bosing va sababni tanlang. Haydovchi yetib kelgunga qadar bekor qilish bepul.'**
  String get saFaqCancelA;

  /// No description provided for @saFaqCancelQ.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmani qanday bekor qilaman?'**
  String get saFaqCancelQ;

  /// No description provided for @saFaqComplaintA.
  ///
  /// In uz, this message translates to:
  /// **'Safar tugagach baho qo\'yish ekranida izoh qoldiring yoki operator bilan chatga safar raqamini yuboring. Har bir shikoyat ko\'rib chiqiladi.'**
  String get saFaqComplaintA;

  /// No description provided for @saFaqComplaintQ.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi ustidan shikoyat'**
  String get saFaqComplaintQ;

  /// No description provided for @saFaqLostItemA.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalar tarixidan safarni oching va haydovchiga qo\'ng\'iroq qiling. Javob bo\'lmasa, operator bilan chatga yozing — biz haydovchi bilan bog\'lanamiz.'**
  String get saFaqLostItemA;

  /// No description provided for @saFaqLostItemQ.
  ///
  /// In uz, this message translates to:
  /// **'Mashinada narsa qoldirdim'**
  String get saFaqLostItemQ;

  /// No description provided for @saFaqPaymentA.
  ///
  /// In uz, this message translates to:
  /// **'Hamyon balansingizni tekshiring. Balans yetmasa safar qarz sifatida qayd etiladi va uni to\'lamaguningizcha yangi buyurtma bera olmaysiz. Naqd to\'lovni tanlab ham davom etishingiz mumkin.'**
  String get saFaqPaymentA;

  /// No description provided for @saFaqPaymentQ.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov o\'tmadi, nima qilaman?'**
  String get saFaqPaymentQ;

  /// No description provided for @saFaqTitle.
  ///
  /// In uz, this message translates to:
  /// **'Tez-tez beriladigan savollar'**
  String get saFaqTitle;

  /// No description provided for @saFoodNoRestaurantsMessage.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha ochiq restoran yo\'q. Birozdan keyin qayta urinib ko\'ring.'**
  String get saFoodNoRestaurantsMessage;

  /// No description provided for @saFoodNoRestaurantsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Restoran topilmadi'**
  String get saFoodNoRestaurantsTitle;

  /// No description provided for @saFoodSubtitle.
  ///
  /// In uz, this message translates to:
  /// **'Angren · 20–40 daqiqa'**
  String get saFoodSubtitle;

  /// No description provided for @saFoodTitle.
  ///
  /// In uz, this message translates to:
  /// **'Ovqat yetkazish'**
  String get saFoodTitle;

  /// No description provided for @saFreeDeliveryFrom.
  ///
  /// In uz, this message translates to:
  /// **'{amount} dan bepul yetkazish'**
  String saFreeDeliveryFrom(String amount);

  /// No description provided for @saFreeDeliveryReached.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazish bepul!'**
  String get saFreeDeliveryReached;

  /// No description provided for @saFreeDeliveryRemaining.
  ///
  /// In uz, this message translates to:
  /// **'Bepul yetkazishgacha yana {amount}'**
  String saFreeDeliveryRemaining(String amount);

  /// No description provided for @saGoToCart.
  ///
  /// In uz, this message translates to:
  /// **'Savatga o\'tish'**
  String get saGoToCart;

  /// No description provided for @saGoToHome.
  ///
  /// In uz, this message translates to:
  /// **'Bosh sahifaga o\'tish'**
  String get saGoToHome;

  /// No description provided for @saHandoverCodeHint.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer buyurtmani shu kodsiz topshira olmaydi. Kodni buyurtmani qo\'lingizga olganda ayting.'**
  String get saHandoverCodeHint;

  /// No description provided for @saHandoverCodeTitle.
  ///
  /// In uz, this message translates to:
  /// **'Kuryerga ayting'**
  String get saHandoverCodeTitle;

  /// No description provided for @saHelpCenter.
  ///
  /// In uz, this message translates to:
  /// **'Yordam markazi'**
  String get saHelpCenter;

  /// No description provided for @saInviteFriends.
  ///
  /// In uz, this message translates to:
  /// **'Do\'stlarni taklif qilish'**
  String get saInviteFriends;

  /// No description provided for @saLoading.
  ///
  /// In uz, this message translates to:
  /// **'Yuklanmoqda'**
  String get saLoading;

  /// No description provided for @saLogout.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get saLogout;

  /// No description provided for @saLostItemDriverNote.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi: {note}'**
  String saLostItemDriverNote(String note);

  /// No description provided for @saLostItemFound.
  ///
  /// In uz, this message translates to:
  /// **'Topdim'**
  String get saLostItemFound;

  /// No description provided for @saLostItemFoundTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyum topildi'**
  String get saLostItemFoundTitle;

  /// No description provided for @saLostItemNotFound.
  ///
  /// In uz, this message translates to:
  /// **'Topmadim'**
  String get saLostItemNotFound;

  /// No description provided for @saLostItemOperatorNote.
  ///
  /// In uz, this message translates to:
  /// **'Operator: {note}'**
  String saLostItemOperatorNote(String note);

  /// No description provided for @saLostItemWhereHint.
  ///
  /// In uz, this message translates to:
  /// **'Qayerda turibdi? (ixtiyoriy)'**
  String get saLostItemWhereHint;

  /// No description provided for @saLostItemsEmptyDriver.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lovchi safaringizda buyum qoldirsa, shu yerda ko\'rasiz.'**
  String get saLostItemsEmptyDriver;

  /// No description provided for @saLostItemsEmptyPassenger.
  ///
  /// In uz, this message translates to:
  /// **'Safarda biror narsa qoldirsangiz, chek sahifasidan xabar bering.'**
  String get saLostItemsEmptyPassenger;

  /// No description provided for @saLostItemsEmptyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Xabarlar yo\'q'**
  String get saLostItemsEmptyTitle;

  /// No description provided for @saLostItemsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'qolgan buyumlar'**
  String get saLostItemsTitle;

  /// No description provided for @saMarket.
  ///
  /// In uz, this message translates to:
  /// **'Market'**
  String get saMarket;

  /// No description provided for @saMarketNoProductsMessage.
  ///
  /// In uz, this message translates to:
  /// **'Bu do\'konda hozircha mahsulot yo\'q.'**
  String get saMarketNoProductsMessage;

  /// No description provided for @saMarketNoProductsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot topilmadi'**
  String get saMarketNoProductsTitle;

  /// No description provided for @saMarketProducts.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotlar'**
  String get saMarketProducts;

  /// No description provided for @saMarketSearchAllHint.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot qidirish — barcha do\'konlardan'**
  String get saMarketSearchAllHint;

  /// No description provided for @saMarketSearchHint.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulot qidirish…'**
  String get saMarketSearchHint;

  /// No description provided for @saMarketStores.
  ///
  /// In uz, this message translates to:
  /// **'Do\'konlar'**
  String get saMarketStores;

  /// No description provided for @saMarketSubtitle.
  ///
  /// In uz, this message translates to:
  /// **'15–25 daqiqa · Yaqin do\'kon'**
  String get saMarketSubtitle;

  /// No description provided for @saMenu.
  ///
  /// In uz, this message translates to:
  /// **'Menyu'**
  String get saMenu;

  /// No description provided for @saMenuEmptyMessage.
  ///
  /// In uz, this message translates to:
  /// **'Bu restoran hozircha taom qo\'shmagan.'**
  String get saMenuEmptyMessage;

  /// No description provided for @saMenuEmptyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Menyu bo\'sh'**
  String get saMenuEmptyTitle;

  /// No description provided for @saMenuOther.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa'**
  String get saMenuOther;

  /// No description provided for @saNoStoreYet.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha do\'kon yo\'q'**
  String get saNoStoreYet;

  /// No description provided for @saNotificationUnreadLabel.
  ///
  /// In uz, this message translates to:
  /// **'O\'qilmagan: {title}'**
  String saNotificationUnreadLabel(String title);

  /// No description provided for @saNotificationsEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha bildirishnomalar yo\'q'**
  String get saNotificationsEmpty;

  /// No description provided for @saNotificationsMarkAllRead.
  ///
  /// In uz, this message translates to:
  /// **'Barchasini o\'qilgan deb belgilash'**
  String get saNotificationsMarkAllRead;

  /// No description provided for @saNotificationsReadAction.
  ///
  /// In uz, this message translates to:
  /// **'O\'qildi'**
  String get saNotificationsReadAction;

  /// No description provided for @saNotificationsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Bildirishnomalar'**
  String get saNotificationsTitle;

  /// No description provided for @saOpen.
  ///
  /// In uz, this message translates to:
  /// **'Ochiq'**
  String get saOpen;

  /// No description provided for @saOpenTripReceipt.
  ///
  /// In uz, this message translates to:
  /// **'Safar chekini ochish'**
  String get saOpenTripReceipt;

  /// No description provided for @saOrderAccepted.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma qabul qilindi'**
  String get saOrderAccepted;

  /// No description provided for @saOrderCancelledToast.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma bekor qilindi'**
  String get saOrderCancelledToast;

  /// No description provided for @saOrderDetailTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma #{number}'**
  String saOrderDetailTitle(String number);

  /// No description provided for @saOrderHistory.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalar tarixi'**
  String get saOrderHistory;

  /// No description provided for @saOrderItems.
  ///
  /// In uz, this message translates to:
  /// **'Tarkibi'**
  String get saOrderItems;

  /// No description provided for @saOrderNotSent.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma yuborilmadi'**
  String get saOrderNotSent;

  /// No description provided for @saOrderNumber.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma raqami: {number}'**
  String saOrderNumber(String number);

  /// No description provided for @saOrderNumberLabel.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma raqami'**
  String get saOrderNumberLabel;

  /// No description provided for @saOrderPaidOnlineHint.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov qabul qilindi. Holatni «Buyurtmalar» bo\'limida kuzating.'**
  String get saOrderPaidOnlineHint;

  /// No description provided for @saOrderPayOnDeliveryHint.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib berishda to\'laysiz. Holatni «Buyurtmalar» bo\'limida kuzating.'**
  String get saOrderPayOnDeliveryHint;

  /// No description provided for @saOrdersActive.
  ///
  /// In uz, this message translates to:
  /// **'Faol'**
  String get saOrdersActive;

  /// No description provided for @saOrdersHistory.
  ///
  /// In uz, this message translates to:
  /// **'Tarix'**
  String get saOrdersHistory;

  /// No description provided for @saOrdersNoActiveMessage.
  ///
  /// In uz, this message translates to:
  /// **'Taksi chaqiring yoki ovqat buyurtma qiling — jonli buyurtma shu yerda kuzatiladi.'**
  String get saOrdersNoActiveMessage;

  /// No description provided for @saOrdersNoActiveTitle.
  ///
  /// In uz, this message translates to:
  /// **'Faol buyurtma yo\'q'**
  String get saOrdersNoActiveTitle;

  /// No description provided for @saOrdersNoHistoryMessage.
  ///
  /// In uz, this message translates to:
  /// **'Yakunlangan buyurtmalar shu yerda saqlanadi.'**
  String get saOrdersNoHistoryMessage;

  /// No description provided for @saOrdersNoHistoryTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalar tarixi yo\'q'**
  String get saOrdersNoHistoryTitle;

  /// No description provided for @saOrdersTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalar'**
  String get saOrdersTitle;

  /// No description provided for @saOtherStoreBody.
  ///
  /// In uz, this message translates to:
  /// **'Savatda boshqa do\'kon mahsulotlari bor. Bitta buyurtma faqat bitta do\'kondan bo\'ladi. Savatni tozalab, {store} dan qo\'shamizmi?'**
  String saOtherStoreBody(String store);

  /// No description provided for @saOtherStoreConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Tozalab qo\'shish'**
  String get saOtherStoreConfirm;

  /// No description provided for @saOtherStoreTitle.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa do\'kon'**
  String get saOtherStoreTitle;

  /// No description provided for @saParcelContinue.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni tanlash'**
  String get saParcelContinue;

  /// No description provided for @saParcelDeclaredValue.
  ///
  /// In uz, this message translates to:
  /// **'Posilka qiymati, so\'m'**
  String get saParcelDeclaredValue;

  /// No description provided for @saParcelDeclaredValueHint.
  ///
  /// In uz, this message translates to:
  /// **'Masalan: 150000'**
  String get saParcelDeclaredValueHint;

  /// No description provided for @saParcelDeclaredValueRange.
  ///
  /// In uz, this message translates to:
  /// **'1 dan {max} so\'mgacha bo\'lishi kerak'**
  String saParcelDeclaredValueRange(String max);

  /// No description provided for @saParcelDeclaredValueRequired.
  ///
  /// In uz, this message translates to:
  /// **'Posilka qiymatini kiriting'**
  String get saParcelDeclaredValueRequired;

  /// No description provided for @saParcelPinInfo.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi posilkani faqat PIN kod bilan topshiradi. Kodni buyurtma berganingizdan keyin ko\'rasiz — uni qabul qiluvchiga ayting.'**
  String get saParcelPinInfo;

  /// No description provided for @saParcelProhibitedConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Posilkada taqiqlangan narsa yo\'qligini tasdiqlayman'**
  String get saParcelProhibitedConfirm;

  /// No description provided for @saParcelProhibitedRequired.
  ///
  /// In uz, this message translates to:
  /// **'Davom etish uchun tasdiqlang'**
  String get saParcelProhibitedRequired;

  /// No description provided for @saParcelProhibitedTitle.
  ///
  /// In uz, this message translates to:
  /// **'Yuborish taqiqlangan'**
  String get saParcelProhibitedTitle;

  /// No description provided for @saParcelRecipientName.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qiluvchi ismi (ixtiyoriy)'**
  String get saParcelRecipientName;

  /// No description provided for @saParcelRecipientPhone.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qiluvchi telefoni'**
  String get saParcelRecipientPhone;

  /// No description provided for @saParcelSize.
  ///
  /// In uz, this message translates to:
  /// **'O\'lchami'**
  String get saParcelSize;

  /// No description provided for @saParcelSizeLarge.
  ///
  /// In uz, this message translates to:
  /// **'Katta'**
  String get saParcelSizeLarge;

  /// No description provided for @saParcelSizeLargeHint.
  ///
  /// In uz, this message translates to:
  /// **'Bagajga sig\'adi'**
  String get saParcelSizeLargeHint;

  /// No description provided for @saParcelSizeMedium.
  ///
  /// In uz, this message translates to:
  /// **'O\'rta'**
  String get saParcelSizeMedium;

  /// No description provided for @saParcelSizeMediumHint.
  ///
  /// In uz, this message translates to:
  /// **'Sumka, quti'**
  String get saParcelSizeMediumHint;

  /// No description provided for @saParcelSizeSmall.
  ///
  /// In uz, this message translates to:
  /// **'Kichik'**
  String get saParcelSizeSmall;

  /// No description provided for @saParcelSizeSmallHint.
  ///
  /// In uz, this message translates to:
  /// **'Kalit, hujjat'**
  String get saParcelSizeSmallHint;

  /// No description provided for @saParcelSubtitle.
  ///
  /// In uz, this message translates to:
  /// **'Kalit, hujjat yoki buyumni shahar ichida yetkazamiz'**
  String get saParcelSubtitle;

  /// No description provided for @saParcelTitle.
  ///
  /// In uz, this message translates to:
  /// **'Posilka yuborish'**
  String get saParcelTitle;

  /// No description provided for @saParcelWhat.
  ///
  /// In uz, this message translates to:
  /// **'Nima yuboryapsiz?'**
  String get saParcelWhat;

  /// No description provided for @saParcelWhatHint.
  ///
  /// In uz, this message translates to:
  /// **'Masalan: kalitlar, hujjatlar'**
  String get saParcelWhatHint;

  /// No description provided for @saParcelWhatRequired.
  ///
  /// In uz, this message translates to:
  /// **'Nima yuborilayotganini yozing'**
  String get saParcelWhatRequired;

  /// No description provided for @saPaymentCard.
  ///
  /// In uz, this message translates to:
  /// **'Karta (Payme / Click)'**
  String get saPaymentCard;

  /// No description provided for @saPaymentCash.
  ///
  /// In uz, this message translates to:
  /// **'Naqd pul'**
  String get saPaymentCash;

  /// No description provided for @saPaymentIPaid.
  ///
  /// In uz, this message translates to:
  /// **'To\'ladim'**
  String get saPaymentIPaid;

  /// No description provided for @saPaymentMethod.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov usuli'**
  String get saPaymentMethod;

  /// No description provided for @saPaymentNotCompleted.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov yakunlanmadi — buyurtma qabul qilindi, to\'lovni keyinroq amalga oshirishingiz mumkin'**
  String get saPaymentNotCompleted;

  /// No description provided for @saPaymentPageLoadFailed.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov sahifasini yuklab bo\'lmadi: {message}'**
  String saPaymentPageLoadFailed(String message);

  /// No description provided for @saPaymentPendingHint.
  ///
  /// In uz, this message translates to:
  /// **'Karta to\'lovi tugallanmagan. Sotuvchi buyurtmani to\'lovdan keyin qabul qiladi; to\'lanmasa buyurtma avtomatik bekor qilinadi.'**
  String get saPaymentPendingHint;

  /// No description provided for @saPaymentPendingTitle.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov kutilmoqda'**
  String get saPaymentPendingTitle;

  /// No description provided for @saPaymentReceived.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov qabul qilindi'**
  String get saPaymentReceived;

  /// No description provided for @saPaymentRetry.
  ///
  /// In uz, this message translates to:
  /// **'Karta bilan to\'lash'**
  String get saPaymentRetry;

  /// No description provided for @saPaymentStartFailed.
  ///
  /// In uz, this message translates to:
  /// **'To\'lovni boshlab bo\'lmadi: {message}'**
  String saPaymentStartFailed(String message);

  /// No description provided for @saPaymentTitle.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov — {provider}'**
  String saPaymentTitle(String provider);

  /// No description provided for @saPaymentUntrustedPage.
  ///
  /// In uz, this message translates to:
  /// **'Bu to\'lov sahifasi tanish provayderga tegishli emas, shuning uchun ochilmadi. Qo\'llab-quvvatlash xizmatiga yozing.'**
  String get saPaymentUntrustedPage;

  /// No description provided for @saPickup.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketish'**
  String get saPickup;

  /// No description provided for @saPopularRestaurants.
  ///
  /// In uz, this message translates to:
  /// **'Mashhur restoranlar'**
  String get saPopularRestaurants;

  /// No description provided for @saPriceWithDiscount.
  ///
  /// In uz, this message translates to:
  /// **'Chegirmali narx {now}, eski narx {old}'**
  String saPriceWithDiscount(String now, String old);

  /// No description provided for @saProductDeliveryLabel.
  ///
  /// In uz, this message translates to:
  /// **'YETKAZISH'**
  String get saProductDeliveryLabel;

  /// No description provided for @saProductDeliveryValue.
  ///
  /// In uz, this message translates to:
  /// **'15–25 daq'**
  String get saProductDeliveryValue;

  /// No description provided for @saProductDescription.
  ///
  /// In uz, this message translates to:
  /// **'Yangi va sifatli mahsulot, yaqin do\'kondan tez yetkazib beriladi.'**
  String get saProductDescription;

  /// No description provided for @saProductInStock.
  ///
  /// In uz, this message translates to:
  /// **'Mavjud'**
  String get saProductInStock;

  /// No description provided for @saProductOutOfStock.
  ///
  /// In uz, this message translates to:
  /// **'Tugagan'**
  String get saProductOutOfStock;

  /// No description provided for @saProductRatingLabel.
  ///
  /// In uz, this message translates to:
  /// **'REYTING'**
  String get saProductRatingLabel;

  /// No description provided for @saProductStockLabel.
  ///
  /// In uz, this message translates to:
  /// **'OMBOR'**
  String get saProductStockLabel;

  /// No description provided for @saProductStoreUnit.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon · {unit}'**
  String saProductStoreUnit(String unit);

  /// No description provided for @saProductsCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta mahsulot'**
  String saProductsCount(int count);

  /// No description provided for @saProfileHelpBannerLabel.
  ///
  /// In uz, this message translates to:
  /// **'Yordam kerakmi? 24/7 qo\'llab-quvvatlash xizmati'**
  String get saProfileHelpBannerLabel;

  /// No description provided for @saProfileNeedHelp.
  ///
  /// In uz, this message translates to:
  /// **'Yordam kerakmi?'**
  String get saProfileNeedHelp;

  /// No description provided for @saProfileRating.
  ///
  /// In uz, this message translates to:
  /// **'Reyting'**
  String get saProfileRating;

  /// No description provided for @saProfileSupport247.
  ///
  /// In uz, this message translates to:
  /// **'24/7 qo\'llab-quvvatlash xizmati'**
  String get saProfileSupport247;

  /// No description provided for @saProfileTrips.
  ///
  /// In uz, this message translates to:
  /// **'Safarlar'**
  String get saProfileTrips;

  /// No description provided for @saProhibitedAlcohol.
  ///
  /// In uz, this message translates to:
  /// **'Alkogol'**
  String get saProhibitedAlcohol;

  /// No description provided for @saProhibitedDocuments.
  ///
  /// In uz, this message translates to:
  /// **'Hujjatlar'**
  String get saProhibitedDocuments;

  /// No description provided for @saProhibitedDrugs.
  ///
  /// In uz, this message translates to:
  /// **'Giyohvand moddalar'**
  String get saProhibitedDrugs;

  /// No description provided for @saProhibitedLiveAnimals.
  ///
  /// In uz, this message translates to:
  /// **'Tirik hayvonlar'**
  String get saProhibitedLiveAnimals;

  /// No description provided for @saProhibitedMedicine.
  ///
  /// In uz, this message translates to:
  /// **'Dori-darmon'**
  String get saProhibitedMedicine;

  /// No description provided for @saProhibitedMoney.
  ///
  /// In uz, this message translates to:
  /// **'Pul'**
  String get saProhibitedMoney;

  /// No description provided for @saProhibitedWeapons.
  ///
  /// In uz, this message translates to:
  /// **'Qurol'**
  String get saProhibitedWeapons;

  /// No description provided for @saPromoActive.
  ///
  /// In uz, this message translates to:
  /// **'FAOL'**
  String get saPromoActive;

  /// No description provided for @saPromoApplied.
  ///
  /// In uz, this message translates to:
  /// **'{code} qo\'llandi'**
  String saPromoApplied(String code);

  /// No description provided for @saPromoApply.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'llash'**
  String get saPromoApply;

  /// No description provided for @saPromoCodeCopied.
  ///
  /// In uz, this message translates to:
  /// **'Kod nusxalandi'**
  String get saPromoCodeCopied;

  /// No description provided for @saPromoCodeLine.
  ///
  /// In uz, this message translates to:
  /// **'Promokod {code}'**
  String saPromoCodeLine(String code);

  /// No description provided for @saPromoCopyLabel.
  ///
  /// In uz, this message translates to:
  /// **'Promokodni nusxalash: {code}'**
  String saPromoCopyLabel(String code);

  /// No description provided for @saPromoDiscount.
  ///
  /// In uz, this message translates to:
  /// **'Promokod chegirmasi'**
  String get saPromoDiscount;

  /// No description provided for @saPromoEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Avval promokodni kiriting'**
  String get saPromoEmpty;

  /// No description provided for @saPromoHint.
  ///
  /// In uz, this message translates to:
  /// **'Promokodni kiriting'**
  String get saPromoHint;

  /// No description provided for @saPromoInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Promokod yaroqsiz'**
  String get saPromoInvalid;

  /// No description provided for @saPromoMinOrder.
  ///
  /// In uz, this message translates to:
  /// **'Min. buyurtma: {amount}'**
  String saPromoMinOrder(String amount);

  /// No description provided for @saPromoNotApplicable.
  ///
  /// In uz, this message translates to:
  /// **'Bu promokod ushbu xizmatga tegishli emas'**
  String get saPromoNotApplicable;

  /// No description provided for @saPromoRemove.
  ///
  /// In uz, this message translates to:
  /// **'Olib tashlash'**
  String get saPromoRemove;

  /// No description provided for @saPromoServerRecalc.
  ///
  /// In uz, this message translates to:
  /// **'Yakuniy chegirmani server buyurtma yaratilganda hisoblaydi'**
  String get saPromoServerRecalc;

  /// No description provided for @saPromoTitle.
  ///
  /// In uz, this message translates to:
  /// **'Promokod'**
  String get saPromoTitle;

  /// No description provided for @saPromoUntil.
  ///
  /// In uz, this message translates to:
  /// **'{date}gacha'**
  String saPromoUntil(String date);

  /// No description provided for @saPromosEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha faol promokodlar yo\'q'**
  String get saPromosEmpty;

  /// No description provided for @saPromosTitle.
  ///
  /// In uz, this message translates to:
  /// **'Aksiyalar va promokodlar'**
  String get saPromosTitle;

  /// No description provided for @saQtyDecrease.
  ///
  /// In uz, this message translates to:
  /// **'Miqdorni kamaytirish'**
  String get saQtyDecrease;

  /// No description provided for @saQtyIncrease.
  ///
  /// In uz, this message translates to:
  /// **'Miqdorni oshirish'**
  String get saQtyIncrease;

  /// No description provided for @saRefresh.
  ///
  /// In uz, this message translates to:
  /// **'Yangilash'**
  String get saRefresh;

  /// No description provided for @saRefundDoneLine.
  ///
  /// In uz, this message translates to:
  /// **'Kartangizga qaytarildi: {amount}'**
  String saRefundDoneLine(String amount);

  /// No description provided for @saRefundDueLine.
  ///
  /// In uz, this message translates to:
  /// **'Kartangizga qaytariladi: {amount}'**
  String saRefundDueLine(String amount);

  /// No description provided for @saReorderAction.
  ///
  /// In uz, this message translates to:
  /// **'Yana buyurtma qilish'**
  String get saReorderAction;

  /// No description provided for @saReorderLoading.
  ///
  /// In uz, this message translates to:
  /// **'Menyu tekshirilmoqda…'**
  String get saReorderLoading;

  /// No description provided for @saReorderNothingAvailable.
  ///
  /// In uz, this message translates to:
  /// **'Bu buyurtmadagi mahsulotlar hozir mavjud emas'**
  String get saReorderNothingAvailable;

  /// No description provided for @saReorderPartial.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta mahsulot hozir yo\'q yoki kamroq — qolganlari savatga qo\'shildi'**
  String saReorderPartial(int count);

  /// No description provided for @saReorderReplaceConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Almashtirish'**
  String get saReorderReplaceConfirm;

  /// No description provided for @saReorderReplaceMessage.
  ///
  /// In uz, this message translates to:
  /// **'Savatdagi joriy mahsulotlar o\'chiriladi va o\'rniga shu buyurtma qo\'yiladi.'**
  String get saReorderReplaceMessage;

  /// No description provided for @saReorderReplaceTitle.
  ///
  /// In uz, this message translates to:
  /// **'Savat almashtirilsinmi?'**
  String get saReorderReplaceTitle;

  /// No description provided for @saReorderUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'Bu joy hozir buyurtma qabul qilmayapti'**
  String get saReorderUnavailable;

  /// No description provided for @saRestaurantNotFound.
  ///
  /// In uz, this message translates to:
  /// **'Restoran topilmadi'**
  String get saRestaurantNotFound;

  /// No description provided for @saRestaurantsNotFound.
  ///
  /// In uz, this message translates to:
  /// **'Restoranlar topilmadi'**
  String get saRestaurantsNotFound;

  /// No description provided for @saReturnChargeExplain.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazish haqi + qaytarish haqi (yetkazish haqining {percent}%)'**
  String saReturnChargeExplain(int percent);

  /// No description provided for @saReturnChargeLine.
  ///
  /// In uz, this message translates to:
  /// **'To\'lanadi: {amount}'**
  String saReturnChargeLine(String amount);

  /// No description provided for @saReturnedTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma qaytarildi'**
  String get saReturnedTitle;

  /// No description provided for @saReturningHint.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer buyurtmani topshira olmadi va uni sotuvchiga qaytarmoqda.'**
  String get saReturningHint;

  /// No description provided for @saReturningTitle.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma qaytarilmoqda'**
  String get saReturningTitle;

  /// No description provided for @saSave.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get saSave;

  /// No description provided for @saSaveAddressAction.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get saSaveAddressAction;

  /// No description provided for @saSaveAddressHint.
  ///
  /// In uz, this message translates to:
  /// **'Nomi, masalan: Uy'**
  String get saSaveAddressHint;

  /// No description provided for @saSaveAddressTitle.
  ///
  /// In uz, this message translates to:
  /// **'Manzilni saqlash'**
  String get saSaveAddressTitle;

  /// No description provided for @saSavedAddresses.
  ///
  /// In uz, this message translates to:
  /// **'Saqlangan manzillar'**
  String get saSavedAddresses;

  /// No description provided for @saSearch.
  ///
  /// In uz, this message translates to:
  /// **'Qidiruv'**
  String get saSearch;

  /// No description provided for @saSearchClear.
  ///
  /// In uz, this message translates to:
  /// **'Qidiruvni tozalash'**
  String get saSearchClear;

  /// No description provided for @saSearchEmptyMessage.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa nom bilan qidirib ko\'ring.'**
  String get saSearchEmptyMessage;

  /// No description provided for @saSearchEmptyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hech narsa topilmadi'**
  String get saSearchEmptyTitle;

  /// No description provided for @saSearchHint.
  ///
  /// In uz, this message translates to:
  /// **'taom, doʻkon, mahsulot…'**
  String get saSearchHint;

  /// No description provided for @saSearchMarketUnit.
  ///
  /// In uz, this message translates to:
  /// **'Market · {unit}'**
  String saSearchMarketUnit(String unit);

  /// No description provided for @saSearchSectionProducts.
  ///
  /// In uz, this message translates to:
  /// **'MAHSULOTLAR'**
  String get saSearchSectionProducts;

  /// No description provided for @saSearchSectionRestaurants.
  ///
  /// In uz, this message translates to:
  /// **'RESTORANLAR'**
  String get saSearchSectionRestaurants;

  /// No description provided for @saSearchingDriver.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi qidirilmoqda'**
  String get saSearchingDriver;

  /// No description provided for @saSeeAll.
  ///
  /// In uz, this message translates to:
  /// **'Barchasi'**
  String get saSeeAll;

  /// No description provided for @saSegChipLabel.
  ///
  /// In uz, this message translates to:
  /// **'{label}, {count} ta'**
  String saSegChipLabel(String label, int count);

  /// No description provided for @saSegChipLabelSelected.
  ///
  /// In uz, this message translates to:
  /// **'{label}, {count} ta, tanlangan'**
  String saSegChipLabelSelected(String label, int count);

  /// No description provided for @saSend.
  ///
  /// In uz, this message translates to:
  /// **'Yuborish'**
  String get saSend;

  /// No description provided for @saSettingsPush.
  ///
  /// In uz, this message translates to:
  /// **'Push bildirishnomalar'**
  String get saSettingsPush;

  /// No description provided for @saSettingsPushSyncFailed.
  ///
  /// In uz, this message translates to:
  /// **'Sozlama saqlandi, lekin serverga yuborilmadi'**
  String get saSettingsPushSyncFailed;

  /// No description provided for @saSettingsSectionGeneral.
  ///
  /// In uz, this message translates to:
  /// **'UMUMIY'**
  String get saSettingsSectionGeneral;

  /// No description provided for @saSettingsSectionHelp.
  ///
  /// In uz, this message translates to:
  /// **'YORDAM'**
  String get saSettingsSectionHelp;

  /// No description provided for @saSettingsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Sozlamalar'**
  String get saSettingsTitle;

  /// No description provided for @saSettingsVersion.
  ///
  /// In uz, this message translates to:
  /// **'Angren Taxi · versiya {version}'**
  String saSettingsVersion(String version);

  /// No description provided for @saSom.
  ///
  /// In uz, this message translates to:
  /// **'so\'m'**
  String get saSom;

  /// No description provided for @saStageAccepted.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qilindi'**
  String get saStageAccepted;

  /// No description provided for @saStageDelivered.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazildi'**
  String get saStageDelivered;

  /// No description provided for @saStageDriverEnRoute.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi yo\'lda'**
  String get saStageDriverEnRoute;

  /// No description provided for @saStageInTrip.
  ///
  /// In uz, this message translates to:
  /// **'Safarda'**
  String get saStageInTrip;

  /// No description provided for @saStageOnTheWay.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lda'**
  String get saStageOnTheWay;

  /// No description provided for @saStagePacking.
  ///
  /// In uz, this message translates to:
  /// **'Yig\'ilmoqda'**
  String get saStagePacking;

  /// No description provided for @saStagePreparing.
  ///
  /// In uz, this message translates to:
  /// **'Tayyorlanmoqda'**
  String get saStagePreparing;

  /// No description provided for @saStageProgress.
  ///
  /// In uz, this message translates to:
  /// **'{total} bosqichdan {step}: {stage}'**
  String saStageProgress(int total, int step, String stage);

  /// No description provided for @saStageSearching.
  ///
  /// In uz, this message translates to:
  /// **'Qidirilmoqda'**
  String get saStageSearching;

  /// No description provided for @saStoreUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'Bu do\'kon hozir buyurtma qabul qilmayapti'**
  String get saStoreUnavailable;

  /// No description provided for @saSubmitting.
  ///
  /// In uz, this message translates to:
  /// **'Yuborilmoqda...'**
  String get saSubmitting;

  /// No description provided for @saSupportCall.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'ng\'iroq'**
  String get saSupportCall;

  /// No description provided for @saSupportCallSub.
  ///
  /// In uz, this message translates to:
  /// **'{phone} · bepul'**
  String saSupportCallSub(String phone);

  /// No description provided for @saSupportOperatorChat.
  ///
  /// In uz, this message translates to:
  /// **'Operator bilan chat'**
  String get saSupportOperatorChat;

  /// No description provided for @saSupportOperatorChatSub.
  ///
  /// In uz, this message translates to:
  /// **'Savolingizni yozing — operator javob beradi'**
  String get saSupportOperatorChatSub;

  /// No description provided for @saTabHome.
  ///
  /// In uz, this message translates to:
  /// **'Asosiy'**
  String get saTabHome;

  /// No description provided for @saTabOrders.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma'**
  String get saTabOrders;

  /// No description provided for @saTabProfile.
  ///
  /// In uz, this message translates to:
  /// **'Profil'**
  String get saTabProfile;

  /// No description provided for @saTaxiWhereToLabel.
  ///
  /// In uz, this message translates to:
  /// **'Taksi. Qayerga borasiz?'**
  String get saTaxiWhereToLabel;

  /// No description provided for @saTelegramOpenFailed.
  ///
  /// In uz, this message translates to:
  /// **'Telegramni ochib bo\'lmadi'**
  String get saTelegramOpenFailed;

  /// No description provided for @saTopUpAmountLabel.
  ///
  /// In uz, this message translates to:
  /// **'To\'ldirish summasi'**
  String get saTopUpAmountLabel;

  /// No description provided for @saTopUpOnlineUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'Onlayn to\'ldirish hali ishga tushmagan'**
  String get saTopUpOnlineUnavailable;

  /// No description provided for @saTopUpTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hisobni to\'ldirish'**
  String get saTopUpTitle;

  /// No description provided for @saTopUpViaOperatorHint.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha hamyonni operator orqali to\'ldirasiz: 1056 raqamiga qo\'ng\'iroq qiling yoki chatda yozing. Safarlarni naqd pul bilan ham to\'lash mumkin.'**
  String get saTopUpViaOperatorHint;

  /// No description provided for @saTotal.
  ///
  /// In uz, this message translates to:
  /// **'Jami'**
  String get saTotal;

  /// No description provided for @saTrackCallCourier.
  ///
  /// In uz, this message translates to:
  /// **'Kuryerga qo\'ng\'iroq qilish'**
  String get saTrackCallCourier;

  /// No description provided for @saTrackCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma bekor qilindi'**
  String get saTrackCancelled;

  /// No description provided for @saTrackCourier.
  ///
  /// In uz, this message translates to:
  /// **'Kuryerni xaritada kuzatish'**
  String get saTrackCourier;

  /// No description provided for @saTrackDelivered.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma yetkazildi'**
  String get saTrackDelivered;

  /// No description provided for @saTrackOnTheWay.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer yo\'lda'**
  String get saTrackOnTheWay;

  /// No description provided for @saTrackOpenMap.
  ///
  /// In uz, this message translates to:
  /// **'Kuryerni xaritada ko\'rish'**
  String get saTrackOpenMap;

  /// No description provided for @saTrackSearching.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer qidirilmoqda'**
  String get saTrackSearching;

  /// No description provided for @saTrackTitle.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer xaritada'**
  String get saTrackTitle;

  /// No description provided for @saTrackWaitingLocation.
  ///
  /// In uz, this message translates to:
  /// **'Kuryer joylashuvi kutilmoqda…'**
  String get saTrackWaitingLocation;

  /// No description provided for @saTrendingLoadFailed.
  ///
  /// In uz, this message translates to:
  /// **'Mahsulotlar yuklanmadi'**
  String get saTrendingLoadFailed;

  /// No description provided for @saTrendingProducts.
  ///
  /// In uz, this message translates to:
  /// **'Trenddagi mahsulotlar'**
  String get saTrendingProducts;

  /// No description provided for @saTxnBonus.
  ///
  /// In uz, this message translates to:
  /// **'Bonus'**
  String get saTxnBonus;

  /// No description provided for @saTxnCommission.
  ///
  /// In uz, this message translates to:
  /// **'Platforma komissiyasi'**
  String get saTxnCommission;

  /// No description provided for @saTxnCredit.
  ///
  /// In uz, this message translates to:
  /// **'kirim'**
  String get saTxnCredit;

  /// No description provided for @saTxnDebit.
  ///
  /// In uz, this message translates to:
  /// **'Yechim'**
  String get saTxnDebit;

  /// No description provided for @saTxnDebitWord.
  ///
  /// In uz, this message translates to:
  /// **'chiqim'**
  String get saTxnDebitWord;

  /// No description provided for @saTxnPending.
  ///
  /// In uz, this message translates to:
  /// **'{when} · kutilmoqda'**
  String saTxnPending(String when);

  /// No description provided for @saTxnReferralBonus.
  ///
  /// In uz, this message translates to:
  /// **'Referal bonus'**
  String get saTxnReferralBonus;

  /// No description provided for @saTxnSemantics.
  ///
  /// In uz, this message translates to:
  /// **'{title}, {amount} so\'m {direction}, {subtitle}'**
  String saTxnSemantics(
      String title, String amount, String direction, String subtitle);

  /// No description provided for @saTxnTopUp.
  ///
  /// In uz, this message translates to:
  /// **'Hisob to\'ldirildi'**
  String get saTxnTopUp;

  /// No description provided for @saTxnTripEarning.
  ///
  /// In uz, this message translates to:
  /// **'Safar daromadi'**
  String get saTxnTripEarning;

  /// No description provided for @saTxnTripPayment.
  ///
  /// In uz, this message translates to:
  /// **'Safar to\'lovi'**
  String get saTxnTripPayment;

  /// No description provided for @saTxnWithdrawal.
  ///
  /// In uz, this message translates to:
  /// **'Pul yechish'**
  String get saTxnWithdrawal;

  /// No description provided for @saVendorDiscountLine.
  ///
  /// In uz, this message translates to:
  /// **'Restoran/do\'kon chegirmasi'**
  String get saVendorDiscountLine;

  /// No description provided for @saViewOrders.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalarni koʻrish'**
  String get saViewOrders;

  /// No description provided for @saViewReceipt.
  ///
  /// In uz, this message translates to:
  /// **'Chekni ko\'rish'**
  String get saViewReceipt;

  /// No description provided for @saWalletAllServices.
  ///
  /// In uz, this message translates to:
  /// **'Barcha xizmatlar'**
  String get saWalletAllServices;

  /// No description provided for @saWalletAndCards.
  ///
  /// In uz, this message translates to:
  /// **'Hamyon va kartalar'**
  String get saWalletAndCards;

  /// No description provided for @saWalletBalanceLabel.
  ///
  /// In uz, this message translates to:
  /// **'Hamyon balansi {amount} so\'m'**
  String saWalletBalanceLabel(String amount);

  /// No description provided for @saWalletBalanceNotLoaded.
  ///
  /// In uz, this message translates to:
  /// **'Hamyon balansi hali yuklanmadi'**
  String get saWalletBalanceNotLoaded;

  /// No description provided for @saWalletBalanceTitle.
  ///
  /// In uz, this message translates to:
  /// **'Angren Taxi balans'**
  String get saWalletBalanceTitle;

  /// No description provided for @saWalletCards.
  ///
  /// In uz, this message translates to:
  /// **'Kartalar'**
  String get saWalletCards;

  /// No description provided for @saWalletCardsManage.
  ///
  /// In uz, this message translates to:
  /// **'Kartalarni boshqarish'**
  String get saWalletCardsManage;

  /// No description provided for @saWalletCardsNoneMessage.
  ///
  /// In uz, this message translates to:
  /// **'Bog\'lang — safar oxirida yo\'l haqi avtomatik yechiladi.'**
  String get saWalletCardsNoneMessage;

  /// No description provided for @saWalletCardsNoneTitle.
  ///
  /// In uz, this message translates to:
  /// **'Karta bog\'lanmagan'**
  String get saWalletCardsNoneTitle;

  /// No description provided for @saWalletCardsUnavailableMessage.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha safarlarni naqd pul yoki hamyon balansi bilan to\'lang.'**
  String get saWalletCardsUnavailableMessage;

  /// No description provided for @saWalletCardsUnavailableTitle.
  ///
  /// In uz, this message translates to:
  /// **'Karta bog\'lash hali mavjud emas'**
  String get saWalletCardsUnavailableTitle;

  /// No description provided for @saWalletNoTxnsMessage.
  ///
  /// In uz, this message translates to:
  /// **'Birinchi safar yoki to\'ldirishdan keyin bu yerda ko\'rinadi.'**
  String get saWalletNoTxnsMessage;

  /// No description provided for @saWalletNoTxnsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha amallar yo\'q'**
  String get saWalletNoTxnsTitle;

  /// No description provided for @saWalletOneWalletNote.
  ///
  /// In uz, this message translates to:
  /// **'Taksi, yuk, ovqat va market — bitta hamyon, bitta daftar.'**
  String get saWalletOneWalletNote;

  /// No description provided for @saWalletRecentActivity.
  ///
  /// In uz, this message translates to:
  /// **'So\'nggi amallar'**
  String get saWalletRecentActivity;

  /// No description provided for @saWalletTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hamyon'**
  String get saWalletTitle;

  /// No description provided for @saWalletTopUp.
  ///
  /// In uz, this message translates to:
  /// **'To\'ldirish'**
  String get saWalletTopUp;

  /// No description provided for @saWalletTransfer.
  ///
  /// In uz, this message translates to:
  /// **'O\'tkazish'**
  String get saWalletTransfer;

  /// No description provided for @saWhereTo.
  ///
  /// In uz, this message translates to:
  /// **'Qayerga borasiz?'**
  String get saWhereTo;

  /// No description provided for @safetyCallFailed.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'ng\'iroq qilib bo\'lmadi. Chat orqali yozing.'**
  String get safetyCallFailed;

  /// No description provided for @safetyShareCopied.
  ///
  /// In uz, this message translates to:
  /// **'Kuzatuv havolasi nusxalandi — yaqiningizga yuboring'**
  String get safetyShareCopied;

  /// No description provided for @safetyShareFailed.
  ///
  /// In uz, this message translates to:
  /// **'Havolani yaratib bo\'lmadi. Qayta urinib ko\'ring.'**
  String get safetyShareFailed;

  /// No description provided for @safetyShareMessage.
  ///
  /// In uz, this message translates to:
  /// **'Safarimni jonli kuzating (Angren Taxi): {url}'**
  String safetyShareMessage(String url);

  /// No description provided for @safetyShareTitle.
  ///
  /// In uz, this message translates to:
  /// **'Safarni ulashish'**
  String get safetyShareTitle;

  /// No description provided for @shAuthContinue.
  ///
  /// In uz, this message translates to:
  /// **'Davom etish'**
  String get shAuthContinue;

  /// No description provided for @shAuthEnterPhone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqamingizni kiriting'**
  String get shAuthEnterPhone;

  /// No description provided for @shAuthPhoneLabel.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqam'**
  String get shAuthPhoneLabel;

  /// No description provided for @shAuthTerms.
  ///
  /// In uz, this message translates to:
  /// **'Davom etish orqali siz foydalanish shartlari va maxfiylik siyosatiga rozilik bildirasiz.'**
  String get shAuthTerms;

  /// No description provided for @shBack.
  ///
  /// In uz, this message translates to:
  /// **'Orqaga'**
  String get shBack;

  /// No description provided for @shCancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get shCancel;

  /// No description provided for @shChatHint.
  ///
  /// In uz, this message translates to:
  /// **'Xabar yozing...'**
  String get shChatHint;

  /// No description provided for @shConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlash'**
  String get shConfirm;

  /// No description provided for @shDeliveryAccepted.
  ///
  /// In uz, this message translates to:
  /// **'Qabul qilindi'**
  String get shDeliveryAccepted;

  /// No description provided for @shDeliveryDelivered.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazildi'**
  String get shDeliveryDelivered;

  /// No description provided for @shDeliveryOnTheWay.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lda'**
  String get shDeliveryOnTheWay;

  /// No description provided for @shDeliveryPreparing.
  ///
  /// In uz, this message translates to:
  /// **'Tayyorlanmoqda'**
  String get shDeliveryPreparing;

  /// No description provided for @shDeliveryReturned.
  ///
  /// In uz, this message translates to:
  /// **'Qaytarildi'**
  String get shDeliveryReturned;

  /// No description provided for @shDeliveryReturning.
  ///
  /// In uz, this message translates to:
  /// **'Qaytarilmoqda'**
  String get shDeliveryReturning;

  /// No description provided for @shDriverFallbackName.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi'**
  String get shDriverFallbackName;

  /// No description provided for @shErrorGeneric.
  ///
  /// In uz, this message translates to:
  /// **'Xatolik yuz berdi'**
  String get shErrorGeneric;

  /// No description provided for @shErrorNoInternet.
  ///
  /// In uz, this message translates to:
  /// **'Internet bilan muammo bor'**
  String get shErrorNoInternet;

  /// No description provided for @shErrorSemantics.
  ///
  /// In uz, this message translates to:
  /// **'Xatolik: {message}'**
  String shErrorSemantics(String message);

  /// No description provided for @shErrorTimeout.
  ///
  /// In uz, this message translates to:
  /// **'Ulanish vaqti tugadi. Internetni tekshiring'**
  String get shErrorTimeout;

  /// No description provided for @shErrorUnknown.
  ///
  /// In uz, this message translates to:
  /// **'Noma\'lum xatolik yuz berdi'**
  String get shErrorUnknown;

  /// No description provided for @shFailReasonCustomerAbsent.
  ///
  /// In uz, this message translates to:
  /// **'Mijoz yo\'q'**
  String get shFailReasonCustomerAbsent;

  /// No description provided for @shFailReasonCustomerRefused.
  ///
  /// In uz, this message translates to:
  /// **'Mijoz rad etdi'**
  String get shFailReasonCustomerRefused;

  /// No description provided for @shFailReasonUnreachable.
  ///
  /// In uz, this message translates to:
  /// **'Bog\'lanib bo\'lmadi'**
  String get shFailReasonUnreachable;

  /// No description provided for @shFareBase.
  ///
  /// In uz, this message translates to:
  /// **'Asos'**
  String get shFareBase;

  /// No description provided for @shFareDistance.
  ///
  /// In uz, this message translates to:
  /// **'Masofa ({km} km × {price})'**
  String shFareDistance(String km, String price);

  /// No description provided for @shFareMaxCap.
  ///
  /// In uz, this message translates to:
  /// **'Yuqori narx chegarasi'**
  String get shFareMaxCap;

  /// No description provided for @shFareMinAdjustment.
  ///
  /// In uz, this message translates to:
  /// **'Eng kam haq tuzatmasi'**
  String get shFareMinAdjustment;

  /// No description provided for @shFareOptionOther.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'shimcha opsiya'**
  String get shFareOptionOther;

  /// No description provided for @shFareRounding.
  ///
  /// In uz, this message translates to:
  /// **'Yaxlitlash'**
  String get shFareRounding;

  /// No description provided for @shFareSurge.
  ///
  /// In uz, this message translates to:
  /// **'Talab koeffitsienti (×{multiplier})'**
  String shFareSurge(String multiplier);

  /// No description provided for @shFareTime.
  ///
  /// In uz, this message translates to:
  /// **'Vaqt ({minutes} daq × {price})'**
  String shFareTime(int minutes, String price);

  /// No description provided for @shFareWaiting.
  ///
  /// In uz, this message translates to:
  /// **'Kutish ({minutes} daq)'**
  String shFareWaiting(int minutes);

  /// No description provided for @shFareWaitingFree.
  ///
  /// In uz, this message translates to:
  /// **'Kutish (0 daq — bepul vaqtdan oshmadi)'**
  String get shFareWaitingFree;

  /// No description provided for @shFareWaitingRate.
  ///
  /// In uz, this message translates to:
  /// **'Kutish ({minutes} daq × {price})'**
  String shFareWaitingRate(int minutes, String price);

  /// No description provided for @shLoading.
  ///
  /// In uz, this message translates to:
  /// **'Yuklanmoqda'**
  String get shLoading;

  /// No description provided for @shLostItemClosed.
  ///
  /// In uz, this message translates to:
  /// **'Yopildi'**
  String get shLostItemClosed;

  /// No description provided for @shLostItemFound.
  ///
  /// In uz, this message translates to:
  /// **'Topildi — operator bog\'lanadi'**
  String get shLostItemFound;

  /// No description provided for @shLostItemNotFound.
  ///
  /// In uz, this message translates to:
  /// **'Mashinadan topilmadi'**
  String get shLostItemNotFound;

  /// No description provided for @shLostItemOpen.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi tekshirmoqda'**
  String get shLostItemOpen;

  /// No description provided for @shLostItemReturned.
  ///
  /// In uz, this message translates to:
  /// **'Qaytarildi'**
  String get shLostItemReturned;

  /// No description provided for @shManeuverArrive.
  ///
  /// In uz, this message translates to:
  /// **'Manzilga yetib keldingiz'**
  String get shManeuverArrive;

  /// No description provided for @shManeuverArriveIn.
  ///
  /// In uz, this message translates to:
  /// **'{meters} metrdan keyin manzilga yetib borasiz'**
  String shManeuverArriveIn(int meters);

  /// No description provided for @shManeuverContinue.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lda davom eting'**
  String get shManeuverContinue;

  /// No description provided for @shManeuverDepart.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'lni boshlang'**
  String get shManeuverDepart;

  /// No description provided for @shManeuverInDistance.
  ///
  /// In uz, this message translates to:
  /// **'{meters} metrdan keyin {instruction}'**
  String shManeuverInDistance(int meters, String instruction);

  /// No description provided for @shManeuverLeft.
  ///
  /// In uz, this message translates to:
  /// **'Chapga buriling'**
  String get shManeuverLeft;

  /// No description provided for @shManeuverRerouting.
  ///
  /// In uz, this message translates to:
  /// **'Marshrutdan chiqdingiz. Yo\'l qayta hisoblanmoqda.'**
  String get shManeuverRerouting;

  /// No description provided for @shManeuverRight.
  ///
  /// In uz, this message translates to:
  /// **'O\'ngga buriling'**
  String get shManeuverRight;

  /// No description provided for @shManeuverSharpLeft.
  ///
  /// In uz, this message translates to:
  /// **'Keskin chapga buriling'**
  String get shManeuverSharpLeft;

  /// No description provided for @shManeuverSharpRight.
  ///
  /// In uz, this message translates to:
  /// **'Keskin o\'ngga buriling'**
  String get shManeuverSharpRight;

  /// No description provided for @shManeuverStraight.
  ///
  /// In uz, this message translates to:
  /// **'To\'g\'ri davom eting'**
  String get shManeuverStraight;

  /// No description provided for @shManeuverUturn.
  ///
  /// In uz, this message translates to:
  /// **'Orqaga qayting'**
  String get shManeuverUturn;

  /// No description provided for @shMapLoadFailed.
  ///
  /// In uz, this message translates to:
  /// **'Xarita yuklanmadi. Internetni tekshiring.'**
  String get shMapLoadFailed;

  /// No description provided for @shMapZoomIn.
  ///
  /// In uz, this message translates to:
  /// **'Yaqinlashtirish'**
  String get shMapZoomIn;

  /// No description provided for @shMapZoomOut.
  ///
  /// In uz, this message translates to:
  /// **'Uzoqlashtirish'**
  String get shMapZoomOut;

  /// No description provided for @shMarketPacking.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon yig\'moqda'**
  String get shMarketPacking;

  /// No description provided for @shMeterAtLeast.
  ///
  /// In uz, this message translates to:
  /// **'kamida {price}'**
  String shMeterAtLeast(String price);

  /// No description provided for @shMeterDistanceTime.
  ///
  /// In uz, this message translates to:
  /// **'{distance} · {minutes} daq'**
  String shMeterDistanceTime(String distance, int minutes);

  /// No description provided for @shMeterFinalNote.
  ///
  /// In uz, this message translates to:
  /// **'Yakuniy narx safar tugaganda yo\'l bo\'yicha aniqlanadi'**
  String get shMeterFinalNote;

  /// No description provided for @shMeterNoDestination.
  ///
  /// In uz, this message translates to:
  /// **'Manzil yo\'q — taksometr'**
  String get shMeterNoDestination;

  /// No description provided for @shMeterTitle.
  ///
  /// In uz, this message translates to:
  /// **'Taksometr'**
  String get shMeterTitle;

  /// No description provided for @shNeedsAttentionSemantics.
  ///
  /// In uz, this message translates to:
  /// **'{label}, e\'tibor talab qiladi'**
  String shNeedsAttentionSemantics(String label);

  /// No description provided for @shOrderStatusCompleted.
  ///
  /// In uz, this message translates to:
  /// **'Yakunlandi'**
  String get shOrderStatusCompleted;

  /// No description provided for @shOrderStatusDriverArrived.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi yetib keldi'**
  String get shOrderStatusDriverArrived;

  /// No description provided for @shOrderStatusDriverAssigned.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi tayinlandi'**
  String get shOrderStatusDriverAssigned;

  /// No description provided for @shOrderStatusDriverEnRoute.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi kelmoqda'**
  String get shOrderStatusDriverEnRoute;

  /// No description provided for @shOrderStatusInProgress.
  ///
  /// In uz, this message translates to:
  /// **'Sayohat davom etmoqda'**
  String get shOrderStatusInProgress;

  /// No description provided for @shOrderStatusScheduled.
  ///
  /// In uz, this message translates to:
  /// **'Rejalashtirilgan'**
  String get shOrderStatusScheduled;

  /// No description provided for @shOrderStatusSearching.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi izlanmoqda'**
  String get shOrderStatusSearching;

  /// No description provided for @shOtpEnterSixDigits.
  ///
  /// In uz, this message translates to:
  /// **'6 ta raqamli kodni kiriting'**
  String get shOtpEnterSixDigits;

  /// No description provided for @shOtpHeading.
  ///
  /// In uz, this message translates to:
  /// **'SMS kod kiriting'**
  String get shOtpHeading;

  /// No description provided for @shOtpResend.
  ///
  /// In uz, this message translates to:
  /// **'Kodni qayta yuborish'**
  String get shOtpResend;

  /// No description provided for @shOtpResendIn.
  ///
  /// In uz, this message translates to:
  /// **'Qayta yuborish: {seconds} s'**
  String shOtpResendIn(int seconds);

  /// No description provided for @shOtpSentPrefix.
  ///
  /// In uz, this message translates to:
  /// **'Kod '**
  String get shOtpSentPrefix;

  /// No description provided for @shOtpSentSuffix.
  ///
  /// In uz, this message translates to:
  /// **' raqamiga yuborildi'**
  String get shOtpSentSuffix;

  /// No description provided for @shOtpTitle.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlash'**
  String get shOtpTitle;

  /// No description provided for @shPanelCollapse.
  ///
  /// In uz, this message translates to:
  /// **'Panelni yig\'ish'**
  String get shPanelCollapse;

  /// No description provided for @shPanelExpand.
  ///
  /// In uz, this message translates to:
  /// **'Panelni ochish'**
  String get shPanelExpand;

  /// No description provided for @shPayMethodCard.
  ///
  /// In uz, this message translates to:
  /// **'Karta'**
  String get shPayMethodCard;

  /// No description provided for @shPayMethodCash.
  ///
  /// In uz, this message translates to:
  /// **'Naqd pul'**
  String get shPayMethodCash;

  /// No description provided for @shPayMethodWallet.
  ///
  /// In uz, this message translates to:
  /// **'Hamyon'**
  String get shPayMethodWallet;

  /// No description provided for @shPayStatusFailed.
  ///
  /// In uz, this message translates to:
  /// **'Amalga oshmadi'**
  String get shPayStatusFailed;

  /// No description provided for @shPayStatusPaid.
  ///
  /// In uz, this message translates to:
  /// **'To\'landi'**
  String get shPayStatusPaid;

  /// No description provided for @shPayStatusRefunded.
  ///
  /// In uz, this message translates to:
  /// **'Qaytarildi'**
  String get shPayStatusRefunded;

  /// No description provided for @shPushChannelOrders.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtmalar'**
  String get shPushChannelOrders;

  /// No description provided for @shPushChannelOrdersDescription.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma holati, haydovchi va kuryer xabarlari'**
  String get shPushChannelOrdersDescription;

  /// No description provided for @shReceiptDate.
  ///
  /// In uz, this message translates to:
  /// **'Sana: {date}'**
  String shReceiptDate(String date);

  /// No description provided for @shReceiptDiscount.
  ///
  /// In uz, this message translates to:
  /// **'Chegirma{promo}: −{amount}'**
  String shReceiptDiscount(String promo, String amount);

  /// No description provided for @shReceiptDistance.
  ///
  /// In uz, this message translates to:
  /// **'Masofa: {distance}'**
  String shReceiptDistance(String distance);

  /// No description provided for @shReceiptDriver.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchi: {driver}'**
  String shReceiptDriver(String driver);

  /// No description provided for @shReceiptDropoff.
  ///
  /// In uz, this message translates to:
  /// **'Tushish: {address}'**
  String shReceiptDropoff(String address);

  /// No description provided for @shReceiptDuration.
  ///
  /// In uz, this message translates to:
  /// **'Davomiyligi: {duration}'**
  String shReceiptDuration(String duration);

  /// No description provided for @shReceiptGrandTotal.
  ///
  /// In uz, this message translates to:
  /// **'Yakuniy: {amount}'**
  String shReceiptGrandTotal(String amount);

  /// No description provided for @shReceiptHeader.
  ///
  /// In uz, this message translates to:
  /// **'Angren Taxi — safar cheki'**
  String get shReceiptHeader;

  /// No description provided for @shReceiptMeteredDropoff.
  ///
  /// In uz, this message translates to:
  /// **'Taksometr bo\'yicha (manzilsiz)'**
  String get shReceiptMeteredDropoff;

  /// No description provided for @shReceiptNoFareBreakdown.
  ///
  /// In uz, this message translates to:
  /// **'Narx tarkibi saqlanmagan.'**
  String get shReceiptNoFareBreakdown;

  /// No description provided for @shReceiptNotSaved.
  ///
  /// In uz, this message translates to:
  /// **'saqlanmagan'**
  String get shReceiptNotSaved;

  /// No description provided for @shReceiptOrder.
  ///
  /// In uz, this message translates to:
  /// **'Buyurtma: {number}'**
  String shReceiptOrder(String number);

  /// No description provided for @shReceiptPayment.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov: {payment}'**
  String shReceiptPayment(String payment);

  /// No description provided for @shReceiptPickup.
  ///
  /// In uz, this message translates to:
  /// **'Olib ketish: {address}'**
  String shReceiptPickup(String address);

  /// No description provided for @shReceiptService.
  ///
  /// In uz, this message translates to:
  /// **'Xizmat: {service}'**
  String shReceiptService(String service);

  /// No description provided for @shReceiptStop.
  ///
  /// In uz, this message translates to:
  /// **'To\'xtash {index}: {address}'**
  String shReceiptStop(int index, String address);

  /// No description provided for @shReceiptTariff.
  ///
  /// In uz, this message translates to:
  /// **'Tarif: {tariff}'**
  String shReceiptTariff(String tariff);

  /// No description provided for @shReceiptTip.
  ///
  /// In uz, this message translates to:
  /// **'Chaqim: +{amount}'**
  String shReceiptTip(String amount);

  /// No description provided for @shReceiptTotal.
  ///
  /// In uz, this message translates to:
  /// **'Jami: {amount}'**
  String shReceiptTotal(String amount);

  /// No description provided for @shReceiptUnpaid.
  ///
  /// In uz, this message translates to:
  /// **'To\'lanmagan qoldiq: {amount}'**
  String shReceiptUnpaid(String amount);

  /// No description provided for @shReconnecting.
  ///
  /// In uz, this message translates to:
  /// **'Aloqa yo\'q — qayta ulanmoqda…'**
  String get shReconnecting;

  /// No description provided for @shRetry.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get shRetry;

  /// No description provided for @shRouteFromSemantics.
  ///
  /// In uz, this message translates to:
  /// **'Qayerdan: {address}'**
  String shRouteFromSemantics(String address);

  /// No description provided for @shRouteSwap.
  ///
  /// In uz, this message translates to:
  /// **'Manzillarni almashtirish'**
  String get shRouteSwap;

  /// No description provided for @shRouteToSemantics.
  ///
  /// In uz, this message translates to:
  /// **'Qayerga: {address}'**
  String shRouteToSemantics(String address);

  /// No description provided for @shRouteToWithDistanceSemantics.
  ///
  /// In uz, this message translates to:
  /// **'Qayerga: {address}, {distance}'**
  String shRouteToWithDistanceSemantics(String address, String distance);

  /// No description provided for @shSend.
  ///
  /// In uz, this message translates to:
  /// **'Yuborish'**
  String get shSend;

  /// No description provided for @shServiceCargo.
  ///
  /// In uz, this message translates to:
  /// **'Yuk tashish'**
  String get shServiceCargo;

  /// No description provided for @shServiceCargoShort.
  ///
  /// In uz, this message translates to:
  /// **'Yuk'**
  String get shServiceCargoShort;

  /// No description provided for @shServiceFood.
  ///
  /// In uz, this message translates to:
  /// **'Ovqat yetkazish'**
  String get shServiceFood;

  /// No description provided for @shServiceFoodShort.
  ///
  /// In uz, this message translates to:
  /// **'Ovqat'**
  String get shServiceFoodShort;

  /// No description provided for @shServiceIntercityShort.
  ///
  /// In uz, this message translates to:
  /// **'Shaharlararo'**
  String get shServiceIntercityShort;

  /// No description provided for @shServiceMarket.
  ///
  /// In uz, this message translates to:
  /// **'Do\'kon yetkazish'**
  String get shServiceMarket;

  /// No description provided for @shServiceMarketShort.
  ///
  /// In uz, this message translates to:
  /// **'Market'**
  String get shServiceMarketShort;

  /// No description provided for @shServiceParcelShort.
  ///
  /// In uz, this message translates to:
  /// **'Posilka'**
  String get shServiceParcelShort;

  /// No description provided for @shServiceTaxi.
  ///
  /// In uz, this message translates to:
  /// **'Taksi'**
  String get shServiceTaxi;

  /// No description provided for @shStatusCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilindi'**
  String get shStatusCancelled;

  /// No description provided for @shStatusPending.
  ///
  /// In uz, this message translates to:
  /// **'Kutilmoqda'**
  String get shStatusPending;

  /// No description provided for @shStatusSemantics.
  ///
  /// In uz, this message translates to:
  /// **'Holat: {status}'**
  String shStatusSemantics(String status);

  /// No description provided for @shSupportChatEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Xabar yozing — operatorlarimiz 24/7 yordam berishga tayyor'**
  String get shSupportChatEmpty;

  /// No description provided for @shSupportChatTitle.
  ///
  /// In uz, this message translates to:
  /// **'Operator bilan chat'**
  String get shSupportChatTitle;

  /// No description provided for @shTripChatEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hali xabar yo\'q. Birinchi bo\'lib yozing!'**
  String get shTripChatEmpty;

  /// No description provided for @shTripChatTitle.
  ///
  /// In uz, this message translates to:
  /// **'Suhbat'**
  String get shTripChatTitle;

  /// No description provided for @shTripOptionAirConditioner.
  ///
  /// In uz, this message translates to:
  /// **'Konditsioner'**
  String get shTripOptionAirConditioner;

  /// No description provided for @shTripOptionBigLuggage.
  ///
  /// In uz, this message translates to:
  /// **'Katta bagaj'**
  String get shTripOptionBigLuggage;

  /// No description provided for @shTripOptionChildSeat.
  ///
  /// In uz, this message translates to:
  /// **'Bola o\'rindig\'i'**
  String get shTripOptionChildSeat;

  /// No description provided for @shTripOptionPet.
  ///
  /// In uz, this message translates to:
  /// **'Hayvon bilan'**
  String get shTripOptionPet;

  /// No description provided for @shTxBonus.
  ///
  /// In uz, this message translates to:
  /// **'Bonus'**
  String get shTxBonus;

  /// No description provided for @shTxTopUp.
  ///
  /// In uz, this message translates to:
  /// **'Hisobni to\'ldirish'**
  String get shTxTopUp;

  /// No description provided for @shTxTrip.
  ///
  /// In uz, this message translates to:
  /// **'Sayohat'**
  String get shTxTrip;

  /// No description provided for @shTxWithdrawal.
  ///
  /// In uz, this message translates to:
  /// **'Pul yechish'**
  String get shTxWithdrawal;

  /// No description provided for @shUpdateAction.
  ///
  /// In uz, this message translates to:
  /// **'Yangilash'**
  String get shUpdateAction;

  /// No description provided for @shUpdateAvailable.
  ///
  /// In uz, this message translates to:
  /// **'Ilovaning yangi versiyasi chiqdi'**
  String get shUpdateAvailable;

  /// No description provided for @shUpdateRequiredBody.
  ///
  /// In uz, this message translates to:
  /// **'Bu versiya endi ishlamaydi. Davom etish uchun yangi versiyani o\'rnating.'**
  String get shUpdateRequiredBody;

  /// No description provided for @shUpdateRequiredTitle.
  ///
  /// In uz, this message translates to:
  /// **'Ilovani yangilang'**
  String get shUpdateRequiredTitle;

  /// No description provided for @shValDigitsOnly.
  ///
  /// In uz, this message translates to:
  /// **'Faqat raqamlar kiriting'**
  String get shValDigitsOnly;

  /// No description provided for @shValFieldRequired.
  ///
  /// In uz, this message translates to:
  /// **'{field} bo\'sh bo\'lmasligi kerak'**
  String shValFieldRequired(String field);

  /// No description provided for @shValNameRequired.
  ///
  /// In uz, this message translates to:
  /// **'Ismni kiriting'**
  String get shValNameRequired;

  /// No description provided for @shValNameTooShort.
  ///
  /// In uz, this message translates to:
  /// **'Ism kamida 2 ta harfdan iborat bo\'lishi kerak'**
  String get shValNameTooShort;

  /// No description provided for @shValOtpLength.
  ///
  /// In uz, this message translates to:
  /// **'Kod 6 raqamdan iborat bo\'lishi kerak'**
  String get shValOtpLength;

  /// No description provided for @shValOtpRequired.
  ///
  /// In uz, this message translates to:
  /// **'Kodni kiriting'**
  String get shValOtpRequired;

  /// No description provided for @shValPhoneInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqami noto\'g\'ri (+998XXXXXXXXX)'**
  String get shValPhoneInvalid;

  /// No description provided for @shValPhoneRequired.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqamini kiriting'**
  String get shValPhoneRequired;

  /// No description provided for @shValThisFieldRequired.
  ///
  /// In uz, this message translates to:
  /// **'Bu maydon bo\'sh bo\'lmasligi kerak'**
  String get shValThisFieldRequired;

  /// No description provided for @shVerifDaysLeft.
  ///
  /// In uz, this message translates to:
  /// **'{days} kun qoldi'**
  String shVerifDaysLeft(int days);

  /// No description provided for @shVerifDaysOverdue.
  ///
  /// In uz, this message translates to:
  /// **'{days} kun kechikkan'**
  String shVerifDaysOverdue(int days);

  /// No description provided for @shVerifDueSoon.
  ///
  /// In uz, this message translates to:
  /// **'Muddati tugayapti'**
  String get shVerifDueSoon;

  /// No description provided for @shVerifExpiresToday.
  ///
  /// In uz, this message translates to:
  /// **'Bugun tugaydi'**
  String get shVerifExpiresToday;

  /// No description provided for @shVerifMissing.
  ///
  /// In uz, this message translates to:
  /// **'Yuklanmagan'**
  String get shVerifMissing;

  /// No description provided for @shVerifOk.
  ///
  /// In uz, this message translates to:
  /// **'Yaroqli'**
  String get shVerifOk;

  /// No description provided for @shVerifOverdue.
  ///
  /// In uz, this message translates to:
  /// **'Muddati o\'tgan'**
  String get shVerifOverdue;

  /// No description provided for @shVerifPendingReview.
  ///
  /// In uz, this message translates to:
  /// **'Tekshirilmoqda'**
  String get shVerifPendingReview;

  /// No description provided for @shVerifRejected.
  ///
  /// In uz, this message translates to:
  /// **'Rad etilgan'**
  String get shVerifRejected;

  /// No description provided for @shVerifUnknown.
  ///
  /// In uz, this message translates to:
  /// **'E\'tibor talab qiladi'**
  String get shVerifUnknown;

  /// No description provided for @shfActive.
  ///
  /// In uz, this message translates to:
  /// **'Smena faol'**
  String get shfActive;

  /// No description provided for @shfAlreadyActive.
  ///
  /// In uz, this message translates to:
  /// **'Sizda allaqachon faol smena bor'**
  String get shfAlreadyActive;

  /// No description provided for @shfBought.
  ///
  /// In uz, this message translates to:
  /// **'Smena faollashtirildi'**
  String get shfBought;

  /// No description provided for @shfBuy.
  ///
  /// In uz, this message translates to:
  /// **'Smena olish — {price}'**
  String shfBuy(String price);

  /// No description provided for @shfCancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get shfCancel;

  /// No description provided for @shfComparison.
  ///
  /// In uz, this message translates to:
  /// **'So\'nggi {days} kunda komissiyaga {commission} to\'ladingiz, smena bilan {passCost} bo\'lardi.'**
  String shfComparison(int days, String commission, String passCost);

  /// No description provided for @shfComparisonNoTrips.
  ///
  /// In uz, this message translates to:
  /// **'So\'nggi {days} kunda safar bo\'lmadi — taqqoslash uchun ma\'lumot yo\'q.'**
  String shfComparisonNoTrips(int days);

  /// No description provided for @shfConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Sotib olish'**
  String get shfConfirm;

  /// No description provided for @shfConfirmBody.
  ///
  /// In uz, this message translates to:
  /// **'Hamyoningizdan {price} yechiladi. {hours} soat davomida «{services}» safarlaridan komissiya olinmaydi. 1% soliq odatdagidek ushlanadi.'**
  String shfConfirmBody(String price, int hours, String services);

  /// No description provided for @shfConfirmTitle.
  ///
  /// In uz, this message translates to:
  /// **'Smena sotib olinsinmi?'**
  String get shfConfirmTitle;

  /// No description provided for @shfHoursMinutes.
  ///
  /// In uz, this message translates to:
  /// **'{hours} soat {minutes} daqiqa'**
  String shfHoursMinutes(int hours, int minutes);

  /// No description provided for @shfMinutes.
  ///
  /// In uz, this message translates to:
  /// **'{minutes} daqiqa'**
  String shfMinutes(int minutes);

  /// No description provided for @shfRemaining.
  ///
  /// In uz, this message translates to:
  /// **'{time} qoldi'**
  String shfRemaining(String time);

  /// No description provided for @shfSubtitle.
  ///
  /// In uz, this message translates to:
  /// **'{hours} soat komissiyasiz ishlang'**
  String shfSubtitle(int hours);

  /// No description provided for @shfTitle.
  ///
  /// In uz, this message translates to:
  /// **'Smena'**
  String get shfTitle;

  /// No description provided for @shfVerdictCommission.
  ///
  /// In uz, this message translates to:
  /// **'Komissiya {amount} arzonroq tushdi'**
  String shfVerdictCommission(String amount);

  /// No description provided for @shfVerdictEqual.
  ///
  /// In uz, this message translates to:
  /// **'Ikkalasi bir xil'**
  String get shfVerdictEqual;

  /// No description provided for @shfVerdictShift.
  ///
  /// In uz, this message translates to:
  /// **'Smena {amount} tejardi'**
  String shfVerdictShift(String amount);

  /// No description provided for @wdrAmountExceedsAvailable.
  ///
  /// In uz, this message translates to:
  /// **'Hozir ko\'pi bilan {amount} yechish mumkin'**
  String wdrAmountExceedsAvailable(String amount);

  /// No description provided for @wdrAvailable.
  ///
  /// In uz, this message translates to:
  /// **'Yechish mumkin: {amount}'**
  String wdrAvailable(String amount);

  /// No description provided for @wdrBonusNote.
  ///
  /// In uz, this message translates to:
  /// **'Bonus {amount} — komissiya va smenaga sarflanadi, yechib bo\'lmaydi'**
  String wdrBonusNote(String amount);

  /// No description provided for @wdrHoldNote.
  ///
  /// In uz, this message translates to:
  /// **'Karta orqali to\'ldirilgan {amount} {days} kundan keyin yechish mumkin'**
  String wdrHoldNote(String amount, String days);

  /// No description provided for @wdrNothingAvailable.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha yechib olinadigan mablag\' yo\'q'**
  String get wdrNothingAvailable;

  /// No description provided for @wltAmount.
  ///
  /// In uz, this message translates to:
  /// **'Summa'**
  String get wltAmount;

  /// No description provided for @wltAmountHint.
  ///
  /// In uz, this message translates to:
  /// **'Summani kiriting'**
  String get wltAmountHint;

  /// No description provided for @wltAmountRange.
  ///
  /// In uz, this message translates to:
  /// **'{min} dan {max} gacha'**
  String wltAmountRange(String min, String max);

  /// No description provided for @wltCallFailed.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'ng\'iroq qilib bo\'lmadi. Raqam: {phone}'**
  String wltCallFailed(String phone);

  /// No description provided for @wltCallOperator.
  ///
  /// In uz, this message translates to:
  /// **'Operatorga qo\'ng\'iroq: {phone}'**
  String wltCallOperator(String phone);

  /// No description provided for @wltContinuePending.
  ///
  /// In uz, this message translates to:
  /// **'To\'lovni davom ettirish'**
  String get wltContinuePending;

  /// No description provided for @wltCurrentBalance.
  ///
  /// In uz, this message translates to:
  /// **'Joriy balans'**
  String get wltCurrentBalance;

  /// No description provided for @wltDisabledBody.
  ///
  /// In uz, this message translates to:
  /// **'Ilovadan to\'ldirish hozircha yoqilmagan. Operatorga qo\'ng\'iroq qiling — u hamyoningizni to\'ldiradi.'**
  String get wltDisabledBody;

  /// No description provided for @wltDisabledTitle.
  ///
  /// In uz, this message translates to:
  /// **'Operator orqali to\'ldirish'**
  String get wltDisabledTitle;

  /// No description provided for @wltDone.
  ///
  /// In uz, this message translates to:
  /// **'Tayyor'**
  String get wltDone;

  /// No description provided for @wltFailedBody.
  ///
  /// In uz, this message translates to:
  /// **'Pul yechilmadi. Qayta urinib ko\'ring yoki boshqa usulni tanlang.'**
  String get wltFailedBody;

  /// No description provided for @wltFailedTitle.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov o\'tmadi'**
  String get wltFailedTitle;

  /// No description provided for @wltHistory.
  ///
  /// In uz, this message translates to:
  /// **'To\'ldirishlar tarixi'**
  String get wltHistory;

  /// No description provided for @wltHistoryEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hali to\'ldirish bo\'lmagan'**
  String get wltHistoryEmpty;

  /// No description provided for @wltNewBalance.
  ///
  /// In uz, this message translates to:
  /// **'Yangi balans: {balance}'**
  String wltNewBalance(String balance);

  /// No description provided for @wltNoSupportPhone.
  ///
  /// In uz, this message translates to:
  /// **'Operator raqami topilmadi — qo\'llab-quvvatlash chatiga yozing.'**
  String get wltNoSupportPhone;

  /// No description provided for @wltOpenCheckoutAgain.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov sahifasini qayta ochish'**
  String get wltOpenCheckoutAgain;

  /// No description provided for @wltPay.
  ///
  /// In uz, this message translates to:
  /// **'{amount} to\'lash'**
  String wltPay(String amount);

  /// No description provided for @wltProvider.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov usuli'**
  String get wltProvider;

  /// No description provided for @wltRefundClawbackFallback.
  ///
  /// In uz, this message translates to:
  /// **'Mijozga karta to\'lovi qaytarildi — shu buyurtma bo\'yicha ulushingiz hamyondan yechildi.'**
  String get wltRefundClawbackFallback;

  /// No description provided for @wltReminderFallback.
  ///
  /// In uz, this message translates to:
  /// **'Restoran va do\'kon bilan hisob-kitob hamyon orqali bo\'ladi — hamyoningizni to\'ldiring.'**
  String get wltReminderFallback;

  /// No description provided for @wltShowPending.
  ///
  /// In uz, this message translates to:
  /// **'Ochiq to\'lovlarni ko\'rish'**
  String get wltShowPending;

  /// No description provided for @wltStatusCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilindi'**
  String get wltStatusCancelled;

  /// No description provided for @wltStatusExpired.
  ///
  /// In uz, this message translates to:
  /// **'Muddati o\'tdi'**
  String get wltStatusExpired;

  /// No description provided for @wltStatusFailed.
  ///
  /// In uz, this message translates to:
  /// **'O\'tmadi'**
  String get wltStatusFailed;

  /// No description provided for @wltStatusPaid.
  ///
  /// In uz, this message translates to:
  /// **'To\'landi'**
  String get wltStatusPaid;

  /// No description provided for @wltStatusPending.
  ///
  /// In uz, this message translates to:
  /// **'Kutilmoqda'**
  String get wltStatusPending;

  /// No description provided for @wltStillPending.
  ///
  /// In uz, this message translates to:
  /// **'Hali tasdiqlanmadi. Pul yechilgan bo\'lsa, u avtomatik tushadi — tarixda kuzating.'**
  String get wltStillPending;

  /// No description provided for @wltSuccessBody.
  ///
  /// In uz, this message translates to:
  /// **'{amount} hamyoningizga tushdi'**
  String wltSuccessBody(String amount);

  /// No description provided for @wltSuccessTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hamyon to\'ldirildi'**
  String get wltSuccessTitle;

  /// No description provided for @wltTooManyPending.
  ///
  /// In uz, this message translates to:
  /// **'Sizda {count} ta tugallanmagan to\'lov bor. Avval ularni yakunlang yoki bekor bo\'lishini kuting.'**
  String wltTooManyPending(String count);

  /// No description provided for @wltTooManyPendingNoCount.
  ///
  /// In uz, this message translates to:
  /// **'Sizda tugallanmagan to\'lovlar ko\'p. Avval ularni yakunlang yoki bekor bo\'lishini kuting.'**
  String get wltTooManyPendingNoCount;

  /// No description provided for @wltTopUpShort.
  ///
  /// In uz, this message translates to:
  /// **'To\'ldirish'**
  String get wltTopUpShort;

  /// No description provided for @wltTopUpTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hamyonni to\'ldirish'**
  String get wltTopUpTitle;

  /// No description provided for @wltTryAgain.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get wltTryAgain;

  /// No description provided for @wltUpdGeneric.
  ///
  /// In uz, this message translates to:
  /// **'Hamyon yangilandi: {amount}'**
  String wltUpdGeneric(String amount);

  /// No description provided for @wltUpdManual.
  ///
  /// In uz, this message translates to:
  /// **'Operator hamyonni tuzatdi: {amount}'**
  String wltUpdManual(String amount);

  /// No description provided for @wltUpdRefundClawback.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov mijozga qaytarildi — ulush hamyondan yechildi: {amount}'**
  String wltUpdRefundClawback(String amount);

  /// No description provided for @wltUpdShiftRefund.
  ///
  /// In uz, this message translates to:
  /// **'Smena puli qaytarildi: {amount}'**
  String wltUpdShiftRefund(String amount);

  /// No description provided for @wltUpdTopup.
  ///
  /// In uz, this message translates to:
  /// **'Hamyon to\'ldirildi: {amount}'**
  String wltUpdTopup(String amount);

  /// No description provided for @wltUpdTopupReversal.
  ///
  /// In uz, this message translates to:
  /// **'To\'ldirish bekor qilindi: {amount}'**
  String wltUpdTopupReversal(String amount);

  /// No description provided for @wltUpdVendorReversal.
  ///
  /// In uz, this message translates to:
  /// **'Do\'konga o\'tkazma qaytarildi: {amount}'**
  String wltUpdVendorReversal(String amount);

  /// No description provided for @wltValAmountEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Summani kiriting'**
  String get wltValAmountEmpty;

  /// No description provided for @wltValAmountInvalid.
  ///
  /// In uz, this message translates to:
  /// **'Faqat raqam kiriting'**
  String get wltValAmountInvalid;

  /// No description provided for @wltValAmountMax.
  ///
  /// In uz, this message translates to:
  /// **'Eng ko\'p summa — {max}'**
  String wltValAmountMax(String max);

  /// No description provided for @wltValAmountMin.
  ///
  /// In uz, this message translates to:
  /// **'Eng kam summa — {min}'**
  String wltValAmountMin(String min);

  /// No description provided for @wltVendorInsufficientBody.
  ///
  /// In uz, this message translates to:
  /// **'Naqd buyurtmada tovar puli do\'konga hamyoningizdan o\'tkaziladi. Hamyonni to\'ldirib, qayta qabul qiling.'**
  String get wltVendorInsufficientBody;

  /// No description provided for @wltVendorInsufficientTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hamyonda mablag\' yetarli emas'**
  String get wltVendorInsufficientTitle;

  /// No description provided for @wltWaitingBody.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov tizimi tasdiqlashi bilan pul hamyonga tushadi. Odatda bir necha soniya.'**
  String get wltWaitingBody;

  /// No description provided for @wltWaitingTitle.
  ///
  /// In uz, this message translates to:
  /// **'To\'lov tasdiqlanishi kutilmoqda'**
  String get wltWaitingTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
