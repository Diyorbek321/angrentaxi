// AnimatedPrice — narx sanab o'tadi, lekin yakunda AYNAN to'g'ri qiymat.
//
// ⚠️ NIMANI QO'RIQLAYDI. Bu pul raqami: animatsiya chiroyli bo'lishi
// mumkin, lekin oxirida ko'rsatilgan narx serverdagidan bir so'm ham farq
// qilmasligi kerak (oraliq qiymatlar 100 ga yaxlitlanadi — yakuniy EMAS).
import 'package:angren_taxi/shared/widgets/animated_price.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

String _fmt(double v) => v.toStringAsFixed(0);

Widget _host(double amount, {bool reduced = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Scaffold(
          body: AnimatedPrice(
            amount: amount,
            format: _fmt,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    );

void main() {
  testWidgets('birinchi qurilishda animatsiyasiz — narx darhol tayyor',
      (tester) async {
    await tester.pumpWidget(_host(13050));
    expect(find.text('13050'), findsOneWidget);
  });

  testWidgets('narx o\'zgarsa oraliq qiymatlar orqali sanaydi', (tester) async {
    await tester.pumpWidget(_host(13000));
    await tester.pumpWidget(_host(25000));
    await tester.pump(const Duration(milliseconds: 150));

    final shown = double.parse(tester.widget<Text>(find.byType(Text)).data!);
    expect(shown, greaterThan(13000));
    expect(shown, lessThan(25000));
    // Oraliq raqam 100 ga yaxlitlangan.
    expect(shown % 100, 0);
  });

  testWidgets('yakunda AYNAN yangi narx (yaxlitlanmagan)', (tester) async {
    await tester.pumpWidget(_host(13000));
    await tester.pumpWidget(_host(25050));
    await tester.pumpAndSettle();

    expect(find.text('25050'), findsOneWidget);
  });

  testWidgets('ekran o\'quvchi faqat yakuniy narxni eshitadi', (tester) async {
    await tester.pumpWidget(_host(13000));
    await tester.pumpWidget(_host(25000));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.bySemanticsLabel('25000'), findsOneWidget);
  });

  testWidgets('harakat kamaytirilgan — darhol yangi qiymat', (tester) async {
    await tester.pumpWidget(_host(13000, reduced: true));
    await tester.pumpWidget(_host(25000, reduced: true));
    await tester.pump();

    expect(find.text('25000'), findsOneWidget);
  });
}
