import 'package:angren_taxi/core/network/api_client.dart';
import 'package:angren_taxi/core/network/api_endpoints.dart';

class PlaceSuggestion {
  const PlaceSuggestion({
    required this.name,
    required this.subtitle,
    required this.lat,
    required this.lng,
  });

  final String name;

  /// Tur va ko'cha: "Maktab · Navoiy ko'chasi 12" (bo'sh bo'lishi mumkin).
  final String subtitle;
  final double lat;
  final double lng;
}

/// Angren ichidagi joy va ko'chalarni server ro'yxatidan qidiradi
/// (`GET /routing/places`, OSM asosida).
///
/// Telefon geokoderi Angrendagi bozor, maktab, kasalxonani deyarli bilmaydi:
/// "bozor" so'rovi bo'sh qaytardi. Server lotin/kirill va o'/o' farqlarini
/// bir xil ko'radi, "bozor", "maktab" kabi so'zlarni joy turiga ham
/// moslaydi.
class PlaceSearchService {
  PlaceSearchService(this._api);

  final ApiClient _api;

  /// Tarmoq yoki server xatosida `null` — chaqiruvchi telefon geokoderiga
  /// o'tadi. Bo'sh ro'yxat — server ishladi, lekin hech narsa topmadi.
  Future<List<PlaceSuggestion>?> search(
    String query, {
    double? lat,
    double? lng,
    String lang = 'uz',
  }) async {
    try {
      final response = await _api.get(
        ApiEndpoints.routingPlaces,
        params: {
          'q': query,
          if (lat != null) 'lat': lat,
          if (lng != null) 'lng': lng,
          'lang': lang == 'ru' ? 'ru' : 'uz',
          'limit': 8,
        },
      );
      final body = response.data;
      final data = body is Map<String, dynamic> ? body['data'] : null;
      if (data is! List) return null;
      return [
        for (final item in data.whereType<Map<String, dynamic>>())
          PlaceSuggestion(
            name: item['name'] as String? ?? '',
            subtitle: item['subtitle'] as String? ?? '',
            lat: (item['lat'] as num).toDouble(),
            lng: (item['lng'] as num).toDouble(),
          ),
      ];
    } catch (_) {
      return null;
    }
  }
}
