// iOS: maplibre_gl JSON uslubni qabul qilmaydi — fayl yo'li beriladi.
//
// ⚠️ NIMANI QO'RIQLAYDI. iPhone'da xarita BUTUNLAY bo'sh chiqqan xato:
// `setStyleString` JSON ko'rsa "not supported" deb hech narsa chizmaydi.
import 'dart:io';

import 'package:angren_taxi/core/config/map_style.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const json = '{"version":8,"sources":{},"layers":[]}';

  test('iOS — absolyut fayl yo\'li, ichida aynan o\'sha hujjat', () async {
    final s = await MapStyleLoader.toStyleString(json, ios: true);
    expect(s.startsWith('/'), isTrue, reason: s);
    expect(File(s).readAsStringSync(), json);
  });

  test('iOS — bir xil hujjat bir xil faylga (qayta yozilmaydi)', () async {
    final a = await MapStyleLoader.toStyleString(json, ios: true);
    final b = await MapStyleLoader.toStyleString(json, ios: true);
    expect(a, b);
    final c = await MapStyleLoader.toStyleString('$json ', ios: true);
    expect(c, isNot(a));
  });

  test('Android — JSON o\'zgarishsiz', () async {
    expect(await MapStyleLoader.toStyleString(json, ios: false), json);
  });
}
