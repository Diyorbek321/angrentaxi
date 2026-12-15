import 'dart:async';

import 'package:angren_taxi/core/platform/device_identity.dart';
import 'package:angren_taxi/features/passenger/order_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// Barcha testlar uchun umumiy sozlama.
///
/// Yo'lovchi safar holatini davriy tekshiradi (`OrderProvider.syncInterval`).
/// Widget testlarida ochiq qolgan davriy taymer "A Timer is still pending"
/// bilan testni yiqitadi, shuning uchun u standart holda o'chiriladi —
/// uni tekshiradigan test oralig'ni o'zi beradi. Qurilma ID si ham shunday.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  OrderProvider.defaultSyncInterval = null;
  // Har bir so'rov qurilma ID sini oladi; testda platforma kanali yo'q.
  DeviceIdentity.instance = DeviceIdentity.fixed(null);
  // Faqat widget testlarida (binding allaqachon bor) — sof unit testlarda
  // binding'ni majburan yaratish HttpClient'ni 400 qaytaradigan mock bilan
  // almashtiradi va haqiqiy localhost so'rovlari yiqiladi.
  setUpAll(() async {
    if (BindingBase.debugBindingType() == null) return;
    await _preloadBrandFonts();
  });
  await testMain();
}

/// Plus Jakarta Sans shriftlarini testlar boshlanishidan OLDIN yuklaydi.
///
/// Mavzu (`app_theme.dart`) GoogleFonts orqali shriftni `assets/google_fonts/`
/// dan asinxron yuklaydi. Yuklash tugagach dvigatel `fontsChange` xabarini
/// yuboradi va matn qayta joylashtirish uchun kadr rejalashtiriladi. Agar bu
/// fayldagi BIRINCHI test tugagandan keyin sodir bo'lsa, test "An animation is
/// still running even after the widget tree was disposed" bilan yiqiladi.
/// Shriftlar bir marta (izolyat bo'yicha) oldindan yuklansa, bu sodir bo'lmaydi.
Future<void> _preloadBrandFonts() async {
  // Ilovadagi kabi: shrift faqat assetdan — testda tarmoq yo'q.
  GoogleFonts.config.allowRuntimeFetching = false;
  // Assetda mavjud og'irliklar: Regular, Medium, SemiBold, Bold, ExtraBold.
  for (final w in const [
    FontWeight.w400,
    FontWeight.w500,
    FontWeight.w600,
    FontWeight.w700,
    FontWeight.w800,
  ]) {
    GoogleFonts.plusJakartaSans(fontWeight: w);
  }
  await GoogleFonts.pendingFonts();
}
