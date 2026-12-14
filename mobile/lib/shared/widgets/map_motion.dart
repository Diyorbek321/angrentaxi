import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:latlong2/latlong.dart';

/// Xarita effektlari uchun sof hisob-kitob (vidjet va MapLibre'dan
/// mustaqil — to'liq sinaladi).
///
/// MapLibre qatlamlari Flutter animatsiyasi bilan chizilmaydi: har kadrda
/// native tomonga yangi qiymat yuboriladi. Shuning uchun "qaysi kadrda
/// nima ko'rinadi" mantig'i shu yerda, yuborish esa `AppVectorMap` da.
class MapMotion {
  const MapMotion._();

  /// Marshrut chizilish davomiyligi. 0.9 s — ko'z kuzatib ulguradi, lekin
  /// narxni kutayotgan yo'lovchini ushlab turmaydi.
  static const Duration routeReveal = Duration(milliseconds: 900);

  /// Marker "qo'nish" davomiyligi.
  static const Duration pop = Duration(milliseconds: 420);

  /// To'lqin davri: sokin nafas, diqqatni tortib olmaydi.
  static const Duration pulsePeriod = Duration(milliseconds: 2000);

  /// Qidiruv radari tezroq — "ish ketyapti" hissi.
  static const Duration radarPeriod = Duration(milliseconds: 1600);

  /// Marshrutni [t] (0..1) ulushigacha qirqadi — MASOFA bo'yicha, nuqtalar
  /// soni bo'yicha emas: OSRM burilishlarda nuqtalarni zich, to'g'ri yo'lda
  /// siyrak beradi, nuqta bo'yicha chizilsa chiziq notekis "sakrab" o'sardi.
  ///
  /// Oxirgi nuqta segment ichida interpolyatsiya qilinadi. `t <= 0` da bo'sh
  /// ro'yxat (bitta nuqtali LineString GeoJSON'da yaroqsiz).
  static List<LatLng> routePrefix(List<LatLng> points, double t) {
    if (points.length < 2 || t <= 0) return const [];
    if (t >= 1) return points;

    final lengths = <double>[];
    var total = 0.0;
    for (var i = 1; i < points.length; i++) {
      final d = _planar(points[i - 1], points[i]);
      lengths.add(d);
      total += d;
    }
    if (total == 0) return points;

    final target = total * t;
    var walked = 0.0;
    final out = <LatLng>[points.first];
    for (var i = 0; i < lengths.length; i++) {
      final seg = lengths[i];
      if (walked + seg >= target) {
        final f = seg == 0 ? 0.0 : (target - walked) / seg;
        final a = points[i], b = points[i + 1];
        out.add(LatLng(
          a.latitude + (b.latitude - a.latitude) * f,
          a.longitude + (b.longitude - a.longitude) * f,
        ));
        return out;
      }
      walked += seg;
      out.add(points[i + 1]);
    }
    return points;
  }

  /// Shahar miqyosida tekis yaqinlashish yetarli (ulush hisoblanadi,
  /// metr emas). Uzunlik kenglik kosinusi bilan to'g'rilanadi.
  static double _planar(LatLng a, LatLng b) {
    final k = math.cos(a.latitude * math.pi / 180);
    final dx = (b.longitude - a.longitude) * k;
    final dy = b.latitude - a.latitude;
    return math.sqrt(dx * dx + dy * dy);
  }

  /// Yangi marshrut CHIZILIB chiqsinmi, yoki shunchaki almashsinmi.
  ///
  /// Chiziladi: birinchi paydo bo'lishda va manzil (oxirgi nuqta) o'zgarganda.
  /// Almashadi: faqat boshlanish siljiganda — haydovchi yo'lda ketayotganda
  /// marshrut har bir necha soniyada qayta hisoblanadi va har safar noldan
  /// chizilsa, xarita "miltillab" turardi.
  static bool shouldRevealRoute(List<LatLng> previous, List<LatLng> next) {
    if (next.length < 2) return false;
    if (previous.length < 2) return true;
    const distance = Distance();
    return distance(previous.last, next.last) > 30;
  }

  /// Marker o'lchami ko'paytuvchisi: 0 dan biroz oshib (1.12) 1 ga qaytadi —
  /// pin xaritaga "qo'nadi".
  static double popScale(double t) {
    if (t <= 0) return 0;
    if (t >= 1) return 1;
    return Curves.easeOutBack.transform(t);
  }

  /// To'lqinning [phase] (0..1) dagi holati: radius kengayadi, shaffoflik
  /// so'nadi. Ease-out — to'lqin tez tug'ilib, sekin eriydi (suv halqasi).
  static PulseFrame pulse(
    double phase, {
    required double minRadius,
    required double maxRadius,
    required double maxOpacity,
  }) {
    final p = phase.clamp(0.0, 1.0);
    final eased = Curves.easeOut.transform(p);
    return PulseFrame(
      radius: minRadius + (maxRadius - minRadius) * eased,
      opacity: maxOpacity * (1 - p),
    );
  }
}

class PulseFrame {
  const PulseFrame({required this.radius, required this.opacity});

  final double radius;
  final double opacity;
}
