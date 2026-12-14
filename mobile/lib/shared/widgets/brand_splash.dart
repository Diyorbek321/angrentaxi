import 'dart:math' as math;

import 'package:angren_taxi/core/config/app_motion.dart';
import 'package:angren_taxi/core/config/app_theme.dart';
import 'package:angren_taxi/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Brend belgisi rasmi — native kirish ekranlaridagi (iOS LaunchScreen,
/// Android launch_background) bilan AYNAN bir manbadan chizilgan:
/// `tool/generate_brand_assets.py`.
const String kBrandMarkAsset = 'assets/images/brand_mark.png';

/// Ilova ochilayotgandagi birinchi Flutter ekrani.
///
/// Native kirish ekrani (sariq fon, markazda 160pt belgi) bilan PIKSELMA-PIKSEL
/// bir xil boshlanadi — shuning uchun o'tish sezilmaydi; keyin belgi sekin
/// "nafas oladi" va ostida uchta nuqta yuklanishni bildiradi. Ilgari bu
/// yerda bo'sh oq ekran, keyin oq fonda spinner chiqardi.
class BrandSplash extends StatefulWidget {
  const BrandSplash({super.key});

  @override
  State<BrandSplash> createState() => _BrandSplashState();
}

class _BrandSplashState extends State<BrandSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Sariq fonda qora status-bar ikonkalari.
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: kCta,
        body: Semantics(
          label: context.l10n.shLoading,
          liveRegion: true,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Belgi markazda — native ekrandagi bilan bir xil o'lcham.
              AnimatedBuilder(
                animation: _c,
                builder: (context, child) {
                  final t = math.sin(_c.value * 2 * math.pi);
                  return Transform.scale(scale: 1 + 0.025 * t, child: child);
                },
                child: const ExcludeSemantics(
                  child: Image(
                    image: AssetImage(kBrandMarkAsset),
                    width: 160,
                    height: 160,
                  ),
                ),
              ),
              Align(
                alignment: const Alignment(0, 0.42),
                child: _Dots(controller: _c),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.controller});
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Opacity(
                  // Har nuqta navbat bilan yonadi.
                  opacity: 0.25 +
                      0.75 *
                          (0.5 +
                              0.5 *
                                  math.sin((controller.value - i * 0.18) *
                                      2 *
                                      math.pi)),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: kOnCta,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Kichik brend belgisi (kirish ekrani sarlavhasi va h.k.): sariq yumaloq
/// kvadrat ichida "AT" + shashka — ilova ikonkasining o'zi.
class AppBrandMark extends StatelessWidget {
  const AppBrandMark({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: kCta,
          borderRadius: BorderRadius.circular(size * 0.26),
          boxShadow: [
            BoxShadow(
              color: kCtaShadow.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Image.asset(kBrandMarkAsset, width: size, height: size),
      ),
    );
  }
}
