import 'package:angren_taxi/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

// Pure string assertions — no network access, no widget pump needed.
// These guard against the default (no --dart-define) build silently
// pointing at a non-resolving domain again.
void main() {
  group('AppConfig defaults', () {
    const prodHost = 'api.92-5-69-158.sslip.io';

    test('apiBaseUrl default points at the live Oracle prod backend', () {
      expect(
        AppConfig.apiBaseUrl,
        'https://api.92-5-69-158.sslip.io/api/v1',
      );
      expect(AppConfig.apiBaseUrl, contains(prodHost));
      expect(AppConfig.apiBaseUrl, startsWith('https://'));
      expect(AppConfig.apiBaseUrl, isNot(contains('api.angren-taxi.uz')));
    });

    test('wsUrl default points at the live Oracle prod backend', () {
      expect(
        AppConfig.wsUrl,
        'wss://api.92-5-69-158.sslip.io',
      );
      expect(AppConfig.wsUrl, contains(prodHost));
      expect(AppConfig.wsUrl, startsWith('wss://'));
      expect(AppConfig.wsUrl, isNot(contains('api.angren-taxi.uz')));
    });

    test('wsUrl combined with the /ws namespace used by SocketService '
        'matches the backend gateway path', () {
      // socket_service.dart connects to '${AppConfig.wsUrl}/ws', and the
      // backend's realtime gateway is registered on namespace /ws.
      expect(
        '${AppConfig.wsUrl}/ws',
        'wss://api.92-5-69-158.sslip.io/ws',
      );
    });
  });
}
