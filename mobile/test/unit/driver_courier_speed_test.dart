// Migr 061: buyurtmaning `driver` maydonida server kuryer transporti va
// tezligini beradi — yo'lovchi ETA'si shu bilan hisoblanadi.
import 'package:angren_taxi/shared/models/courier_transport.dart';
import 'package:angren_taxi/shared/models/driver.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(Map<String, dynamic> extra) => {
      'id': 'd1',
      'phone': '+998900000000',
      'name': 'Ali',
      ...extra,
    };

void main() {
  test('piyoda kuryer: transport va tezlik o\'qiladi', () {
    final driver = Driver.fromJson(_json({'courierTransport': 'foot', 'courierSpeedKmh': 4.5}));
    expect(driver.courierTransport, CourierTransport.foot);
    expect(driver.courierSpeedKmh, 4.5);
    expect(Driver.fromJson(driver.toJson()), driver);
  });

  test('decimal satr ham o\'qiladi; null/0 — mashina (null)', () {
    expect(Driver.fromJson(_json({'courierSpeedKmh': '14'})).courierSpeedKmh, 14);
    expect(Driver.fromJson(_json({'courierSpeedKmh': null})).courierSpeedKmh, isNull);
    expect(Driver.fromJson(_json({'courierSpeedKmh': 0})).courierSpeedKmh, isNull);
    expect(Driver.fromJson(_json({})).courierSpeedKmh, isNull);
  });
}
