#!/usr/bin/env python3
"""Angren manzil qidiruvi uchun joylar ro'yxatini OpenStreetMap'dan quradi.

Natija: backend/src/modules/routing/places/angren-places.data.ts
(backend kodiga kiradi — alohida asset nusxalash shart emas).

Ishlatish:
    python3 scripts/build-places.py            # Overpass'dan yuklaydi
    python3 scripts/build-places.py raw.json   # oldin yuklangan javobdan

Ma'lumot: © OpenStreetMap hissadorlari, ODbL.
"""
import json
import math
import os
import sys
import time
import urllib.parse
import urllib.request

BBOX = "40.95,70.02,41.09,70.32"  # Angren, Obliq, Qo'l atrofi
OUT = os.path.join(
    os.path.dirname(os.path.abspath(__file__)),
    "..", "backend", "src", "modules", "routing", "places", "angren-places.data.ts",
)

QUERY = f"""[out:json][timeout:120];
(
  nwr["name"]["amenity"]({BBOX});
  nwr["name"]["shop"]({BBOX});
  nwr["name"]["place"]({BBOX});
  nwr["name"]["tourism"]({BBOX});
  nwr["name"]["leisure"]({BBOX});
  nwr["name"]["office"]({BBOX});
  nwr["name"]["healthcare"]({BBOX});
  nwr["name"]["railway"="station"]({BBOX});
  nwr["name"]["building"]({BBOX});
  nwr["name"]["landuse"~"residential|cemetery|retail|commercial"]({BBOX});
  nwr["name"]["historic"]({BBOX});
  way["name"]["highway"]({BBOX});
);
out center tags;"""

MIRRORS = [
    "https://overpass-api.de/api/interpreter",
    "https://overpass.private.coffee/api/interpreter",
    "https://maps.mail.ru/osm/tools/overpass/api/interpreter",
]

# OSM teglaridan bitta qisqa tur kodi. Tartib muhim: birinchi mos kelgani.
KIND_RULES = [
    ("amenity", {"marketplace"}, "market"),
    ("amenity", {"pharmacy"}, "pharmacy"),
    ("healthcare", {"pharmacy"}, "pharmacy"),
    ("amenity", {"hospital", "clinic", "doctors", "dentist"}, "health"),
    ("healthcare", None, "health"),
    ("amenity", {"school"}, "school"),
    ("amenity", {"kindergarten"}, "kindergarten"),
    ("amenity", {"college", "university"}, "college"),
    ("amenity", {"bank", "atm", "bureau_de_change"}, "bank"),
    ("amenity", {"fuel"}, "fuel"),
    ("amenity", {"bus_station"}, "station"),
    ("railway", {"station"}, "station"),
    ("amenity", {"police"}, "police"),
    ("amenity", {"place_of_worship"}, "worship"),
    ("amenity", {"restaurant", "cafe", "fast_food", "bar", "food_court"}, "food"),
    ("amenity", {"post_office"}, "post"),
    ("tourism", {"hotel", "motel", "guest_house", "hostel"}, "hotel"),
    ("shop", {"supermarket", "convenience", "mall", "department_store", "greengrocer"}, "shop"),
    ("shop", None, "store"),
    ("place", {"city", "town", "village", "hamlet", "suburb", "neighbourhood", "quarter", "locality"}, "area"),
    ("landuse", {"residential"}, "area"),
    ("landuse", {"cemetery"}, "cemetery"),
    ("highway", None, "street"),
    ("office", {"government"}, "government"),
    ("leisure", None, "leisure"),
    ("amenity", None, "place"),
    ("office", None, "place"),
    ("tourism", None, "place"),
    ("historic", None, "place"),
    ("building", None, "place"),
    ("landuse", None, "place"),
]

# Yo'l raqamlari (A373) manzil emas.
SKIP_STREET = {"A373", 'A373 "Камчик"'}


def kind_of(tags):
    for key, values, kind in KIND_RULES:
        if key in tags and (values is None or tags[key] in values):
            return kind
    return None


def fetch():
    data = urllib.parse.urlencode({"data": QUERY}).encode()
    for attempt in range(6):
        for url in MIRRORS:
            req = urllib.request.Request(url, data=data, headers={"User-Agent": "angren-taxi-gazetteer/1.0"})
            try:
                with urllib.request.urlopen(req, timeout=180) as r:
                    body = r.read()
                if body.lstrip().startswith(b"{"):
                    return json.loads(body)
            except Exception as e:  # noqa: BLE001
                print(f"  {url}: {e}", file=sys.stderr)
        time.sleep(20 * (attempt + 1))
    sys.exit("Overpass javob bermadi")


def point(el):
    if "center" in el:
        return el["center"]["lat"], el["center"]["lon"]
    return el.get("lat"), el.get("lon")


def main():
    raw = json.load(open(sys.argv[1])) if len(sys.argv) > 1 else fetch()
    places = []
    streets = {}
    for el in raw["elements"]:
        tags = el.get("tags", {})
        name = (tags.get("name:uz") or tags.get("name") or "").strip()
        lat, lng = point(el)
        if not name or lat is None:
            continue
        kind = kind_of(tags)
        if kind is None:
            continue
        if kind == "street":
            if name in SKIP_STREET:
                continue
            streets.setdefault(name, []).append((lat, lng))
            continue
        alt = {tags.get(k, "").strip() for k in ("name", "name:ru", "name:en", "old_name", "alt_name", "official_name")}
        alt.discard("")
        alt.discard(name)
        street = tags.get("addr:street", "")
        house = tags.get("addr:housenumber", "")
        places.append({
            "n": name,
            "a": sorted(alt),
            "k": kind,
            "s": f"{street} {house}".strip(),
            "lat": round(lat, 6),
            "lng": round(lng, 6),
        })
    # Bitta ko'cha OSM'da ko'p bo'lakdan iborat — bittaga yig'ib, o'rtasiga
    # eng yaqin bo'lakni nuqta qilamiz (o'rtacha nuqta ko'chadan tashqariga
    # tushishi mumkin).
    for name, pts in streets.items():
        clat = sum(p[0] for p in pts) / len(pts)
        clng = sum(p[1] for p in pts) / len(pts)
        best = min(pts, key=lambda p: math.hypot(p[0] - clat, p[1] - clng))
        places.append({"n": name, "a": [], "k": "street", "s": "", "lat": round(best[0], 6), "lng": round(best[1], 6)})

    # Takrorlarni olib tashlash (bir xil nom va tur, 150 m ichida).
    places.sort(key=lambda p: (p["n"], p["k"]))
    unique = []
    for p in places:
        if any(
            q["n"] == p["n"] and q["k"] == p["k"]
            and math.hypot(q["lat"] - p["lat"], (q["lng"] - p["lng"]) * 0.75) < 0.0014
            for q in unique[-5:]
        ):
            continue
        unique.append(p)

    body = json.dumps(unique, ensure_ascii=False, indent=0)
    with open(OUT, "w") as f:
        f.write(
            "// AVTOMATIK YARATILGAN — qo'lda tahrirlamang: scripts/build-places.py\n"
            "// Ma'lumot: © OpenStreetMap hissadorlari, ODbL (https://www.openstreetmap.org/copyright)\n"
            "import type { RawPlace } from './places.types';\n\n"
            f"export const ANGREN_PLACES: RawPlace[] = {body};\n"
        )
    print(f"{len(unique)} ta joy -> {os.path.normpath(OUT)}")


if __name__ == "__main__":
    main()
