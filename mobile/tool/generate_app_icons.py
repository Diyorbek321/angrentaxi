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

Talab: `pip install fonttools skia-pathops` (alohida venv yetarli).
    python3 tool/generate_app_icons.py
"""
import pathlib

import pathops
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.svgLib.path import parse_path

ROOT = pathlib.Path(__file__).resolve().parent.parent
FONT_OUT = ROOT / "assets" / "fonts" / "app_icons.ttf"
DART_OUT = ROOT / "lib" / "core" / "config" / "app_icons.dart"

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
