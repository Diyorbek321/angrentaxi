import 'package:geocoding/geocoding.dart';

/// Google "Plus Code" (masalan `236P+V3J`). iPhone geokoderi ko'cha nomi
/// bo'lmagan joy uchun `street`/`name` ga shuni qaytaradi — odam uchun
/// ma'nosiz, "Oxirgi manzillar"da "236P+V3J, Angren" bo'lib chiqardi.
final RegExp _plusCode = RegExp(
  r'^[23456789CFGHJMPQRVWX]{2,8}\+[23456789CFGHJMPQRVWX]{0,3}$',
  caseSensitive: false,
);

bool isPlusCode(String? text) =>
    text != null && _plusCode.hasMatch(text.trim());

/// Geokoder javobidan odam o'qiydigan manzil: ko'cha (uy raqami bilan),
/// mahalla, shahar. Plus Code va takrorlar tashlab yuboriladi. Hech narsa
/// qolmasa — bo'sh qator (chaqiruvchi o'z zaxira matnini qo'yadi).
String formatPlacemark(Placemark p) {
  final thoroughfare = [p.thoroughfare, p.subThoroughfare]
      .where((e) => e != null && e.trim().isNotEmpty)
      .join(' ');
  final candidates = [p.street, thoroughfare, p.name];
  final street = candidates.firstWhere(
    (e) => e != null && e.trim().isNotEmpty && !isPlusCode(e),
    orElse: () => null,
  );
  final parts = <String>[];
  for (final part in [street, p.subLocality, p.locality]) {
    final text = part?.trim() ?? '';
    if (text.isEmpty || isPlusCode(text)) continue;
    if (parts.any((e) => e.toLowerCase() == text.toLowerCase())) continue;
    parts.add(text);
  }
  return parts.join(', ');
}

/// Allaqachon saqlangan manzildan (eski buyurtmalar) Plus Code bo'lagini
/// olib tashlaydi: "236P+V3J, Angren" → "Angren".
String cleanStoredAddress(String address) {
  final parts = address
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty && !isPlusCode(e))
      .toList();
  return parts.isEmpty ? address : parts.join(', ');
}
