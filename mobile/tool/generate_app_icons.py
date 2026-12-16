#!/usr/bin/env python3
"""Angren Taxi ikonka to'plami → `assets/fonts/app_icons.ttf` + `lib/core/config/app_icons.dart`.

Nega shrift: ilova kodi hamma joyda `IconData` bilan ishlaydi (`Icon(...)`,
`ServiceCatalogEntry.icon`, nav, menyu qatorlari). Shrift-ikonka `Icons.*`
o'rniga TO'G'RIDAN-TO'G'RI qo'yiladi: rang, o'lcham, semantika, tree-shaking —
hammasi o'zgarishsiz ishlaydi.

Uslub qoidalari (to'plam bir qo'ldan chiqqandek ko'rinishi uchun):
  * 24×24 setka, 2px chekka bo'sh joy (asosiy shakl 3..21 ichida);
  * kontur ikonkalar — 1.9 qalinlik, yumaloq uch va burchak;
  * "_fill" variantlar (faol nav holati) — o'sha siluet to'ldirilgan,
    ichki detallar KESIB olinadi (oq chiziq bo'lib ko'rinadi);
  * burchaklar yumaloq, hech qanday o'tkir uch yo'q.

Ikki manba:
  * `ICONS` — qo'lda chizilgan brend ikonkalar (nav, xizmatlar);
  * `LUCIDE` — qolgan umumiy ikonkalar `tool/icon_src/lucide/*.svg` dan
    (Lucide, ISC litsenziya). Ular ham shu yerda 1.9 qalinlikda qayta
    chiziladi, shuning uchun to'plam bir xil ko'rinadi. Yangi ikonka:
    SVG'ni o'sha papkaga ko'chirib, `LUCIDE` ga qator qo'shing.
  Kod nuqtalari tartib bo'yicha beriladi — yangi ikonkani faqat OXIRIGA
  qo'shing, aks holda eski build'lardagi kod nuqtalari siljiydi.

Talab: `pip install fonttools skia-pathops` (alohida venv yetarli).
    python3 tool/generate_app_icons.py
"""
import pathlib
import xml.etree.ElementTree as ET

import pathops
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.svgLib.path import parse_path

ROOT = pathlib.Path(__file__).resolve().parent.parent
FONT_OUT = ROOT / "assets" / "fonts" / "app_icons.ttf"
DART_OUT = ROOT / "lib" / "core" / "config" / "app_icons.dart"
LUCIDE_DIR = ROOT / "tool" / "icon_src" / "lucide"

UPM = 1024
K = UPM / 24.0
W = 1.9  # chiziq qalinligi (24 setkada)


def circle(cx, cy, r):
    return (f"M{cx - r} {cy} a{r} {r} 0 1 0 {2 * r} 0 "
            f"a{r} {r} 0 1 0 {-2 * r} 0 Z")


def rrect(x, y, w, h, r):
    return (f"M{x + r} {y} H{x + w - r} a{r} {r} 0 0 1 {r} {r} V{y + h - r} "
            f"a{r} {r} 0 0 1 {-r} {r} H{x + r} a{r} {r} 0 0 1 {-r} {-r} "
            f"V{y + r} a{r} {r} 0 0 1 {r} {-r} Z")


# Har ikonka — amallar ketma-ketligi:
#   ("s", d)        chiziq (stroke) qo'shish
#   ("f", d)        to'ldirilgan shakl qo'shish
#   ("x", d)        to'ldirilgan shaklni KESIB olish
#   ("xs", d, w)    w qalinlikdagi chiziqni kesib olish
HOUSE = "M4 10.6 L12 4 L20 10.6 V18.8 a1.7 1.7 0 0 1 -1.7 1.7 H5.7 a1.7 1.7 0 0 1 -1.7 -1.7 Z"
RECEIPT = ("M5.5 4.8 a1.3 1.3 0 0 1 1.3 -1.3 H17.2 a1.3 1.3 0 0 1 1.3 1.3 V20.5 "
           "L16.33 19.2 L14.17 20.5 L12 19.2 L9.83 20.5 L7.67 19.2 L5.5 20.5 Z")
BAG = "M5.2 8.2 H18.8 L18 18.9 a1.9 1.9 0 0 1 -1.9 1.7 H7.9 a1.9 1.9 0 0 1 -1.9 -1.7 Z"
BAG_HANDLE = "M9 10.5 V7 a3 3 0 0 1 6 0 V10.5"
PIN = "M12 21.2 C12 21.2 5 14.9 5 9.8 a7 7 0 0 1 14 0 C19 14.9 12 21.2 12 21.2 Z"
BELL = "M6.2 16.6 V11 a5.8 5.8 0 0 1 11.6 0 V16.6 L19.3 18.1 H4.7 Z"

ICONS = {
    # --- Pastki navigatsiya --------------------------------------------------
    "home": [("s", HOUSE), ("s", "M10 20.5 V15.6 H14 V20.5")],
    "home_fill": [("f", HOUSE), ("s", HOUSE), ("x", rrect(10, 14.6, 4, 6.4, 1))],
    "orders": [("s", RECEIPT), ("s", "M9 8.5 H15"), ("s", "M9 12 H15"), ("s", "M9 15.5 H12.6")],
    "orders_fill": [("f", RECEIPT), ("s", RECEIPT),
                    ("xs", "M9 8.5 H15", W), ("xs", "M9 12 H15", W), ("xs", "M9 15.5 H12.6", W)],
    "bag": [("s", BAG), ("s", BAG_HANDLE)],
    "bag_fill": [("f", BAG), ("s", BAG), ("s", "M9 8.2 V7 a3 3 0 0 1 6 0 V8.2"),
                 ("x", circle(9, 11.2, 1.15)), ("x", circle(15, 11.2, 1.15))],
    "user": [("s", circle(12, 8, 3.6)), ("s", "M4.8 20.2 a7.2 6.4 0 0 1 14.4 0")],
    "user_fill": [("f", circle(12, 8, 4.5)),
                  ("f", "M3.9 20.6 a8.1 7.3 0 0 1 16.2 0 Z")],
    # --- Xizmatlar ----------------------------------------------------------
    "taxi": [("f", rrect(9.8, 3, 4.4, 2.6, 0.8)),
             ("s", "M5.2 11 L6.7 7.4 a1.2 1.2 0 0 1 1.1 -0.8 H16.2 a1.2 1.2 0 0 1 1.1 0.8 L18.8 11"),
             ("s", rrect(3.5, 11, 17, 6, 1.6)),
             ("f", rrect(5.3, 16.2, 3.2, 3.8, 1.1)), ("f", rrect(15.5, 16.2, 3.2, 3.8, 1.1)),
             ("f", circle(7.3, 14, 1.25)), ("f", circle(16.7, 14, 1.25))],
    "cargo": [("s", rrect(2.5, 5.5, 11.5, 11, 1.4)),
              ("s", "M14 9.2 H17.6 a1.5 1.5 0 0 1 1.2 0.6 L21 12.6 V15.1 a1.4 1.4 0 0 1 -1.4 1.4 H14"),
              ("x", circle(7, 17.3, 3.1)), ("x", circle(17.3, 17.3, 3.1)),
              ("s", circle(7, 17.3, 1.8)), ("s", circle(17.3, 17.3, 1.8))],
    "food": [("s", "M6.8 3.2 V8.2 a2.2 2.2 0 0 0 4.4 0 V3.2"), ("s", "M9 3.2 V20.8"),
             ("s", "M17 20.8 V3.2 C15.1 4.6 14.4 7.2 14.4 10.2 C14.4 12.3 15.3 13.3 17 13.3")],
    "market": [("s", "M4.2 8.8 L5.6 4.3 a1 1 0 0 1 0.95 -0.7 H17.45 a1 1 0 0 1 0.95 0.7 L19.8 8.8"),
               ("s", "M4.2 8.8 a2.6 2.6 0 0 0 5.2 0 a2.6 2.6 0 0 0 5.2 0 a2.6 2.6 0 0 0 5.2 0"),
               ("s", "M5.6 12.2 V19.2 a1.2 1.2 0 0 0 1.2 1.2 H17.2 a1.2 1.2 0 0 0 1.2 -1.2 V12.2"),
               ("s", "M10 20.4 V16 H14 V20.4")],
    "parcel": [("s", "M12 3 L20 7.4 V16.6 L12 21 L4 16.6 V7.4 Z"),
               ("s", "M4.3 7.6 L12 11.9 L19.7 7.6"), ("s", "M12 11.9 V20.6"),
               ("s", "M8 5.2 L16 9.6")],
    "intercity": [("s", circle(6, 18, 2.2)),
                  ("s", "M8.2 18 H15 a3 3 0 0 0 0 -6 H9 a3 3 0 0 1 0 -6 H13.5"),
                  ("f", "M18 11.2 C18 11.2 14.8 8.4 14.8 6.1 a3.2 3.2 0 0 1 6.4 0 C21.2 8.4 18 11.2 18 11.2 Z"),
                  ("x", circle(18, 6.1, 1.1))],
    # --- Sarlavha / umumiy -------------------------------------------------
    "pin": [("f", PIN), ("x", circle(12, 9.8, 2.6))],
    "search": [("s", circle(10.8, 10.8, 6.3)), ("s", "M15.6 15.6 L20.4 20.4")],
    "bell": [("f", BELL), ("f", circle(12, 4.1, 1.3)),
             ("s", "M10.1 20.2 a2 2 0 0 0 3.8 0")],
    "wallet": [("f", rrect(3.5, 7, 17, 13.5, 2.2)),
               ("s", "M4.2 7.6 V6.8 a1.8 1.8 0 0 1 1.8 -1.8 H16.2 V7"),
               ("x", "M14.5 11.4 H21 V16.6 H14.5 a2.6 2.6 0 0 1 0 -5.2 Z"),
               ("f", circle(15.2, 14, 1.15))],
}


# Qo'lda: xarita/marshrut nuqtalari (Lucide'da mos shakl yo'q).
ICONS.update({
    "pin_outline": [("s", PIN), ("s", circle(12, 9.8, 2.6))],
    "dot": [("f", circle(12, 12, 6))],
    "origin_dot": [("f", circle(12, 12, 8)), ("x", circle(12, 12, 4))],
    "radio_on": [("s", circle(12, 12, 8.6)), ("f", circle(12, 12, 4.6))],
})

# nom → (Lucide fayl, rejim). Rejim: "o" — kontur; "fill" — birinchi element
# to'ldiriladi, qolganlari ichidan kesib olinadi (Material'ning to'liq
# variantlari: yulduz baho, belgilangan holat va h.k.).
LUCIDE = {
    "phone": ("phone", "o"), "close": ("x", "o"), "check": ("check", "o"),
    "chevron_right": ("chevron-right", "o"), "chevron_down": ("chevron-down", "o"),
    "arrow_left": ("arrow-left", "o"), "arrow_right": ("arrow-right", "o"),
    "arrow_up_right": ("arrow-up-right", "o"),
    "check_circle": ("circle-check", "o"), "check_circle_fill": ("circle-check", "fill"),
    "x_circle": ("circle-x", "o"), "x_circle_fill": ("circle-x", "fill"),
    "alert_circle": ("circle-alert", "o"), "alert_circle_fill": ("circle-alert", "fill"),
    "info": ("info", "o"), "info_fill": ("info", "fill"),
    "help": ("circle-help", "o"), "alert": ("triangle-alert", "o"),
    "plus": ("plus", "o"), "minus": ("minus", "o"),
    "plus_circle": ("circle-plus", "o"), "minus_circle": ("circle-minus", "o"),
    "clock": ("clock", "o"), "timer": ("timer", "o"), "hourglass": ("hourglass", "o"),
    "history": ("history", "o"), "calendar": ("calendar", "o"), "calendar_x": ("calendar-x", "o"),
    "sos": ("siren", "o"), "cash": ("banknote", "o"), "card": ("credit-card", "o"),
    "card_plus": ("credit-card-plus", "o"), "cards": ("wallet-cards", "o"),
    "receipt": ("receipt-text", "o"), "ticket": ("ticket", "o"), "tag": ("tag", "o"),
    "locate": ("locate-fixed", "o"), "navigation": ("navigation", "fill"),
    "route": ("route", "o"), "signpost": ("signpost", "o"), "map": ("map", "o"),
    "map_pinned": ("map-pinned", "o"), "pin_check": ("map-pin-check", "o"),
    "pin_plus": ("map-pin-plus", "o"), "pin_pen": ("map-pin-pen", "o"),
    "pin_off": ("map-pin-off", "o"), "compass": ("compass", "o"), "globe": ("globe", "o"),
    "flag": ("flag", "o"), "flag_fill": ("flag", "fill"),
    "support": ("headset", "o"), "chat": ("message-circle", "o"),
    "chat_fill": ("message-circle", "fill"), "chats": ("messages-square", "o"),
    "sms": ("message-square-text", "o"), "send": ("send", "o"), "megaphone": ("megaphone", "o"),
    "bell_outline": ("bell", "o"), "share": ("share", "o"), "copy": ("copy", "o"),
    "search_x": ("search-x", "o"), "camera": ("camera", "o"), "image": ("image", "o"),
    "images": ("images", "o"), "image_plus": ("image-plus", "o"), "scan": ("scan", "o"),
    "scan_face": ("scan-face", "o"),
    "star": ("star", "o"), "star_fill": ("star", "fill"),
    "swap_vert": ("arrow-up-down", "o"), "swap_horiz": ("arrow-left-right", "o"),
    "box": ("package", "o"), "box_return": ("package-x", "o"), "truck": ("truck", "o"),
    "van": ("van", "o"), "bike": ("bike", "o"), "moto": ("motorbike", "o"),
    "scooter": ("scooter", "o"), "car": ("car", "o"), "car_front": ("car-front", "o"),
    "walk": ("footprints", "o"), "luggage": ("luggage", "o"), "seat": ("armchair", "o"),
    "baby": ("baby", "o"), "cloud_off": ("cloud-off", "o"), "ban": ("ban", "o"),
    "lock": ("lock", "o"), "lock_keyhole": ("lock-keyhole", "o"), "key": ("key", "o"),
    "badge_check": ("badge-check", "o"), "shield_check": ("shield-check", "o"),
    "id_card": ("id-card", "o"), "gavel": ("gavel", "o"),
    "trending_up": ("trending-up", "o"), "gauge": ("gauge", "o"),
    "refresh": ("rotate-cw", "o"), "replay": ("rotate-ccw", "o"),
    "briefcase": ("briefcase", "o"), "building": ("building", "o"), "landmark": ("landmark", "o"),
    "door": ("door-closed", "o"), "sliders": ("sliders-horizontal", "o"),
    "download": ("download", "o"), "upload": ("upload", "o"), "file_up": ("file-up", "o"),
    "file_text": ("file-text", "o"), "clipboard_check": ("clipboard-check", "o"),
    "menu": ("menu", "o"), "more": ("ellipsis", "o"), "logout": ("log-out", "o"),
    "settings": ("settings", "o"), "pencil": ("pencil", "o"), "grid": ("layout-grid", "o"),
    "layers": ("layers", "o"), "users": ("users", "o"), "user_plus": ("user-plus", "o"),
    "award": ("award", "o"), "trophy": ("trophy", "o"), "hand_heart": ("hand-heart", "o"),
    "zap": ("zap", "o"), "flame": ("flame", "o"), "snowflake": ("snowflake", "o"),
    "droplet": ("droplet", "o"), "flower": ("flower-2", "o"), "sprout": ("sprout", "o"),
    "wheat": ("wheat", "o"), "egg": ("egg", "o"), "cake": ("cake", "o"),
    "coffee": ("coffee", "o"), "cup_soda": ("cup-soda", "o"), "soup": ("soup", "o"),
    "hamburger": ("hamburger", "o"), "paw": ("paw-print", "o"),
    "soap": ("soap-dispenser-droplet", "o"), "sparkles": ("sparkles", "o"),
    "basket": ("shopping-basket", "o"), "cart": ("shopping-cart", "o"),
    "bookmark_plus": ("bookmark-plus", "o"), "weight": ("weight", "o"), "tv": ("tv", "o"),
    "play": ("play", "fill"), "pin_code": ("rectangle-ellipsis", "o"),
    "gift": ("gift", "o"), "food_menu": ("book-open-text", "o"),
}


def _num(el, k, default=0.0):
    v = el.get(k)
    return float(v) if v is not None else default


def lucide_elements(fname):
    """Lucide SVG → path `d` qatorlari ro'yxati (element tartibida)."""
    root = ET.parse(LUCIDE_DIR / f"{fname}.svg").getroot()
    out = []
    for el in root.iter():
        tag = el.tag.split("}")[-1]
        if tag == "path":
            out.append(("path", el.get("d")))
        elif tag == "circle":
            out.append(("circle", circle(_num(el, "cx"), _num(el, "cy"), _num(el, "r")),
                        _num(el, "r")))
        elif tag == "ellipse":
            cx, cy, rx, ry = (_num(el, k) for k in ("cx", "cy", "rx", "ry"))
            out.append(("path", f"M{cx - rx} {cy} a{rx} {ry} 0 1 0 {2 * rx} 0 "
                                f"a{rx} {ry} 0 1 0 {-2 * rx} 0 Z"))
        elif tag == "rect":
            x, y, w, h = (_num(el, k) for k in ("x", "y", "width", "height"))
            r = min(_num(el, "rx", _num(el, "ry")), w / 2, h / 2)
            out.append(("path", rrect(x, y, w, h, r) if r > 0 else
                        f"M{x} {y} H{x + w} V{y + h} H{x} Z"))
        elif tag == "line":
            out.append(("path", f"M{el.get('x1')} {el.get('y1')} L{el.get('x2')} {el.get('y2')}"))
        elif tag in ("polyline", "polygon"):
            pts = el.get("points").replace(",", " ").split()
            pairs = [f"{pts[i]} {pts[i + 1]}" for i in range(0, len(pts), 2)]
            d = "M" + " L".join(pairs) + (" Z" if tag == "polygon" else "")
            out.append(("path", d))
    return out


def lucide_ops(fname, mode):
    els = lucide_elements(fname)
    if mode == "o":
        return [("s", e[1]) for e in els]
    first, rest = els[0], els[1:]
    ops = [("f", first[1]), ("s", first[1])]
    for e in rest:
        if e[0] == "circle":
            # Ichki doira (pin teshigi) — to'liq kesiladi.
            ops.append(("x", circle_from(e)))
        else:
            ops.append(("xs", e[1], W))
    return ops


def circle_from(e):
    d = e[1]
    # circle() qatoridan markaz va radiusni qayta tiklamaslik uchun shu yerda
    # yana chizamiz: "M{cx-r} {cy} ..." → cx, cy.
    head = d[1:].split(" a")[0].split()
    r = e[2]
    cx, cy = float(head[0]) + r, float(head[1])
    return circle(cx, cy, r + W / 2)


def _svg_to_path(d):
    p = pathops.Path()
    parse_path(d, p.getPen())
    return p


def _stroke(d, w):
    p = _svg_to_path(d)
    p.stroke(w, pathops.LineCap.ROUND_CAP, pathops.LineJoin.ROUND_JOIN, 4)
    # Yumaloq uchlar skia'da "conic" bo'lib chiqadi — boolean amallar va
    # TrueType ularni bilmaydi.
    p.convertConicsToQuads()
    return p


def build_glyph_path(ops):
    acc = pathops.Path()
    for op in ops:
        kind, d = op[0], op[1]
        if kind == "s":
            acc = pathops.op(acc, _stroke(d, W), pathops.PathOp.UNION)
        elif kind == "f":
            acc = pathops.op(acc, _svg_to_path(d), pathops.PathOp.UNION)
        elif kind == "x":
            acc = pathops.op(acc, _svg_to_path(d), pathops.PathOp.DIFFERENCE)
        elif kind == "xs":
            acc = pathops.op(acc, _stroke(d, op[2]), pathops.PathOp.DIFFERENCE)
        else:
            raise ValueError(kind)
    acc.simplify()
    return acc


def main():
    for name, (fname, mode) in LUCIDE.items():
        assert name not in ICONS, name
        ICONS[name] = lucide_ops(fname, mode)
    names = list(ICONS)
    glyph_order = [".notdef"] + names
    cmap, glyphs, metrics = {}, {}, {}

    glyphs[".notdef"] = TTGlyphPen(None).glyph()
    metrics[".notdef"] = (UPM, 0)
    for i, name in enumerate(names):
        cmap[0xE000 + i] = name
        path = build_glyph_path(ICONS[name])
        tt = TTGlyphPen(None)
        # SVG: y pastga; shrift: y yuqoriga, asos chizig'i 0, balandlik UPM.
        path.draw(TransformPen(Cu2QuPen(tt, max_err=1.0, reverse_direction=True),
                               (K, 0, 0, -K, 0, UPM)))
        glyphs[name] = tt.glyph()
        metrics[name] = (UPM, 0)

    fb = FontBuilder(UPM, isTTF=True)
    fb.setupGlyphOrder(glyph_order)
    fb.setupCharacterMap(cmap)
    fb.setupGlyf(glyphs)
    fb.setupHorizontalMetrics(metrics)
    fb.setupHorizontalHeader(ascent=UPM, descent=0)
    fb.setupNameTable({"familyName": "AppIcons", "styleName": "Regular"})
    fb.setupOS2(sTypoAscender=UPM, sTypoDescender=0, usWinAscent=UPM, usWinDescent=0)
    fb.setupPost()
    FONT_OUT.parent.mkdir(parents=True, exist_ok=True)
    fb.save(str(FONT_OUT))

    def camel(n):
        a, *b = n.split("_")
        return a + "".join(x.title() for x in b)

    lines = [
        "// GENERATED — tool/generate_app_icons.py. QO'LDA TAHRIRLAMANG.",
        "//",
        "// Angren Taxi ikonka to'plami: 24 setka, 1.9 chiziq, yumaloq uchlar.",
        "// `Icons.*` o'rniga to'g'ridan-to'g'ri ishlatiladi (IconData).",
        "import 'package:flutter/widgets.dart';",
        "",
        "abstract final class AppIcons {",
        "  static const String _family = 'AppIcons';",
        "",
    ]
    for i, name in enumerate(names):
        lines.append(f"  static const IconData {camel(name)} =")
        lines.append(f"      IconData(0x{0xE000 + i:X}, fontFamily: _family);")
    lines += [
        "",
        "  /// Barcha ikonkalar — galereya/test uchun.",
        "  static const Map<String, IconData> all = <String, IconData>{",
        *[f"    '{camel(n)}': {camel(n)}," for n in names],
        "  };",
        "}",
        "",
    ]
    DART_OUT.write_text("\n".join(lines), encoding="utf-8")
    print(f"{len(names)} ikonka → {FONT_OUT.relative_to(ROOT)}, {DART_OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
