// "Hammasi joyidami?" pushi: parse, eskirgan push va PushTapRouter yo'li.
import 'package:angren_taxi/core/push/push_tap_router.dart';
import 'package:angren_taxi/core/safety/safety_check.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 16, 10);
  Map<String, dynamic> push({String kind = 'long_stop', Duration left = const Duration(minutes: 2)}) => {
        'type': 'safety_check',
        'checkId': 'c1',
        'orderId': 'o1',
        'kind': kind,
        'detectedAt': now.toIso8601String(),
        'respondBy': now.add(left).toIso8601String(),
      };

  test('parses all string FCM data', () {
    final check = SafetyCheck.tryParse(push(kind: 'route_deviation'))!;
    expect(check.checkId, 'c1');
    expect(check.orderId, 'o1');
    expect(check.kind, SafetyCheckKind.routeDeviation);
    expect(check.respondBy, now.add(const Duration(minutes: 2)));
    expect(SafetyCheck.tryParse({...push(), 'kind': 'unknown'}), isNull);
    expect(SafetyCheck.tryParse({...push()}..remove('orderId')), isNull);
  });

  test('hub buffers the latest push until a listener takes it; stale pushes dropped', () {
    final hub = SafetyCheckHub();
    expect(hub.handlePush(push(left: const Duration(minutes: -10)), now: now), isFalse);
    expect(hub.takePending(), isNull);
    expect(hub.handlePush({'type': 'other'}, now: now), isFalse);
    expect(hub.handlePush(push(), now: now), isFalse);
    expect(hub.takePending()?.checkId, 'c1');
    expect(hub.takePending(), isNull);
  });

  test('passenger PushTapRouter hands safety pushes to the hub, not a screen', () {
    final previous = SafetyCheckHub.instance;
    final hub = SafetyCheckHub();
    SafetyCheckHub.instance = hub;
    addTearDown(() => SafetyCheckHub.instance = previous);
    final fresh = {...push(), 'respondBy': DateTime.now().add(const Duration(minutes: 1)).toIso8601String()};

    final router = PushTapRouter(driver: false);
    router.handle(fresh);
    expect(router.pendingForTest, isNull);
    expect(hub.takePending()?.checkId, 'c1');

    PushTapRouter(driver: true).handle(fresh);
    expect(hub.takePending(), isNull);
  });
}
