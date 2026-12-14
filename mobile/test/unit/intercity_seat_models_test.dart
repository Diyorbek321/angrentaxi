import 'package:angren_taxi/features/intercity/models/intercity_models.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(Map<String, dynamic> extra) => {
      'id': 't1',
      'route': const {
        'id': 'r1',
        'origin': {'id': 'a', 'name': 'Angren'},
        'destination': {'id': 'b', 'name': 'Rohat krugi'},
      },
      'tripClass': 'start',
      'departureAt': '2026-12-20T02:00:00.000Z',
      'status': 'open',
      'seatsTotal': 4,
      'seatsLeft': 3,
      'wholeCarAvailable': false,
      'seatPrice': 25000,
      'wholeCarPrice': 100000,
      ...extra,
    };

void main() {
  group("O'rindiq maydonlari (058)", () {
    test('server sxemasi o‘qiladi va mashina tartibida saqlanadi', () {
      final trip = IntercityTrip.fromJson(_json({
        'offeredSeats': ['BR', 'F', 'BL', 'BM'],
        'takenSeats': ['BL'],
        'frontSeatSurcharge': 5000,
      }));
      expect(trip.hasSeatMap, isTrue);
      expect(trip.offeredSeats, ['F', 'BL', 'BM', 'BR']);
      expect(trip.freeSeats, ['F', 'BM', 'BR']);
      expect(trip.priceForSeats(['BM']), 25000);
      expect(trip.priceForSeats(['F', 'BR']), 55000);
    });

    test("eski server (sxemasiz) — eski hisoblagich yo'li", () {
      final trip = IntercityTrip.fromJson(_json({}));
      expect(trip.hasSeatMap, isFalse);
      expect(trip.takenSeats, isEmpty);
      expect(trip.frontSeatSurcharge, 0);
    });

    test("bandlar joy kodlarini o'qiydi, noma'lumlarini tashlaydi", () {
      final booking = IntercityBooking.fromJson({
        'orderId': 'o1',
        'status': 'scheduled',
        'price': 50000,
        'seatCodes': ['BR', 'XX', 'BL'],
      });
      expect(booking.seatCodes, ['BL', 'BR']);
      final driver = IntercityDriverBooking.fromJson({
        'orderId': 'o1',
        'status': 'scheduled',
        'price': 50000,
        'passenger': {'name': 'Ali'},
        'seatCodes': ['F'],
      });
      expect(driver.seatCodes, ['F']);
    });

    test('yopiq sinov: withEnabled qolgan sozlamalarni saqlaydi', () {
      const base = IntercityPublicSettings(maxSeatsPerBooking: 2, freeCancelMinutes: 90);
      final on = base.withEnabled(true);
      expect(on.enabled, isTrue);
      expect(on.maxSeatsPerBooking, 2);
      expect(on.freeCancelMinutes, 90);
    });
  });
}
