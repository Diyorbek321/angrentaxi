import 'package:angren_taxi/core/config/app_icons.dart';
import 'package:angren_taxi/core/config/app_theme.dart';
import 'package:angren_taxi/shared/widgets/app_button.dart';
import 'package:angren_taxi/shared/widgets/app_empty_state.dart';
import 'package:angren_taxi/shared/widgets/app_skeleton.dart';
import 'package:angren_taxi/shared/widgets/app_status_badge.dart';
import 'package:angren_taxi/shared/widgets/error_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

/// Dizayn tizimining umumiy vidjetlari uchun testlar.
///
/// Bu testlar KO'RINISHNI emas, **shartnomani** tasdiqlaydi:
///   - asosiy tugma sariq `kCta` + qora yozuv (10.90:1), oq yozuv EMAS
///   - holat faqat rang bilan berilmaydi (ikonka + matn ham bor)
///   - tegish maydonlari 48dp dan kichik emas
///   - yuklanish skeleton bilan, ekran o'quvchi uchun e'lon qilinadi
Widget _host(Widget child) => MaterialApp(
      theme: appTheme,
      home: Scaffold(body: child),
    );

/// Skeleton uzluksiz shimmer bilan chiziladi. Testda uni `disableAnimations`
/// orqali to'xtatamiz — bu ayni paytda "prefers-reduced-motion" yo'lini ham
/// tekshiradi (animatsiya o'chirilganda skeleton statik qolishi shart).
Widget _hostReducedMotion(Widget child) => MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: _host(child),
    );

void main() {
  group('AppButton', () {
    testWidgets('asosiy tugma sariq kCta, yozuv qora kOnCta', (tester) async {
      await tester.pumpWidget(
        _host(AppButton(label: 'Davom etish', onPressed: () {})),
      );

      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      final bg = button.style!.backgroundColor!
          .resolve(<WidgetState>{});

      // Brend (2026-12-14): asosiy tugma SARIQ, yozuv QORA (10.90:1).
      expect(bg, kCta);
      final fg = button.style!.foregroundColor!.resolve(<WidgetState>{});
      expect(fg, kOnCta);
      // Sariq ustida oq matn ~1.6:1 — tugmada bo'lishi mumkin emas.
      expect(fg, isNot(const Color(0xFFFFFFFF)));
    });

    testWidgets('disabled holat kPrimaryDisabled fon + kInkMuted yozuv',
        (tester) async {
      await tester.pumpWidget(
        _host(const AppButton(label: 'Davom etish', onPressed: null)),
      );

      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(button.onPressed, isNull);
      expect(
        button.style!.backgroundColor!.resolve(<WidgetState>{WidgetState.disabled}),
        kPrimaryDisabled,
      );
      expect(
        button.style!.foregroundColor!.resolve(<WidgetState>{WidgetState.disabled}),
        kInkMuted,
      );
    });

    testWidgets('pressed holatda fon to\'qlashadi, matn qora qoladi',
        (tester) async {
      await tester.pumpWidget(
        _host(AppButton(label: 'Davom etish', onPressed: () {})),
      );

      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(
        button.style!.backgroundColor!.resolve(<WidgetState>{WidgetState.pressed}),
        kCtaPressed,
      );
      expect(
        button.style!.foregroundColor!.resolve(<WidgetState>{WidgetState.pressed}),
        kOnCta,
      );
    });

    testWidgets('balandligi hech qachon 48dp dan kichik emas', (tester) async {
      await tester.pumpWidget(
        _host(AppButton(label: 'Kichik', onPressed: () {}, height: 20)),
      );

      expect(
        tester.getSize(find.byType(ElevatedButton)).height,
        greaterThanOrEqualTo(kMinTapTarget),
      );
    });

    testWidgets('yuklanish holati ekran o\'quvchiga e\'lon qilinadi',
        (tester) async {
      await tester.pumpWidget(
        _host(AppButton(label: 'Yuborish', onPressed: () {}, isLoading: true)),
      );

      final semantics = tester.getSemantics(find.byType(AppButton));
      expect(semantics.value, 'Yuklanmoqda');
      expect(semantics.hasFlag(SemanticsFlag.isButton), isTrue);
    });
  });

  group('AppStatusBadge', () {
    testWidgets('holat rang bilan YOLG\'IZ qolmaydi — ikonka ham bor',
        (tester) async {
      await tester.pumpWidget(
        _host(const AppStatusBadge(
          label: 'Yakunlandi',
          tone: AppStatusTone.success,
        )),
      );

      expect(find.text('Yakunlandi'), findsOneWidget);
      // Uchinchi signal: shakl (ikonka) — rangni ko'rmaydiganlar uchun.
      expect(find.byIcon(AppIcons.checkCircleFill), findsOneWidget);
    });

    testWidgets('har bir tone farqli ikonkaga ega', (tester) async {
      final icons = AppStatusTone.values.map((t) => t.icon).toSet();
      expect(icons.length, AppStatusTone.values.length);
    });

    testWidgets('success — yashil semantika (yashil tint ustida 4.95:1)',
        (tester) async {
      expect(AppStatusTone.success.foreground, kSuccessDeep);
      expect(AppStatusTone.success.background, kSuccessLight);
      // Jarayondagi oqim — brend sarig'i, qora matn.
      expect(AppStatusTone.brand.foreground, kInk);
      expect(AppStatusTone.brand.background, kMintTint);
      expect(AppStatusTone.danger.foreground, kErrorDeep);
      expect(AppStatusTone.warning.foreground, kWarningDeep);
      expect(AppStatusTone.info.foreground, kInfoDeep);
    });

    testWidgets('ekran o\'quvchi uchun "Holat: ..." deb o\'qiladi',
        (tester) async {
      await tester.pumpWidget(
        _host(const AppStatusBadge(
          label: 'Bekor qilindi',
          tone: AppStatusTone.danger,
        )),
      );

      expect(
        tester.getSemantics(find.byType(AppStatusBadge)).label,
        'Holat: Bekor qilindi',
      );
    });
  });

  group('AppEmptyState', () {
    testWidgets('sarlavha, izoh va harakat tugmasini ko\'rsatadi',
        (tester) async {
      var tapped = false;
      await tester.pumpWidget(_host(AppEmptyState(
        icon: AppIcons.receipt,
        title: 'Buyurtmalar yo\'q',
        message: 'Birinchi buyurtmangizni bering',
        actionLabel: 'Buyurtma berish',
        onAction: () => tapped = true,
      )));

      expect(find.text('Buyurtmalar yo\'q'), findsOneWidget);
      expect(find.text('Birinchi buyurtmangizni bering'), findsOneWidget);

      await tester.tap(find.text('Buyurtma berish'));
      expect(tapped, isTrue);
    });

    testWidgets('harakat tugmasi 48dp dan past emas', (tester) async {
      await tester.pumpWidget(_host(AppEmptyState(
        icon: AppIcons.searchX,
        title: 'Topilmadi',
        actionLabel: 'Qayta izlash',
        onAction: () {},
      )));

      expect(
        tester.getSize(find.byType(ElevatedButton)).height,
        greaterThanOrEqualTo(kMinTapTarget),
      );
    });
  });

  group('Xato holati', () {
    testWidgets('AppErrorState xabar va qayta urinish tugmasini beradi',
        (tester) async {
      var retried = false;
      await tester.pumpWidget(_host(AppErrorState(
        message: 'Tarmoqqa ulanib bo\'lmadi',
        onRetry: () => retried = true,
      )));

      expect(find.text('Xatolik yuz berdi'), findsOneWidget);
      expect(find.text('Tarmoqqa ulanib bo\'lmadi'), findsOneWidget);

      await tester.tap(find.text('Qayta urinish'));
      expect(retried, isTrue);
    });

    testWidgets('InlineErrorWidget xato matnini kErrorDeep bilan chizadi',
        (tester) async {
      await tester.pumpWidget(
        _host(const InlineErrorWidget(message: 'Summa noto\'g\'ri')),
      );

      // Matn semantikada, shuning uchun vidjet daraxtidan olinadi.
      final text = tester.widget<Text>(
        find.descendant(
          of: find.byType(InlineErrorWidget),
          matching: find.byType(Text),
        ),
      );
      // kError (3.91:1) matn uchun yetarli emas — kErrorDeep (6.47:1) kerak.
      expect(text.style!.color, kErrorDeep);
      expect(text.style!.color, isNot(kError));
    });
  });

  group('Skeleton', () {
    testWidgets('ro\'yxat skeletoni so\'ralgan sonda qator chizadi',
        (tester) async {
      await tester.pumpWidget(_hostReducedMotion(
        const SingleChildScrollView(child: AppSkeletonList(itemCount: 3)),
      ));

      expect(find.byType(AppSkeletonTile), findsNWidgets(3));
    });

    testWidgets('skeleton ekran o\'quvchiga "Yuklanmoqda" deb e\'lon qilinadi',
        (tester) async {
      await tester.pumpWidget(_hostReducedMotion(
        const SingleChildScrollView(child: AppSkeletonList(itemCount: 2)),
      ));

      expect(
        tester.getSemantics(find.byType(AppSkeletonGroup)).label,
        'Yuklanmoqda',
      );
    });

    testWidgets('to\'r skeletoni karta shaklini takrorlaydi', (tester) async {
      await tester.pumpWidget(_hostReducedMotion(
        const SingleChildScrollView(child: AppSkeletonGrid(itemCount: 4)),
      ));

      expect(find.byType(AppSkeletonCard), findsWidgets);
    });
  });

  group('Token shartnomasi', () {
    test('brend: kPrimary qora (interaktiv), kMint/kCta sariq (aksent, CTA)',
        () {
      expect(kPrimary, const Color(0xFF17181A));
      expect(kMint, const Color(0xFFF5C518));
      expect(kCta, kMint);
      expect(kOnCta, kOnMint);
      expect(kPrimary, isNot(kMint));
    });

    test('success semantikasi brenddan ALOHIDA — yashil', () {
      expect(kSuccess, const Color(0xFF1FCA8E));
      expect(kSuccessDeep, const Color(0xFF0C7A4D));
      expect(kSuccess, isNot(kMint));
    });

    test('radius va spacing shkalalari kanonik qiymatlarda', () {
      expect([kRadiusXs, kRadiusSm, kRadiusMd, kRadiusLg, kRadiusXl],
          [8, 12, 16, 22, 28]);
      expect([kSpace1, kSpace2, kSpace3, kSpace4, kSpace5, kSpace6],
          [4, 8, 12, 16, 20, 24]);
    });

    test('tegish maydoni va boshqaruv balandligi', () {
      expect(kMinTapTarget, 48);
      expect(kControlHeight, 54);
    });
  });
}
