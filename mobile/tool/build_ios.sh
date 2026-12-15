#!/usr/bin/env bash
# iOS build — ikki rejim:
#
#   tool/build_ios.sh passenger|driver [--install <device-udid>]
#       Mac'da qurilmaga sinov build'i (`flutter build ios --release`):
#       passenger — `-t lib/main_passenger.dart` (Runner sxemasi),
#       driver    — `--flavor driver -t lib/main_driver.dart`.
#       `--install` — `xcrun devicectl` bilan ulangan iPhone'ga o'rnatadi
#       (UDID: `xcrun devicectl list devices`).
#
#   tool/build_ios.sh            (argumentsiz)
#       App Store IPA (faqat yo'lovchi) — Codemagic shunday chaqiradi
#       (codemagic.yaml). Pastdagi "IPA rejimi" izohiga qarang.
#
# ⚠️ HAR BIR --dart-define ALOHIDA ARGUMENT. 2026-12-15 dagi buildlar
# hamma define'larni bitta qo'shtirnoqli satr qilib berganidan buzildi:
# `--dart-define="API_BASE_URL=... --dart-define=WS_URL=..."` — Flutter
# hammasini API_BASE_URL qiymati deb oldi, har bir so'rov yiqildi. Shuning
# uchun define'lar bash massivida, build'dan keyin esa
# `strings App.framework/App` bilan tekshiriladi: API_BASE_URL ichida bo'shliq
# yoki `--dart-define` bo'lsa skript qizil bilan yiqiladi.
#
# Sinov rejimidagi manzillar (muhit o'zgaruvchisi bilan almashtirsa bo'ladi):
#   API_BASE_URL   https://api.92-5-69-158.sslip.io/api/v1
#   WS_URL         https://api.92-5-69-158.sslip.io
#   MAP_TILES_URL  https://tiles.openfreemap.org/planet
#   MAP_GLYPHS_URL https://tiles.openfreemap.org/fonts/{fontstack}/{range}.pbf
# `mobile/.env.dart-defines.json` bo'lsa (MAPTILER_KEY, SENTRY_DSN, ...)
# `--dart-define-from-file` bilan qo'shiladi — Codemagic ham uni
# `MOBILE_DART_DEFINES_JSON` sirridan shu nomga yozadi.
#
# Muhit: Flutter PATH'da, `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`
# (skript o'zi qo'yadi, agar berilmagan bo'lsa).
#
# ---- IPA rejimi (argumentsiz) ----
# iOS (faqat YO'LOVCHI ilovasi) — App Store'ga yuklanadigan IPA.
#
# Faqat macOS + Xcode'da ishlaydi (Linux'da iOS build qilib bo'lmaydi).
# Odatda Codemagic chaqiradi (repo ildizidagi codemagic.yaml); qo'lda Mac'da:
#
#   API_BASE_URL=https://<domen>/api/v1 WS_URL=https://<domen> tool/build_ios.sh
#
# NEGA FLAVORSIZ. Android'da bitta koddan ikki ilova (passenger/driver)
# flavor bilan yig'iladi. iOS'ga faqat yo'lovchi chiqadi (docs/IOS-RELEASE.md),
# shuning uchun Xcode'da bitta "Runner" sxemasi = yo'lovchi ilovasi
# (`uz.angren.taxi.passenger`). Flavorsiz build pubspec'dagi
# `flavors: [driver]` assetlarini (ovoz bo'laklari) qo'shmaydi — kerak ham emas.
#
# Oldindan kerak:
#   - ios/Runner/GoogleService-Info.plist (Firebase → iOS ilova; push uchun)
#   - imzo: Codemagic avtomatik qiladi; qo'lda — Xcode'da Team tanlangan bo'lsin
#
# Versiya, Sentry va `.env.dart-defines.json` qoidalari tool/build_release.sh
# bilan bir xil: build raqami = git commitlar soni (App Store ham har yuklashda
# oshishini talab qiladi), DSN'siz reliz `ALLOW_NO_SENTRY=1` siz yig'ilmaydi.
# macOS bash 3.2: bo'sh massivni `set -u` bilan yoyish "unbound variable" beradi,
# shuning uchun pastda `${arr[@]+"${arr[@]}"}` shakli.
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ "$(uname)" != "Darwin" ]]; then
  echo "❌ iOS build faqat macOS'da (Xcode) ishlaydi. Codemagic'dan foydalaning: docs/IOS-RELEASE.md" >&2
  exit 1
fi

usage() {
  echo "Ishlatish: tool/build_ios.sh passenger|driver [--install <device-udid>]" >&2
  echo "           tool/build_ios.sh                (argumentsiz — Codemagic IPA)" >&2
  exit 2
}

fail() {
  echo >&2
  echo "❌❌❌ $*" >&2
  exit 1
}

# `strings` natijasida har bir define qiymati O'Z satrida bo'lishi kerak.
# Yopishib ketgan build'da API_BASE_URL satri
# "https://.../api/v1 --dart-define=WS_URL=..." bo'lib chiqadi.
verify_defines() {
  local app_bin="build/ios/iphoneos/Runner.app/Frameworks/App.framework/App"
  [[ -f "$app_bin" ]] || fail "$app_bin topilmadi — build natijasi yo'q"
  local dump
  dump="$(strings "$app_bin")"

  if grep -qF -- '--dart-define' <<<"$dump"; then
    grep -nF -- '--dart-define' <<<"$dump" | head -5 >&2
    fail "App ichida '--dart-define' matni bor — define'lar bitta satrga yopishgan"
  fi
  local api_lines
  api_lines="$(grep -F -- "$API_BASE_URL" <<<"$dump" || true)"
  [[ -n "$api_lines" ]] || fail "API_BASE_URL ($API_BASE_URL) App ichida topilmadi"
  if grep -vxF -- "$API_BASE_URL" <<<"$api_lines" | grep -q '[[:space:]]'; then
    grep -vxF -- "$API_BASE_URL" <<<"$api_lines" | head -5 >&2
    fail "API_BASE_URL ichida bo'shliq bor — boshqa define'lar unga yopishgan"
  fi
  grep -qxF -- "$API_BASE_URL" <<<"$dump" || fail "API_BASE_URL alohida satr emas: $(head -1 <<<"$api_lines")"

  local value
  for value in "$WS_URL" "$MAP_TILES_URL" "$MAP_GLYPHS_URL"; do
    grep -qF -- "$value" <<<"$dump" || fail "Define qiymati App ichida yo'q: $value"
  done
  echo "✅ Define'lar tekshirildi: API_BASE_URL = $API_BASE_URL (bo'shliqsiz, alohida)"
}

build_device() {
  local app="$1"
  shift
  local install_udid=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --install)
        [[ $# -ge 2 && -n "$2" ]] || usage
        install_udid="$2"
        shift 2
        ;;
      *) usage ;;
    esac
  done

  export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
  API_BASE_URL="${API_BASE_URL:-https://api.92-5-69-158.sslip.io/api/v1}"
  WS_URL="${WS_URL:-https://api.92-5-69-158.sslip.io}"
  MAP_TILES_URL="${MAP_TILES_URL:-https://tiles.openfreemap.org/planet}"
  # `{fontstack}` ni `${VAR:-...}` ichiga yozib bo'lmaydi (bash birinchi `}` da
  # kesadi) — standart qiymat alohida o'zgaruvchida.
  local default_glyphs='https://tiles.openfreemap.org/fonts/{fontstack}/{range}.pbf'
  MAP_GLYPHS_URL="${MAP_GLYPHS_URL:-$default_glyphs}"
  local value
  for value in "$API_BASE_URL" "$WS_URL" "$MAP_TILES_URL" "$MAP_GLYPHS_URL"; do
    [[ "$value" =~ [[:space:]] ]] && fail "Define qiymatida bo'shliq: '$value'"
  done

  local -a target_args
  case "$app" in
    passenger) target_args=(-t lib/main_passenger.dart) ;;
    driver) target_args=(--flavor driver -t lib/main_driver.dart) ;;
    *) usage ;;
  esac

  # Har bir define — ALOHIDA massiv elementi (yuqoridagi ⚠️ ga qarang).
  local -a define_args=(
    "--dart-define=API_BASE_URL=$API_BASE_URL"
    "--dart-define=WS_URL=$WS_URL"
    "--dart-define=MAP_TILES_URL=$MAP_TILES_URL"
    "--dart-define=MAP_GLYPHS_URL=$MAP_GLYPHS_URL"
  )
  local defines_file=".env.dart-defines.json"
  if [[ -f "$defines_file" ]]; then
    define_args+=("--dart-define-from-file=$defines_file")
  else
    echo "⚠️  $defines_file yo'q — MAPTILER_KEY/SENTRY_DSN'siz build (dart-defines.example.json ga qarang)" >&2
  fi

  echo "==> iOS $app (qurilma build'i)"
  printf '    %q\n' flutter build ios --release "${target_args[@]}" "${define_args[@]}"
  flutter build ios --release "${target_args[@]}" "${define_args[@]}"

  verify_defines

  if [[ -n "$install_udid" ]]; then
    echo "==> $install_udid ga o'rnatilmoqda"
    xcrun devicectl device install app --device "$install_udid" build/ios/iphoneos/Runner.app
  fi
}

case "${1:-}" in
  passenger | driver)
    build_device "$@"
    exit 0
    ;;
  "") ;; # IPA rejimi — pastda.
  *) usage ;;
esac

: "${API_BASE_URL:?API_BASE_URL berilmagan (https://<domen>/api/v1)}"
: "${WS_URL:?WS_URL berilmagan (https://<domen>)}"

if [[ ! -f ios/Runner/GoogleService-Info.plist ]]; then
  echo "❌ ios/Runner/GoogleService-Info.plist yo'q — push ishlamaydi va Xcode build yiqiladi." >&2
  echo "   Firebase Console → Project settings → iOS ilova (uz.angren.taxi.passenger) → yuklab oling." >&2
  exit 1
fi

defines_file=".env.dart-defines.json"
if [[ ! -f "$defines_file" ]]; then
  echo "⚠️  $defines_file yo'q — xarita kalitisiz build bo'ladi (dart-defines.example.json ga qarang)" >&2
  defines_args=()
else
  defines_args=(--dart-define-from-file="$defines_file")
fi

sentry_args=()
if [[ -n "${SENTRY_DSN:-}" ]]; then
  sentry_args=(--dart-define=SENTRY_DSN="$SENTRY_DSN")
elif [[ ! -f "$defines_file" ]] || ! grep -q '"SENTRY_DSN" *: *"[^"]' "$defines_file"; then
  if [[ "${ALLOW_NO_SENTRY:-}" != "1" ]]; then
    echo "❌ SENTRY_DSN yo'q ($defines_file yoki muhit o'zgaruvchisi)." >&2
    echo "   Yiqilishlarsiz reliz kerak bo'lsa: ALLOW_NO_SENTRY=1" >&2
    exit 1
  fi
  echo "⚠️  SENTRY_DSN'siz build — yiqilishlar yuborilmaydi" >&2
fi

version_name="$(sed -n 's/^version: *//p' pubspec.yaml | cut -d+ -f1)"
build_number="${BUILD_NUMBER:-$(git rev-list --count HEAD)}"
version="${version_name}+${build_number}"
echo "==> iOS yo'lovchi, versiya $version"

export_args=()
if [[ -n "${EXPORT_OPTIONS_PLIST:-}" ]]; then
  export_args=(--export-options-plist="$EXPORT_OPTIONS_PLIST")
fi

flutter build ipa --release \
  -t lib/main_passenger.dart \
  --build-name="$version_name" --build-number="$build_number" \
  --obfuscate --split-debug-info="build/symbols/ios" \
  --extra-gen-snapshot-options=--save-obfuscation-map="build/symbols/ios/obfuscation.map.json" \
  ${export_args[@]+"${export_args[@]}"} \
  ${defines_args[@]+"${defines_args[@]}"} \
  ${sentry_args[@]+"${sentry_args[@]}"} \
  --dart-define=API_BASE_URL="$API_BASE_URL" \
  --dart-define=WS_URL="$WS_URL"

if [[ -n "${SENTRY_AUTH_TOKEN:-}" ]]; then
  # Android yo'lovchisi bilan bir xil reliz nomi: <bundleId>@<version>.
  dart run sentry_dart_plugin \
    --sentry-define=release="uz.angren.taxi.passenger@${version}" \
    --sentry-define=upload_debug_symbols=true \
    --sentry-define=upload_source_maps=false \
    --sentry-define=symbols_path="build/symbols/ios" \
    --sentry-define=dart_symbol_map_path="build/symbols/ios/obfuscation.map.json"
fi

echo
echo "IPA (App Store Connect'ga yuklang):"
ls -lh build/ios/ipa/*.ipa
