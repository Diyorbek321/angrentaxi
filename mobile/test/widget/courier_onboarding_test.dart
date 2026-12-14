// Mashinasiz kuryer arizasi (backend migratsiya 059): rol tanlash, transport,
// tug'ilgan sana va transportga qarab so'raladigan maydon/hujjatlar.
import 'package:angren_taxi/core/location/location_service.dart';
import 'package:angren_taxi/core/network/api_client.dart';
import 'package:angren_taxi/core/network/api_endpoints.dart';
import 'package:angren_taxi/core/socket/socket_service.dart';
import 'package:angren_taxi/core/storage/local_storage.dart';
import 'package:angren_taxi/features/auth/auth_provider.dart';
import 'package:angren_taxi/features/driver/driver_provider.dart';
import 'package:angren_taxi/features/driver/screens/driver_onboarding_screen.dart';
import 'package:angren_taxi/shared/models/courier_transport.dart';
import 'package:angren_taxi/shared/models/driver.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockApiClient extends Mock implements ApiClient {}

Response<dynamic> _json(String path, dynamic data) => Response(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: data,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockApiClient api;
  late LocalStorage storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = LocalStorage(await SharedPreferences.getInstance());
    api = MockApiClient();
    when(() => api.get(ApiEndpoints.driverDocuments)).thenAnswer(
      (_) async => _json(ApiEndpoints.driverDocuments, {
        'success': true,
        'data': <dynamic>[],
      }),
    );
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<DriverProvider>.value(
            value: DriverProvider(
              apiClient: api,
              socketService: SocketService(),
              locationService: LocationService(),
              localStorage: storage,
            ),
          ),
          ChangeNotifierProvider<AuthProvider>.value(
            value: AuthProvider(
              apiClient: api,
              localStorage: storage,
              socketService: SocketService(),
              navigatorKey: GlobalKey<NavigatorState>(),
            ),
          ),
        ],
        child: const MaterialApp(home: DriverOnboardingScreen()),
      ),
    );
    await settle(tester);
  }

  group('ariza formasi', () {
    setUp(() {
      // Profil yo'q — ariza formasi.
      when(() => api.get(ApiEndpoints.driverProfile)).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: ApiEndpoints.driverProfile),
          response: Response(
            requestOptions: RequestOptions(path: ApiEndpoints.driverProfile),
            statusCode: 404,
          ),
        ),
      );
    });

    testWidgets('kuryer + velosiped: mashina maydonlari yo\'q, info chiqadi',
        (tester) async {
      await pumpScreen(tester);
      expect(find.text('Mashina modeli'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('drv_role_courier')));
      await settle(tester);
      expect(find.byKey(const ValueKey('courier_transport_bicycle')),
          findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('courier_transport_bicycle')));
      await settle(tester);
      expect(find.text('Mashina modeli'), findsNothing);
      expect(find.textContaining('velosipedning bitta rasmi'), findsOneWidget);
    });

    testWidgets('moto: model va davlat raqami so\'raladi', (tester) async {
      await pumpScreen(tester);
      await tester.tap(find.byKey(const ValueKey('drv_role_courier')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('courier_transport_moto')));
      await settle(tester);
      expect(find.byKey(const ValueKey('courier_moto_model')), findsOneWidget);
      expect(find.text('Mashina modeli'), findsNothing);
    });

    testWidgets('sanasiz yuborilmaydi — xato ko\'rsatiladi, so\'rov ketmaydi',
        (tester) async {
      await pumpScreen(tester);
      await tester.tap(find.byKey(const ValueKey('drv_role_courier')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('courier_transport_foot')));
      await settle(tester);

      final submit = find.text('Arizani yuborish');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await settle(tester);

      expect(find.text("Tug'ilgan sanangizni tanlang"), findsOneWidget);
      verifyNever(() => api.post(ApiEndpoints.driverApply,
          data: any(named: 'data')));
    });
  });

  testWidgets('kutilayotgan velosipedchi faqat pasportni yuklaydi',
      (tester) async {
    when(() => api.get(ApiEndpoints.driverProfile)).thenAnswer(
      (_) async => _json(ApiEndpoints.driverProfile, {
        'success': true,
        'data': {
          'id': 'driver-1',
          'courierTransport': 'bicycle',
          'user': {'phone': '+998901112233', 'status': 'pending'},
        },
      }),
    );
    await pumpScreen(tester);

    expect(find.byKey(const ValueKey('doc_upload_passport')), findsOneWidget);
    expect(find.byKey(const ValueKey('doc_upload_licenseFront')), findsNothing);
    expect(find.byKey(const ValueKey('doc_upload_vehicleRegistration')),
        findsNothing);
  });

  test('Driver.fromJson transportni o\'qiydi; null — taksi', () {
    final bike = Driver.fromJson(const {
      'id': 'd1',
      'courierTransport': 'bicycle',
    });
    expect(bike.courierTransport, CourierTransport.bicycle);
    expect(bike.isCarless, isTrue);
    final taxi = Driver.fromJson(const {'id': 'd2'});
    expect(taxi.courierTransport, isNull);
    expect(taxi.isCarless, isFalse);
  });

  test('fullYearsSince: tug\'ilgan kunga bir kun qolganda hali to\'lmagan', () {
    final now = DateTime(2026, 12, 14);
    expect(fullYearsSince(DateTime(2008, 12, 14), now), 18);
    expect(fullYearsSince(DateTime(2008, 12, 15), now), 17);
    expect(isoDate(DateTime(2001, 3, 7)), '2001-03-07');
  });
}
