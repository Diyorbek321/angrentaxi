// Brend aktivlari shartnomasi: ikonka shrifti ulangan, native kirish
// ekranlari Flutter'ning BrandSplash bilan BIR XIL rangda.
//
// ⚠️ NIMANI QO'RIQLAYDI. Kirish ekranining rangi uch joyda yashaydi (iOS
// storyboard, Android colors.xml, Dart kCta). Bittasi o'zgarib qolsa ilova
// ochilishida sariq → boshqa rang "miltillashi" paydo bo'ladi.
import 'dart:io';

import 'package:angren_taxi/core/config/app_icons.dart';
import 'package:angren_taxi/core/config/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

String _hex(int argb) =>
    (argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();

void main() {
  test('AppIcons shrifti pubspec da ro\'yxatdan o\'tgan va fayl bor', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('family: AppIcons'));
    expect(pubspec, contains('asset: assets/fonts/app_icons.ttf'));
    expect(File('assets/fonts/app_icons.ttf').existsSync(), isTrue);
  });

  test('AppIcons kodlari takrorlanmaydi va bitta oilada', () {
    final points = AppIcons.all.values.map((i) => i.codePoint).toList();
    expect(points.toSet().length, points.length);
    for (final icon in AppIcons.all.values) {
      expect(icon.fontFamily, 'AppIcons');
    }
  });

  test('Android kirish ekrani foni = kCta', () {
    final colors =
        File('android/app/src/main/res/values/colors.xml').readAsStringSync();
    expect(colors, contains('"brand_yellow">#FF${_hex(kCta.toARGB32())}'));
    for (final dir in ['drawable', 'drawable-v21']) {
      final bg = File('android/app/src/main/res/$dir/launch_background.xml')
          .readAsStringSync();
      expect(bg, contains('@color/brand_yellow'), reason: dir);
      expect(bg, contains('@drawable/launch_logo'), reason: dir);
    }
  });

  test('iOS LaunchScreen foni = kCta', () {
    final sb = File('ios/Runner/Base.lproj/LaunchScreen.storyboard')
        .readAsStringSync();
    final m = RegExp(
      r'key="backgroundColor" red="([\d.]+)" green="([\d.]+)" blue="([\d.]+)"',
    ).firstMatch(sb)!;
    int c(int i) => (double.parse(m.group(i)!) * 255).round();
    expect(
      (c(1) << 16) | (c(2) << 8) | c(3),
      kCta.toARGB32() & 0xFFFFFF,
    );
  });

  test('Flutter BrandSplash rasmi mavjud', () {
    expect(File('assets/images/brand_mark.png').existsSync(), isTrue);
  });
}
