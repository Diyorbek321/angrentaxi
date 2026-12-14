import 'package:angren_taxi/shared/widgets/map_motion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  // Uchta nuqta, birinchi segment ikkinchisidan 3 baravar uzun.
  const route = [
    LatLng(41.0, 70.0),
    LatLng(41.0, 70.03),
    LatLng(41.0, 70.04),
  ];

  group('routePrefix', () {
    test('t=0 — bo\'sh (bitta nuqtali chiziq yaroqsiz)', () {
      expect(MapMotion.routePrefix(route, 0), isEmpty);
    });

    test('t=1 — butun marshrut', () {
      expect(MapMotion.routePrefix(route, 1), route);
    });

    test('masofa bo\'yicha qirqiladi, nuqtalar soni bo\'yicha emas', () {
      final half = MapMotion.routePrefix(route, 0.5);
      // Yarim masofa birinchi (uzun) segment ichida.
      expect(half, hasLength(2));
      expect(half.last.longitude, closeTo(70.02, 1e-9));
    });

    test('segment chegarasidan o\'tgach oraliq nuqtalar saqlanadi', () {
      final most = MapMotion.routePrefix(route, 0.875);
      expect(most, hasLength(3));
      expect(most[1], route[1]);
      expect(most.last.longitude, closeTo(70.035, 1e-9));
    });
  });

  group('shouldRevealRoute', () {
    test('birinchi paydo bo\'lishda chiziladi', () {
      expect(MapMotion.shouldRevealRoute(const [], route), isTrue);
    });

    test('faqat boshlanish siljisa — chizilmaydi (haydovchi yo\'lda)', () {
      final moved = [const LatLng(41.001, 70.001), ...route.skip(1)];
      expect(MapMotion.shouldRevealRoute(route, moved), isFalse);
    });

    test('manzil o\'zgarsa — qayta chiziladi', () {
      final other = [...route.take(2), const LatLng(41.01, 70.05)];
      expect(MapMotion.shouldRevealRoute(route, other), isTrue);
    });

    test('marshrut yo\'qolsa — chizish yo\'q', () {
      expect(MapMotion.shouldRevealRoute(route, const []), isFalse);
    });
  });

  test('popScale 0 dan boshlanib biroz oshib 1 da tugaydi', () {
    expect(MapMotion.popScale(0), 0);
    expect(MapMotion.popScale(1), 1);
    final peak = [for (var i = 1; i < 20; i++) MapMotion.popScale(i / 20)]
        .reduce((a, b) => a > b ? a : b);
    expect(peak, greaterThan(1));
  });

  test('to\'lqin kengayadi va so\'nadi', () {
    final start = MapMotion.pulse(0, minRadius: 10, maxRadius: 30, maxOpacity: 0.4);
    final end = MapMotion.pulse(1, minRadius: 10, maxRadius: 30, maxOpacity: 0.4);
    expect(start.radius, 10);
    expect(start.opacity, closeTo(0.4, 1e-9));
    expect(end.radius, 30);
    expect(end.opacity, 0);
  });
}
