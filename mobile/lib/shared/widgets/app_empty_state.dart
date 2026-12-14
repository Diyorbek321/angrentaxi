import 'package:angren_taxi/core/config/app_motion.dart';
import 'package:angren_taxi/core/config/app_theme.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

// ============================================================================
// BO'SH HOLAT (empty state) — umumiy vidjet.
//
// Har bir ro'yxat/katalog ekrani uch holatga ega bo'lishi SHART:
//   yuklanmoqda  → `AppSkeleton*` (spinner emas)
//   bo'sh        → `AppEmptyState`
//   xato         → `AppErrorState` (shared/widgets/error_widget.dart)
//
// Ikonka `kInkSubtle` (3.67:1 — UI elementi sifatida o'tadi), sarlavha `kInk`,
// izoh `kInkMuted` (5.47:1). Ikonka dekorativ, shuning uchun
// `ExcludeSemantics` bilan o'raladi — ekran o'quvchi faqat matnni o'qiydi.
// ============================================================================

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  /// Dekorativ ikonka — ma'no tashimaydi, matn uni takrorlaydi.
  final IconData icon;

  /// Nima yo'qligini bir jumlada aytadi.
  final String title;

  /// Nima qilish kerakligini tushuntiradi (ixtiyoriy).
  final String? message;

  final String? actionLabel;
  final VoidCallback? onAction;

  /// Karta ichida yoki sheet'da ishlatilganda kichikroq variant.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final iconBox = compact ? 64.0 : 88.0;
    final iconSize = compact ? 30.0 : 40.0;

    return Semantics(
      container: true,
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: kSpace6,
            vertical: compact ? kSpace5 : kSpace8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppStateIllustration(
                icon: icon,
                size: iconBox,
                iconSize: iconSize,
              ),
              SizedBox(height: compact ? kSpace3 : kSpace5),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: compact ? kFontTitle : kFontH3,
                  fontWeight: FontWeight.w800,
                  color: kInk,
                ),
              ),
              if (message != null) ...[
                const SizedBox(height: kSpace2),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: kFontBody,
                    height: 1.45,
                    color: kInkMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                SizedBox(height: compact ? kSpace4 : kSpace6),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 180),
                  child: ElevatedButton(
                    onPressed: onAction,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(180, kControlHeight),
                    ),
                    child: Text(actionLabel!),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}


/// Bo'sh/xato holatlar uchun brend illyustratsiyasi — kulrang doiradagi
/// kulrang ikonka o'rniga: sariq dog', ustida biroz qiyshaygan oq "kartochka"
/// va qora ikonka, atrofida mayda bezak nuqtalar. Rasm fayli emas — ranglar
/// tokenlardan, shuning uchun brend o'zgarsa o'zi moslashadi.
///
/// Dekorativ: butunlay `ExcludeSemantics` — ma'noni sarlavha matni beradi.
/// Kirishda yumshoq "pop" (harakat kamaytirilgan bo'lsa — yo'q).
class AppStateIllustration extends StatelessWidget {
  const AppStateIllustration({
    super.key,
    required this.icon,
    this.size = 88,
    this.iconSize = 40,
    this.tone = AppStateTone.brand,
  });

  final IconData icon;

  /// Markaziy kartochka emas, BUTUN kompozitsiyaning asosi (doira diametri).
  final double size;
  final double iconSize;
  final AppStateTone tone;

  @override
  Widget build(BuildContext context) {
    final (tint, accent, ink) = switch (tone) {
      AppStateTone.brand => (kMintTint, kCta, kInk),
      AppStateTone.error => (kErrorLight, kError, kErrorDeep),
    };
    // Kompozitsiya AYNAN `size` ichiga sig'adi — eski ikonka doirasi bilan
    // bir xil joy egallaydi (tor joylarda — qidiruv natijasi, kichik ekran —
    // toshib ketmaydi).
    final s = size;
    final card = size * 0.64;
    final glyph = math.min(iconSize, card * 0.56);

    final art = SizedBox(
      width: s,
      height: s,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Asosiy dog'.
          Container(
            width: s * 0.92,
            height: s * 0.92,
            decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
          ),
          // Aksent doira — yuqori o'ngda.
          Positioned(
            top: s * 0.06,
            right: s * 0.08,
            child: Container(
              width: s * 0.2,
              height: s * 0.2,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
          ),
          // Mayda qora nuqta — pastki chapda.
          Positioned(
            bottom: s * 0.14,
            left: s * 0.08,
            child: Container(
              width: s * 0.08,
              height: s * 0.08,
              decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
            ),
          ),
          // Halqa — pastki o'ngda.
          Positioned(
            bottom: s * 0.06,
            right: s * 0.2,
            child: Container(
              width: s * 0.14,
              height: s * 0.14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: accent, width: s * 0.03),
              ),
            ),
          ),
          // Kartochka.
          Transform.rotate(
            angle: -6 * math.pi / 180,
            child: Container(
              width: card,
              height: card,
              decoration: BoxDecoration(
                color: kSurface,
                borderRadius: BorderRadius.circular(card * 0.3),
                boxShadow: [
                  BoxShadow(
                    color: kInk.withValues(alpha: 0.10),
                    blurRadius: s * 0.18,
                    offset: Offset(0, s * 0.07),
                  ),
                ],
              ),
              child: Icon(icon, size: glyph, color: ink),
            ),
          ),
        ],
      ),
    );

    // TweenAnimationBuilder — taymer qoldirmaydi (vidjet o'chsa animatsiya
    // ham to'xtaydi), harakat kamaytirilganda davomiylik nolga tushadi.
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: AppMotion.duration(context, const Duration(milliseconds: 420)),
        curve: Curves.easeOutBack,
        builder: (context, t, child) => Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.scale(scale: 0.85 + 0.15 * t, child: child),
        ),
        child: art,
      ),
    );
  }
}

/// Illyustratsiya rang ohangi.
enum AppStateTone { brand, error }
