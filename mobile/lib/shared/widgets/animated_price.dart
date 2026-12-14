import 'package:angren_taxi/core/config/app_motion.dart';
import 'package:angren_taxi/shared/utils/formatters.dart';
import 'package:flutter/material.dart';

/// Narx o'zgarganda eski qiymatdan yangisiga SANAB o'tadigan matn.
///
/// Tarif almashtirilganda "13 000 → 25 000" bir kadrda sakramaydi —
/// raqamlar aylanib, yangi narxga yetadi. Ko'z farqni "o'qiydi":
/// narx oshdimi yoki tushdimi, sanash yo'nalishidan bilinadi.
///
/// - Birinchi qurilishda animatsiya YO'Q (ekran ochilganda narx tayyor).
/// - Raqamlar `tabularFigures` — kenglik har kadrda sakramaydi.
/// - Harakat kamaytirilgan bo'lsa — darhol yangi qiymat.
class AnimatedPrice extends StatelessWidget {
  const AnimatedPrice({
    super.key,
    required this.amount,
    required this.style,
    this.format = Formatters.formatPrice,
    this.duration = const Duration(milliseconds: 450),
  });

  final double amount;
  final TextStyle style;
  final String Function(double) format;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      // Ekran o'quvchi oraliq raqamlarni emas, faqat yakuniy narxni eshitadi.
      label: format(amount),
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: amount),
        duration: AppMotion.duration(context, duration),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => Text(
          // Oraliq qiymatlar 100 so'mga yaxlitlanadi — "13 047" kabi
          // tasodifiy raqamlar ko'zni chalg'itmaydi.
          format(value == amount ? amount : (value / 100).round() * 100.0),
          maxLines: 1,
          style: style.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
