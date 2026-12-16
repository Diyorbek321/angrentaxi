import 'dart:async';

import 'package:angren_taxi/core/network/api_client.dart';
import 'package:angren_taxi/core/network/api_endpoints.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

// ============================================================================
// "HAMMASI JOYIDAMI?" — safar xavfsizligi tekshiruvi (yo'lovchi tomoni).
//
// Server safar davomida g'ayrioddiy holatni sezsa (uzoq to'xtash, manzildan
// uzoqlashish, haydovchi signali yo'qolishi) yo'lovchidan so'raydi. Uch manba:
//   · socket `safety:check` / `safety:check:closed`;
//   · FCM push `data.type == 'safety_check'` (old plan yoki bosilganda) —
//     [SafetyCheckHub] orqali;
//   · ilova ochilganda / fondan qaytganda `GET /safety/checks/active`.
// Javob: `POST /safety/checks/{id}/respond` `{response: ok|help, lat?, lng?}`;
// 409 — tekshiruv allaqachon yopilgan (xato emas).
// ============================================================================

abstract final class SafetyCheckEvents {
  static const String check = 'safety:check';
  static const String closed = 'safety:check:closed';

  /// FCM `data.type`.
  static const String pushType = 'safety_check';
}

enum SafetyCheckKind { longStop, routeDeviation, signalLost }

SafetyCheckKind? _parseKind(Object? raw) => switch (raw?.toString()) {
      'long_stop' => SafetyCheckKind.longStop,
      'route_deviation' => SafetyCheckKind.routeDeviation,
      'signal_lost' => SafetyCheckKind.signalLost,
      _ => null,
    };

@immutable
class SafetyCheck {
  const SafetyCheck({
    required this.checkId,
    required this.orderId,
    required this.kind,
    required this.respondBy,
    this.detectedAt,
  });

  final String checkId;
  final String orderId;
  final SafetyCheckKind kind;
  final DateTime? detectedAt;
  final DateTime respondBy;

  /// Socket paketi, push `data` (hammasi satr) yoki REST javobi. Majburiy
  /// maydon yetishmasa `null`.
  static SafetyCheck? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final checkId = raw['checkId']?.toString() ?? raw['id']?.toString();
    final orderId = raw['orderId']?.toString();
    final kind = _parseKind(raw['kind']);
    final respondBy = DateTime.tryParse(raw['respondBy']?.toString() ?? '');
    if (checkId == null || checkId.isEmpty || orderId == null || orderId.isEmpty) {
      return null;
    }
    if (kind == null || respondBy == null) return null;
    return SafetyCheck(
      checkId: checkId,
      orderId: orderId,
      kind: kind,
      respondBy: respondBy,
      detectedAt: DateTime.tryParse(raw['detectedAt']?.toString() ?? ''),
    );
  }
}

/// Tekshiruv endi kutilmayapti (409) — varaq jim yopiladi.
class SafetyCheckClosedException implements Exception {
  const SafetyCheckClosedException();
}

/// Tarmoq/server xatosi — [message] foydalanuvchiga ko'rsatiladi.
class SafetyCheckException implements Exception {
  SafetyCheckException(this.message);
  final String message;

  @override
  String toString() => message;
}

class SafetyCheckService {
  SafetyCheckService({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  static Object? _payload(Object? body) => body is Map && body.containsKey('data') ? body['data'] : body;

  /// Kutilayotgan tekshiruv yoki `null`.
  Future<SafetyCheck?> active(String orderId) async {
    final response = await _api.get(
      ApiEndpoints.safetyCheckActive,
      params: {'orderId': orderId},
    );
    return SafetyCheck.tryParse(_payload(response.data));
  }

  /// [help] — `true` bo'lsa "Yordam kerak" (koordinata bilan).
  Future<void> respond(
    String checkId, {
    required bool help,
    double? lat,
    double? lng,
  }) async {
    try {
      await _api.post(
        ApiEndpoints.safetyCheckRespond(checkId),
        data: {
          'response': help ? 'help' : 'ok',
          if (lat != null) 'lat': lat,
          if (lng != null) 'lng': lng,
        },
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) throw const SafetyCheckClosedException();
      throw SafetyCheckException(extractErrorMessage(e));
    }
  }
}

/// Push orqali kelgan tekshiruvlar shinasi. Faol safar ekrani
/// (`SafetyCheckHost`) tinglaydi; u hali ochilmagan bo'lsa OXIRGI tekshiruv
/// saqlanib turadi (sovuq start — push bosildi).
class SafetyCheckHub {
  SafetyCheckHub();

  static SafetyCheckHub instance = SafetyCheckHub();

  /// Shundan eski push e'tiborsiz — u allaqachon yopilgan bo'ladi.
  static const Duration staleAfter = Duration(minutes: 5);

  final StreamController<SafetyCheck> _controller = StreamController<SafetyCheck>.broadcast();
  SafetyCheck? _pending;

  Stream<SafetyCheck> get checks => _controller.stream;

  static bool isSafetyPush(Map<String, dynamic> data) => data['type']?.toString() == SafetyCheckEvents.pushType;

  /// `true` — tekshiruv ochiq ekranga yetkazildi (bildirishnoma shart emas).
  bool handlePush(Map<String, dynamic> data, {DateTime? now}) {
    if (!isSafetyPush(data)) return false;
    final check = SafetyCheck.tryParse(data);
    if (check == null) return false;
    if ((now ?? DateTime.now()).difference(check.respondBy) > staleAfter) return false;
    if (_controller.hasListener) {
      _controller.add(check);
      return true;
    }
    _pending = check;
    return false;
  }

  /// Ekran ochilganda saqlangan tekshiruvni oladi (bir marta).
  SafetyCheck? takePending() {
    final pending = _pending;
    _pending = null;
    return pending;
  }
}
