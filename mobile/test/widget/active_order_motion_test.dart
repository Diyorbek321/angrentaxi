// Safarning katta lahzalari — ActiveOrderView'da haptika va kirish harakati.
//
// ⚠️ NIMANI QO'RIQLAYDI. Yo'lovchi ko'pincha ekranga qaramaydi (telefon
// cho'ntakda yoki stol ustida). "Haydovchi topildi" va "haydovchi yetib
// keldi" telefon orqali SEZILISHI kerak:
//
//   1. searching → accepted: muvaffaqiyat naqshi (yengil + o'rta zarba).
//   2. → arrived: bitta og'ir zarba ("chiqing").
//   3. Holat o'zgarmagan qayta qurish (ETA, joylashuv) — tebranish YO'Q.
//   4. Haydovchi kartasi paydo bo'lganda bir marta kirish animatsiyasi
//      o'ynaydi va oxirida to'liq ko'rinadi.
import 'package:angren_taxi/core/network/api_client.dart';
import 'package:angren_taxi/core/safety/sos_service.dart';
import 'package:angren_taxi/features/passenger/screens/active_order_view.dart';
import 'package:angren_taxi/shared/models/order.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockApiClient extends Mock implements ApiClient {}

Map<String, dynamic> _orderJson(String status, {bool withDriver = false}) {
  return {
    'id': 'order-1',
    'passengerId': 'passenger-1',
    'pickup': {
      'address': "Angren, Bobur ko'chasi, 10",
      'lat': 41.0167,
      'lng': 70.1436,
    },
    'dropoff': {
      'address': 'Angren, Mustaqillik maydoni',
      'lat': 41.0200,
      'lng': 70.1500,
    },
    'status': status,
    'estimatedPrice': 20000.0,
    'createdAt': '2026-12-14T09:00:00.000Z',
    if (withDriver)
      'driver': {
        'id': 'driver-1',
        'name': 'Bobur Aliyev',
        'phone': '+998901112233',
        'carModel': 'Chevrolet Cobalt',
        'carNumber': '10 A 123 BC',
        'carColor': 'Oq',
      },
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockApiClient apiClient;
  late List<String> haptics;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    apiClient = MockApiClient();
    haptics = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        haptics.add(call.arguments as String);
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Widget view(Order order, {LatLng? driverAt}) {
    return MaterialApp(
      home: Scaffold(
        body: ActiveOrderView(
          order: order,
          driverLocation: ValueNotifier<LatLng?>(driverAt),
          isBusy: false,
          onCancel: (_, __) {},
          sosService: SosService(apiClient: apiClient),
          fallbackLocation: const LatLng(41.0167, 70.1436),
        ),
      ),
    );
  }

  Future<void> pumpOrder(WidgetTester tester, Order order) async {
    await tester.pumpWidget(view(order));
    // Kirish animatsiyalari va haptika naqshlaridagi kechikishlar uchun
    // haqiqiy davomiylik (`pumpAndSettle` emas — qidiruv kartasidagi radar
    // va soat davriy, ular hech qachon tinchimaydi).
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets(
    'haydovchi topilganda muvaffaqiyat naqshi tebranadi',
    (tester) async {
      await pumpOrder(tester, Order.fromJson(_orderJson('searching')));
      expect(haptics, isEmpty);

      await pumpOrder(
        tester,
        Order.fromJson(_orderJson('accepted', withDriver: true)),
      );

      expect(haptics, [
        'HapticFeedbackType.lightImpact',
        'HapticFeedbackType.mediumImpact',
      ]);
    },
  );

  testWidgets(
    'haydovchi yetib kelganda bitta og\'ir zarba',
    (tester) async {
      await pumpOrder(
        tester,
        Order.fromJson(_orderJson('accepted', withDriver: true)),
      );
      haptics.clear();

      await pumpOrder(
        tester,
        Order.fromJson(_orderJson('arrived', withDriver: true)),
      );

      expect(haptics, ['HapticFeedbackType.heavyImpact']);
    },
  );

  testWidgets(
    'holat o\'zgarmagan qayta qurish tebranmaydi',
    (tester) async {
      final order = Order.fromJson(_orderJson('accepted', withDriver: true));
      await pumpOrder(tester, order);
      haptics.clear();

      await pumpOrder(
        tester,
        Order.fromJson(_orderJson('accepted', withDriver: true)),
      );

      expect(haptics, isEmpty);
    },
  );

  testWidgets(
    'haydovchi kartasi kirib keladi va oxirida to\'liq ko\'rinadi',
    (tester) async {
      await pumpOrder(tester, Order.fromJson(_orderJson('searching')));
      await tester.pumpWidget(
        view(Order.fromJson(_orderJson('accepted', withDriver: true))),
      );
      await tester.pump();

      final fade = find
          .ancestor(
            of: find.text('Bobur Aliyev'),
            matching: find.byType(FadeTransition),
          )
          .first;
      expect(tester.widget<FadeTransition>(fade).opacity.value, lessThan(1));

      await tester.pump(const Duration(seconds: 1));
      expect(tester.widget<FadeTransition>(fade).opacity.value, 1);
    },
  );

  testWidgets(
    'haydovchi yo\'lda — katta "N daq" va kutiladigan mashina ko\'rinadi',
    (tester) async {
      await tester.pumpWidget(
        view(
          Order.fromJson(_orderJson('accepted', withDriver: true)),
          // Olish nuqtasidan ~3 km shimolda.
          driverAt: const LatLng(41.0437, 70.1436),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(find.textContaining(RegExp(r'^\d+ daq$')), findsOneWidget);
      expect(find.text("Haydovchi yo'lda"), findsOneWidget);
      // Yo'lovchi ko'chada qidiradigan narsa — rang + model.
      expect(find.text('Oq Chevrolet Cobalt'), findsWidgets);
      // Ekran o'quvchi to'liq jumlani eshitadi, "6 daq" qisqartmasini emas.
      // (Testda panel ekran tashqarisida — semantika daraxtiga kirmaydi,
      // shuning uchun `Semantics` vidjetining o'zi tekshiriladi.)
      final label = tester
          .widgetList<Semantics>(
            find.ancestor(
              of: find.text("Haydovchi yo'lda"),
              matching: find.byType(Semantics),
            ),
          )
          .map((s) => s.properties.label)
          .whereType<String>()
          .toList();
      expect(
        label.any(RegExp(r'^Haydovchi \d+ daqiqada yetib keladi$').hasMatch),
        isTrue,
        reason: '$label',
      );
    },
  );

  testWidgets(
    'haydovchi joylashuvi noma\'lum — ETA bloki chizilmaydi',
    (tester) async {
      await pumpOrder(
        tester,
        Order.fromJson(_orderJson('accepted', withDriver: true)),
      );
      expect(find.textContaining(RegExp(r'^\d+ daq$')), findsNothing);
    },
  );
}
