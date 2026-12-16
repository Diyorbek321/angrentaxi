// "Hammasi joyidami?" safar tekshiruvi varag'i
// (lib/features/passenger/widgets/safety_check_sheet.dart).
//
// ApiClient mocktail bilan soxtalanadi (sos_button_test.dart kabi), socket —
// tinglovchilarni yozib oladigan soxta SocketService.
import 'package:angren_taxi/core/network/api_client.dart';
import 'package:angren_taxi/core/network/api_endpoints.dart';
import 'package:angren_taxi/core/safety/safety_check.dart';
import 'package:angren_taxi/core/socket/socket_service.dart';
import 'package:angren_taxi/features/passenger/widgets/safety_check_sheet.dart';
import 'package:angren_taxi/l10n/gen/app_localizations.dart';
import 'package:angren_taxi/shared/models/order.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mocktail/mocktail.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _FakeSocket extends SocketService {
  final Map<String, void Function(dynamic)> handlers = {};

  @override
  void on(String event, void Function(dynamic) handler) => handlers[event] = handler;

  @override
  void off(String event, [void Function(dynamic)? handler]) => handlers.remove(event);

  void fire(String event, dynamic data) => handlers[event]?.call(data);
}

Order _order({String id = 'order-1', String status = 'in_progress'}) => Order.fromJson({
      'id': id,
      'passengerId': 'passenger-1',
      'pickup': const {'address': 'Angren, Bobur 10', 'lat': 41.0167, 'lng': 70.1436},
      'dropoff': const {'address': 'Angren, Mustaqillik', 'lat': 41.02, 'lng': 70.15},
      'status': status,
      'estimatedPrice': 20000.0,
      'createdAt': '2026-12-16T10:00:00.000Z',
    });

final DateTime _now = DateTime.utc(2026, 12, 16, 10);

Map<String, dynamic> _checkJson({
  String checkId = 'check-1',
  String orderId = 'order-1',
  String kind = 'long_stop',
  Duration left = const Duration(seconds: 105),
}) =>
    {
      'checkId': checkId,
      'orderId': orderId,
      'kind': kind,
      'detectedAt': _now.toIso8601String(),
      'respondBy': _now.add(left).toIso8601String(),
    };

Response<dynamic> _ok(String path, dynamic data) => Response<dynamic>(
      requestOptions: RequestOptions(path: path),
      data: {'success': true, 'data': data},
      statusCode: 200,
    );

DioException _conflict(String path) => DioException(
      requestOptions: RequestOptions(path: path),
      response: Response<dynamic>(
        requestOptions: RequestOptions(path: path),
        statusCode: 409,
        data: {'success': false, 'statusCode': 409, 'message': 'Not pending'},
      ),
    );

void main() {
  late _MockApiClient api;
  late _FakeSocket socket;
  late SafetyCheckHub hub;
  late DateTime now;

  final respondPath = ApiEndpoints.safetyCheckRespond('check-1');

  setUp(() {
    api = _MockApiClient();
    socket = _FakeSocket();
    hub = SafetyCheckHub();
    now = _now;
    when(() => api.get(ApiEndpoints.safetyCheckActive, params: any(named: 'params')))
        .thenAnswer((_) async => _ok(ApiEndpoints.safetyCheckActive, null));
    when(() => api.post(respondPath, data: any(named: 'data')))
        .thenAnswer((_) async => _ok(respondPath, {'checkId': 'check-1', 'status': 'ok'}));
  });

  Future<void> pump(WidgetTester tester, {Order? order, Locale locale = const Locale('uz')}) async {
    Widget host(Order o) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          home: Scaffold(
            body: SafetyCheckHost(
              order: o,
              fallbackLocation: const LatLng(41, 70),
              service: SafetyCheckService(apiClient: api),
              socket: socket,
              hub: hub,
              locate: () async => const LatLng(41.0201, 70.1502),
              clock: () => now,
              child: const Text('trip'),
            ),
          ),
        );
    await tester.pumpWidget(host(order ?? _order()));
    await tester.pump();
  }

  testWidgets('socket event shows the sheet with kind text and countdown (uz)', (tester) async {
    await pump(tester);
    socket.fire(SafetyCheckEvents.check, _checkJson());
    await tester.pumpAndSettle();

    expect(find.text('Hammasi joyidami?'), findsOneWidget);
    expect(find.text("Mashina uzoq vaqtdan beri to'xtab turibdi."), findsOneWidget);
    expect(find.text("Javob bo'lmasa, 1:45 dan keyin dispetcherga xabar beriladi"), findsOneWidget);
    expect(find.text('Ha, hammasi yaxshi'), findsOneWidget);
    expect(find.text('Yordam kerak'), findsOneWidget);

    // Tashqariga bosish yopmaydi.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Hammasi joyidami?'), findsOneWidget);

    // Vaqt o'tadi → sanoq kamayadi, nolda "xabar berildi".
    now = now.add(const Duration(seconds: 45));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('1:00'), findsOneWidget);
    now = now.add(const Duration(minutes: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Dispetcherga xabar berildi'), findsOneWidget);
    expect(find.text('Hammasi joyidami?'), findsOneWidget);
  });

  for (final (kind, uz, ru) in [
    ('route_deviation', 'Mashina manzildan uzoqlashmoqda.', 'Машина удаляется от пункта назначения.'),
    ('signal_lost', 'Haydovchi bilan aloqa uzildi.', 'Связь с водителем потеряна.'),
  ]) {
    testWidgets('renders $kind in uz and ru', (tester) async {
      await pump(tester);
      socket.fire(SafetyCheckEvents.check, _checkJson(kind: kind));
      await tester.pumpAndSettle();
      expect(find.text(uz), findsOneWidget);

      socket = _FakeSocket();
      hub = SafetyCheckHub();
      await tester.pumpWidget(const SizedBox());
      await pump(tester, locale: const Locale('ru'));
      socket.fire(SafetyCheckEvents.check, _checkJson(kind: kind, checkId: 'check-2'));
      await tester.pumpAndSettle();
      expect(find.text('Всё в порядке?'), findsOneWidget);
      expect(find.text(ru), findsOneWidget);
      expect(find.text('Да, всё хорошо'), findsOneWidget);
      expect(find.text('Нужна помощь'), findsOneWidget);
    });
  }

  testWidgets('"Ha, hammasi yaxshi" posts response ok and closes', (tester) async {
    await pump(tester);
    socket.fire(SafetyCheckEvents.check, _checkJson());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ha, hammasi yaxshi'));
    await tester.pumpAndSettle();

    final body = verify(() => api.post(respondPath, data: captureAny(named: 'data'))).captured.single;
    expect(body, {'response': 'ok'});
    expect(find.text('Hammasi joyidami?'), findsNothing);
  });

  testWidgets('"Yordam kerak" posts help with location and shows SOS confirmation', (tester) async {
    await pump(tester);
    socket.fire(SafetyCheckEvents.check, _checkJson());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Yordam kerak'));
    await tester.pumpAndSettle();

    final body = verify(() => api.post(respondPath, data: captureAny(named: 'data'))).captured.single;
    expect(body, {'response': 'help', 'lat': 41.0201, 'lng': 70.1502});
    expect(find.text('Hammasi joyidami?'), findsNothing);
    expect(find.text('Dispetcherlarga xabar yuborildi'), findsOneWidget);
  });

  testWidgets('409 closes the sheet without an error toast', (tester) async {
    when(() => api.post(respondPath, data: any(named: 'data'))).thenThrow(_conflict(respondPath));
    await pump(tester);
    socket.fire(SafetyCheckEvents.check, _checkJson());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ha, hammasi yaxshi'));
    await tester.pumpAndSettle();

    expect(find.text('Hammasi joyidami?'), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('duplicate checkId is ignored and only one sheet opens', (tester) async {
    await pump(tester);
    socket.fire(SafetyCheckEvents.check, _checkJson());
    socket.fire(SafetyCheckEvents.check, _checkJson());
    hub.handlePush({'type': 'safety_check', ..._checkJson()}, now: _now);
    // Boshqa tekshiruv ham — bitta varaq ochiq turganda e'tiborsiz.
    socket.fire(SafetyCheckEvents.check, _checkJson(checkId: 'check-9'));
    await tester.pumpAndSettle();
    expect(find.text('Hammasi joyidami?'), findsOneWidget);

    await tester.tap(find.text('Ha, hammasi yaxshi'));
    await tester.pumpAndSettle();
    expect(find.text('Hammasi joyidami?'), findsNothing);

    // Javob berilgan tekshiruv qayta kelsa — ochilmaydi.
    socket.fire(SafetyCheckEvents.check, _checkJson());
    await tester.pumpAndSettle();
    expect(find.text('Hammasi joyidami?'), findsNothing);
  });

  testWidgets('check for another order is ignored', (tester) async {
    await pump(tester);
    socket.fire(SafetyCheckEvents.check, _checkJson(orderId: 'order-2'));
    await tester.pumpAndSettle();
    expect(find.text('Hammasi joyidami?'), findsNothing);
  });

  testWidgets('safety:check:closed dismisses the open sheet', (tester) async {
    await pump(tester);
    socket.fire(SafetyCheckEvents.check, _checkJson());
    await tester.pumpAndSettle();
    expect(find.text('Hammasi joyidami?'), findsOneWidget);

    socket.fire(SafetyCheckEvents.closed, {'checkId': 'other', 'status': 'ok'});
    await tester.pumpAndSettle();
    expect(find.text('Hammasi joyidami?'), findsOneWidget);

    socket.fire(SafetyCheckEvents.closed, {'checkId': 'check-1', 'status': 'escalated'});
    await tester.pumpAndSettle();
    expect(find.text('Hammasi joyidami?'), findsNothing);
    verifyNever(() => api.post(any(), data: any(named: 'data')));
  });

  testWidgets('opening an in-progress trip fetches the active check', (tester) async {
    when(() => api.get(ApiEndpoints.safetyCheckActive, params: any(named: 'params')))
        .thenAnswer((_) async => _ok(ApiEndpoints.safetyCheckActive, _checkJson(kind: 'signal_lost')));
    await pump(tester);
    await tester.pumpAndSettle();

    final params =
        verify(() => api.get(ApiEndpoints.safetyCheckActive, params: captureAny(named: 'params'))).captured.single;
    expect(params, {'orderId': 'order-1'});
    expect(find.text('Haydovchi bilan aloqa uzildi.'), findsOneWidget);
  });

  testWidgets('not in progress: no active-check request', (tester) async {
    await pump(tester, order: _order(status: 'accepted'));
    await tester.pumpAndSettle();
    verifyNever(() => api.get(ApiEndpoints.safetyCheckActive, params: any(named: 'params')));
  });

  testWidgets('push received before the trip screen opens is shown from the hub', (tester) async {
    expect(hub.handlePush({'type': 'safety_check', ..._checkJson(kind: 'route_deviation')}, now: _now), isFalse);
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Mashina manzildan uzoqlashmoqda.'), findsOneWidget);
  });
}
