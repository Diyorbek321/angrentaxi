import 'dart:async';

import 'package:angren_taxi/core/demo/demo_data.dart';
import 'package:angren_taxi/core/di/service_locator.dart';
import 'package:angren_taxi/core/socket/socket_service.dart';
import 'package:flutter/foundation.dart';

/// Drives offline demo mode: answers REST calls with canned data and scripts
/// the realtime trip lifecycle by pushing socket events to the (demo)
/// [SocketService]. No network is used; the APK runs fully standalone.
class DemoEngine {
  DemoEngine._();
  static final DemoEngine instance = DemoEngine._();

  final List<Timer> _timers = [];
  String _phone = '+998900000000';
  Map<String, dynamic>? _passengerOrder;
  Map<String, dynamic>? _driverOrder;
  int _orderSeq = 0;

  /// Oxirgi narx bahosi — buyurtma narxi ekranda ko'rsatilgan bahodan
  /// farq qilmasin (haqiqiy server ham bahoni buyurtmaga qo'yadi).
  double? _lastEstimate;

  /// Demo hamyon qoldig'i — chaqim undan yechiladi, shunda ketma-ket
  /// berilgan chaqimlar ko'rsatuvda haqiqiy pulday kamayadi.
  double _walletBalance = 120000;

  /// Buyurtma bo'yicha berilgan chaqim. Chek shu summani ko'rsatadi —
  /// chaqim va chek ikkita alohida yolg'on emas, bitta holat bo'lib qoladi.
  final Map<String, double> _tips = {};

  SocketService get _socket => sl<SocketService>();

  /// Routes a REST call to canned data. Returns the full response body the app
  /// expects (`{ "data": ... }`). Side effects (timelines) are started here.
  Map<String, dynamic> handle(String method, String rawPath, dynamic data) {
    // Ba'zi so'rovlar so'rov qatorini yo'lga qo'shib yuboradi
    // (`/tariffs?serviceType=taxi`) — `endsWith` tekshiruvlari ishlashi uchun
    // u olib tashlanadi.
    final path = Uri.parse(rawPath).path;
    final body = data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
    debugPrint('[Demo] $method $path');

    // ---- Auth ----
    if (path.endsWith('/auth/send-otp')) {
      _phone = (body['phone'] as String?) ?? _phone;
      return _ok({'message': 'OTP yuborildi', 'code': '123456'});
    }
    if (path.endsWith('/auth/verify-otp')) {
      _phone = (body['phone'] as String?) ?? _phone;
      final isDriver = path.contains('driver'); // never true; role inferred below
      return _ok({
        'accessToken': 'demo-token',
        'refreshToken': 'demo-refresh',
        'user': isDriver ? DemoData.driverUser(_phone) : DemoData.passengerUser(_phone),
      });
    }
    if (path.endsWith('/auth/logout')) {
      _reset();
      return _ok({});
    }

    // ---- User ----
    if (path.endsWith('/users/profile') && method == 'GET') {
      return _ok(DemoData.passengerUser(_phone));
    }
    if (path.endsWith('/users/profile')) {
      return _ok(DemoData.passengerUser(_phone));
    }

    // ---- Tariffs ----
    if (path.endsWith('/tariffs')) {
      return _okList(DemoData.tariffs());
    }

    // ---- Passenger orders ----
    // Haqiqiy `POST /orders/calculate-price` javobi shaklida (`price`).
    if (path.endsWith('/orders/calculate-price')) {
      const distanceKm = 4.2;
      final tariffs = DemoData.tariffs();
      final tariff = tariffs.firstWhere(
        (t) => t['id'] == body['tariffId'],
        orElse: () => tariffs.first,
      );
      final base = (tariff['basePrice'] as num).toDouble();
      final perKm = (tariff['pricePerKm'] as num).toDouble();
      final min = (tariff['minPrice'] as num).toDouble();
      // So'mni minglikka yaxlitlaymiz — ekranda "12 560" emas, "13 000".
      final raw = (base + perKm * distanceKm).clamp(min, 200000);
      final price = (raw / 1000).ceil() * 1000.0;
      _lastEstimate = price;
      return _ok({
        'price': price,
        'tariffId': tariff['id'],
        'distanceKm': distanceKm,
        'durationMin': 14,
        'surgeMultiplier': 1.0,
        'optionsFare': 0,
      });
    }
    if (path.endsWith('/orders') && method == 'POST') {
      final order = _buildPassengerOrder(body);
      _passengerOrder = order;
      _startPassengerTrip();
      return _ok(order);
    }
    if (path.contains('/orders/') && path.endsWith('/cancel')) {
      _cancelTimers();
      _passengerOrder = null;
      return _ok({'cancelled': true});
    }
    // ---- Chek va chaqim ----
    //
    // NEGA ALOHIDA: bularsiz ikkala yo'l ham pastdagi "bo'sh muvaffaqiyat"
    // zaxirasiga tushardi — chek 0 so'mlik bo'sh hujjat bo'lib chiqar,
    // chaqim esa hech qayerga yozilmasdan "yuborildi" deb ko'rsatilardi.
    if (path.contains('/orders/') && path.endsWith('/receipt')) {
      final id = _orderIdFrom(path, '/receipt');
      return _ok(DemoData.receipt(
        _findOrder(id),
        tipAmount: _tips[id] ?? 0,
      ));
    }
    if (path.contains('/orders/') && path.endsWith('/tip')) {
      final id = _orderIdFrom(path, '/tip');
      final amount = (body['amount'] as num?)?.toDouble() ?? 0;
      _tips[id] = (_tips[id] ?? 0) + amount;
      _walletBalance -= amount;
      return _ok({'tipAmount': amount, 'walletBalance': _walletBalance});
    }

    if (path.endsWith('/orders/history')) {
      // Haqiqiy API: `{orders, total, page, limit}` (ham yo'lovchi, ham
      // haydovchi shu yo'lni ishlatadi). Boshida faol buyurtma yo'q.
      final orders = DemoData.orderHistory();
      return _ok({'orders': orders, 'total': orders.length, 'page': 1, 'limit': 20});
    }
    if (path.endsWith('/orders/scheduled')) {
      return _okList(const []);
    }

    // ---- Ratings / promo ----
    if (path.endsWith('/ratings')) {
      return _ok({'submitted': true});
    }
    if (path.endsWith('/promo-codes/validate')) {
      final code = (body['code'] as String?)?.toUpperCase() ?? '';
      final valid = code == 'ANGREN' || code == 'DEMO';
      return _ok({
        'valid': valid,
        'discount': valid ? 3000 : 0,
        'discountType': 'fixed',
        'message': valid ? 'Promokod qabul qilindi' : 'Promokod topilmadi',
      });
    }

    // ---- Driver ----
    if (path.endsWith('/drivers/profile') || path.endsWith('/drivers/me')) {
      return _ok(DemoData.driver());
    }
    // Hozirgi API: `PATCH /drivers/status {isOnline}`. Eski
    // `/drivers/online|offline` yo'llari ham qoldiriladi.
    if (path.endsWith('/drivers/status')) {
      if (body['isOnline'] == true) {
        _startDriverOffer();
      } else {
        _cancelTimers();
      }
      return _ok({'isOnline': body['isOnline'] == true});
    }
    if (path.endsWith('/drivers/online')) {
      _startDriverOffer();
      return _ok({'online': true});
    }
    if (path.endsWith('/drivers/offline')) {
      _cancelTimers();
      return _ok({'online': false});
    }
    if (path.endsWith('/drivers/active-order')) {
      return {'data': _driverOrder};
    }
    // Ilova `GET /orders/earnings` (bosh ekran) va `.../breakdown` (Daromad
    // ekrani) ni so'raydi. Raqamlar o'zaro mos: komissiya 10%, soliq 1%,
    // net = gross − komissiya − soliq.
    if (path.endsWith('/orders/earnings/breakdown')) {
      return _ok({
        'today': DemoData.earningsPeriod(gross: 205000, trips: 11, tips: 5000),
        'week': DemoData.earningsPeriod(gross: 1380000, trips: 74, tips: 21000),
        'month': DemoData.earningsPeriod(gross: 5650000, trips: 302, tips: 87000),
      });
    }
    if (path.endsWith('/orders/earnings')) {
      final today = DemoData.earningsPeriod(gross: 205000, trips: 11, tips: 5000);
      return _ok({'today': today['netWithTips'], 'week': 1249200, 'trips': 11});
    }
    if (path.endsWith('/drivers/orders/history')) {
      return _okList(DemoData.orderHistory());
    }
    if (path.contains('/orders/') && path.endsWith('/accept')) {
      _driverOrder = _updateDriverStatus('driver_assigned');
      return _ok(_driverOrder!);
    }
    if (path.contains('/orders/') && path.endsWith('/decline')) {
      return _ok({'declined': true});
    }
    if (path.contains('/orders/') && path.endsWith('/arrived')) {
      _driverOrder = _updateDriverStatus('driver_arrived');
      return _ok(_driverOrder!);
    }
    if (path.contains('/orders/') && path.endsWith('/start')) {
      _driverOrder = _updateDriverStatus('in_progress');
      return _ok(_driverOrder!);
    }
    if (path.contains('/orders/') && path.endsWith('/complete')) {
      final completed = _updateDriverStatus('completed');
      completed['actualPrice'] = completed['estimatedPrice'];
      _driverOrder = null;
      return _ok(completed);
    }
    if (path.contains('/orders/') && path.endsWith('/location')) {
      return _ok({});
    }

    // ---- Notifications ----
    if (path.endsWith('/notifications/register-token')) {
      return _ok({'registered': true});
    }

    // ---- Super-app: hamyon, ovqat, market, reklama ----
    if (path.endsWith('/payments/wallet')) {
      return _ok({'userId': DemoData.passengerUserId, 'balance': _walletBalance});
    }
    if (path.endsWith('/food/restaurants')) {
      return _okList(DemoData.restaurants());
    }
    if (path.contains('/food/restaurants/')) {
      return _ok(DemoData.restaurantDetail(path.split('/').last));
    }
    if (path.endsWith('/market/stores')) {
      return _okList([DemoData.store()]);
    }
    if (path.contains('/market/stores/')) {
      return _ok(DemoData.storeDetail());
    }
    if (path.endsWith('/market/trending') || path.endsWith('/market/products/search')) {
      return _ok(DemoData.productFeed());
    }
    if (path.endsWith('/food/orders') ||
        path.endsWith('/market/orders') ||
        path.endsWith('/ads/active') ||
        path.endsWith('/users/favorite-addresses')) {
      return _okList(const []);
    }

    if (path.endsWith('/driver-bonus-rules/me/progress')) {
      return _okList(const []);
    }
    // `GET /orders/:id` — faol buyurtmani yangilash (yo'lovchi yoki haydovchi).
    if (method == 'GET' && RegExp(r'/orders/[^/]+$').hasMatch(path)) {
      final id = path.split('/').last;
      final order = [_passengerOrder, _driverOrder]
          .firstWhere((o) => o?['id'] == id, orElse: () => null);
      if (order != null) return _ok(order);
    }

    // ---- "Hammasi joyidami?" safar tekshiruvi ----
    if (path.endsWith('/safety/checks/active')) {
      return {'success': true, 'data': null};
    }
    if (path.contains('/safety/checks/') && path.endsWith('/respond')) {
      final id = path.split('/safety/checks/').last.replaceAll('/respond', '');
      return _ok({'checkId': id, 'status': body['response'] ?? 'ok'});
    }

    // Fallback: empty success
    return _ok({});
  }

  // ---------- Passenger trip simulation ----------

  Map<String, dynamic> _buildPassengerOrder(Map<String, dynamic> body) {
    _orderSeq++;
    final pickup = body['pickup'] as Map?;
    final dropoff = body['dropoff'] as Map?;
    return {
      'id': 'demo-order-$_orderSeq',
      'passengerId': DemoData.passengerUserId,
      'pickup': {
        'address': pickup?['address'] ?? DemoData.pickupAddress,
        'lat': (pickup?['lat'] as num?)?.toDouble() ?? DemoData.pickupLat,
        'lng': (pickup?['lng'] as num?)?.toDouble() ?? DemoData.pickupLng,
      },
      'dropoff': {
        'address': dropoff?['address'] ?? DemoData.dropoffAddress,
        'lat': (dropoff?['lat'] as num?)?.toDouble() ?? DemoData.dropoffLat,
        'lng': (dropoff?['lng'] as num?)?.toDouble() ?? DemoData.dropoffLng,
      },
      'status': 'searching',
      'estimatedPrice': (body['estimatedPrice'] as num?)?.toDouble() ?? _lastEstimate ?? 18500,
      'createdAt': DateTime.now().toIso8601String(),
      'driver': null,
      'tariffId': body['tariffId'],
    };
  }

  void _startPassengerTrip() {
    final order = _passengerOrder;
    if (order == null) return;
    final pickup = order['pickup'] as Map<String, dynamic>;
    final dropoff = order['dropoff'] as Map<String, dynamic>;
    final pLat = pickup['lat'] as double;
    final pLng = pickup['lng'] as double;
    final dLat = dropoff['lat'] as double;
    final dLng = dropoff['lng'] as double;

    // Driver found + assigned. Saqlangan buyurtma ham yangilanadi: ilova
    // qayta ulanganda `GET /orders/:id` bilan holatni tiklaydi va eski
    // "searching" ni olib, ekranni orqaga qaytarardi.
    _schedule(2500, () {
      _setPassengerStatus('accepted', withDriver: true);
      _socket.simulateIncoming(SocketEvents.orderAccepted, {'driver': DemoData.driver()});
    });

    // Driver drives toward the pickup point.
    _animate(
      fromLat: DemoData.driverStartLat,
      fromLng: DemoData.driverStartLng,
      toLat: pLat,
      toLng: pLng,
      startMs: 3000,
      steps: 8,
      stepMs: 700,
    );

    // Arrived at pickup.
    _schedule(9200, () {
      _setPassengerStatus('arrived');
      _socket.simulateIncoming(SocketEvents.orderArrived, {'message': 'Your driver has arrived'});
    });

    // Trip starts, drive to destination.
    _schedule(12000, () {
      _setPassengerStatus('in_progress');
      _socket.simulateIncoming(SocketEvents.orderInProgress, {'message': 'Trip started'});
    });
    _animate(
      fromLat: pLat,
      fromLng: pLng,
      toLat: dLat,
      toLng: dLng,
      startMs: 12500,
      steps: 9,
      stepMs: 700,
    );

    // Completed → triggers rating screen.
    _schedule(19500, () {
      _socket.simulateIncoming(SocketEvents.orderCompleted, {
        'finalPrice': order['estimatedPrice'],
        'actualDistanceKm': 6.4,
        'actualDurationMin': 17,
      });
    });
  }

  void _animate({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
    required int startMs,
    required int steps,
    required int stepMs,
  }) {
    for (var i = 1; i <= steps; i++) {
      final t = i / steps;
      final lat = fromLat + (toLat - fromLat) * t;
      final lng = fromLng + (toLng - fromLng) * t;
      _schedule(startMs + i * stepMs, () {
        _socket.simulateIncoming(SocketEvents.driverLocationUpdate, {'lat': lat, 'lng': lng});
      });
    }
  }

  // ---------- Driver-side simulation ----------

  void _startDriverOffer() {
    _schedule(3000, () {
      _orderSeq++;
      _driverOrder = {
        'id': 'demo-doffer-$_orderSeq',
        'passengerId': DemoData.passengerUserId,
        'pickup': {
          'address': DemoData.pickupAddress,
          'lat': DemoData.pickupLat,
          'lng': DemoData.pickupLng,
        },
        'dropoff': {
          'address': DemoData.dropoffAddress,
          'lat': DemoData.dropoffLat,
          'lng': DemoData.dropoffLng,
        },
        'status': 'searching',
        'estimatedPrice': 18500,
        'createdAt': DateTime.now().toIso8601String(),
        'driver': null,
        'tariffId': 'tariff-komfort',
        'distanceKm': 4.2,
        'durationMin': 14,
        'tripDistanceKm': 4.2,
        'tripDurationMin': 14,
        'passenger': {
          'firstName': 'Aziz',
          'lastName': 'Karimov',
          'phone': '+998901234567',
        },
      };
      _socket.simulateIncoming(SocketEvents.newOrderOffer, _driverOrder);
    });
  }

  /// Yo'lovchining saqlangan demo buyurtmasi holatini yangilaydi.
  void _setPassengerStatus(String status, {bool withDriver = false}) {
    final order = _passengerOrder;
    if (order == null) return;
    _passengerOrder = {
      ...order,
      'status': status,
      if (withDriver) 'driver': DemoData.driver(),
    };
  }

  Map<String, dynamic> _updateDriverStatus(String status) {
    final order = Map<String, dynamic>.from(_driverOrder ?? {});
    order['status'] = status;
    order['driver'] = DemoData.driver();
    return order;
  }

  // ---------- helpers ----------

  /// `/orders/<id>/receipt` dan `<id>` ni ajratadi.
  String _orderIdFrom(String path, String suffix) {
    final withoutSuffix = path.substring(0, path.length - suffix.length);
    return withoutSuffix.split('/').last;
  }

  /// Chek uchun buyurtma: avval jonli safar, keyin tarix. Topilmasa — eng
  /// so'nggi tarix yozuvi, chunki demo'da "yo'q buyurtma" xato ekrani emas,
  /// mahsulot buzuq degan taassurot qoldiradi.
  Map<String, dynamic> _findOrder(String id) {
    final live = _passengerOrder;
    if (live != null && live['id'] == id) return live;

    final history = DemoData.orderHistory();
    for (final order in history) {
      if (order['id'] == id) return order;
    }
    return history.first;
  }

  Map<String, dynamic> _ok(Map<String, dynamic> data) => {'success': true, 'data': data};
  Map<String, dynamic> _okList(List<Map<String, dynamic>> data) =>
      {'success': true, 'data': data};

  void _schedule(int ms, void Function() action) {
    _timers.add(Timer(Duration(milliseconds: ms), action));
  }

  void _cancelTimers() {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
  }

  void _reset() {
    _cancelTimers();
    _passengerOrder = null;
    _driverOrder = null;
    // Chiqishdan keyin chaqim va hamyon ham boshlang'ich holatga qaytadi,
    // aks holda keyingi ko'rsatuv oldingi seansning pulidan boshlanardi.
    _tips.clear();
    _walletBalance = 120000;
  }
}
