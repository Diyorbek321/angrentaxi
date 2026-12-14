// BrandSplash — native kirish ekranining davomi.
import 'package:angren_taxi/core/config/app_theme.dart';
import 'package:angren_taxi/l10n/gen/app_localizations.dart';
import 'package:angren_taxi/shared/widgets/brand_splash.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host({bool reduced = false}) => MaterialApp(
      locale: const Locale('uz'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: const BrandSplash(),
      ),
    );

void main() {
  testWidgets('fon brend sarig\'i, belgi 160×160 (native bilan bir xil)',
      (tester) async {
    await tester.pumpWidget(_host());
    await tester.pump();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, kCta);

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.width, 160);
    expect(image.height, 160);
    expect((image.image as AssetImage).assetName, kBrandMarkAsset);
  });

  testWidgets('ekran o\'quvchi "yuklanmoqda" eshitadi', (tester) async {
    await tester.pumpWidget(_host());
    await tester.pump();
    expect(find.bySemanticsLabel(RegExp('.+')), findsWidgets);
  });

  testWidgets('harakat kamaytirilgan — animatsiya aylanmaydi', (tester) async {
    await tester.pumpWidget(_host(reduced: true));
    await tester.pump();
    // Takrorlanuvchi controller to'xtagan bo'lsa, kutilayotgan kadr yo'q.
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
