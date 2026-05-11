#!/usr/bin/env python3
"""
Сборка route → ordered stops mapping для приложения Yoldayım.

Источники (всё публичное, без ключа):
1. Metro İstanbul API → metro/tram/funicular (18 линий, упорядоченные станции)
2. İETT live GTFS (data.ibb.gov.tr) → автобусы — настоящие коды "34BZ", "10A"...

Запуск:
    python3 scripts/build_route_stops.py
"""

import csv
import io
import json
import sys
import urllib.request
import zipfile
from collections import defaultdict
from pathlib import Path
from typing import Optional

# CSV reader иногда падает на больших полях — ослабляем лимит
csv.field_size_limit(sys.maxsize)

PROJECT_ROOT = Path(__file__).parent.parent
OUT_DIR = PROJECT_ROOT / "assets" / "data"
OUT_DIR.mkdir(parents=True, exist_ok=True)

METRO_API = "https://api.ibb.gov.tr/MetroIstanbul/api/MetroMobile/V2"

# İETT live GTFS — настоящие route_short_name ("1", "34BZ", ...)
# Semicolon-delimited, BOM + double-mojibake UTF-8, координаты с точками-разделителями.
IETT_GTFS_BASE = "https://data.ibb.gov.tr/dataset/8540e256-6df5-4719-85bc-e64e91508ede/resource"
IETT_FILES = {
    "routes": "46dbe388-c8c2-45c4-ac72-c06953de56a2",
    "stops": "2299bc82-983b-4bdf-8520-5cef8c555e29",
    "trips": "7ff49bdd-b0d2-4a6e-9392-b598f77f5070",
    # stop_times.csv обрезан сервером на 1M строк (Excel limit).
    # Используем zip версию — там полные ~3M строк.
}
IETT_STOP_TIMES_ZIP = (
    "https://data.ibb.gov.tr/dataset/8540e256-6df5-4719-85bc-e64e91508ede"
    "/resource/80401c1c-c240-4a32-8f40-ef697100a681/download/stop_times.zip"
)


def http_get(url: str) -> bytes:
    print(f"  GET {url}", file=sys.stderr)
    req = urllib.request.Request(url, headers={"User-Agent": "yoldayim/1.0"})
    with urllib.request.urlopen(req, timeout=180) as r:
        return r.read()


def http_get_json(url: str) -> dict:
    return json.loads(http_get(url).decode("utf-8"))


def fix_mojibake(s: str) -> str:
    """
    İETT текст приходит как UTF-8 байты содержащие mojibake.
    Пример: 'KADIKÖY' → 'KADIKÃ–Y' (декодируется как cp1252→utf-8 цепочкой).
    Лечится: encode('cp1252', strict) → decode('utf-8', strict).
    """
    if not s:
        return s
    try:
        return s.encode("cp1252", errors="strict").decode("utf-8", errors="strict")
    except (UnicodeEncodeError, UnicodeDecodeError):
        return s


def parse_iett_coord(s: str) -> Optional[float]:
    """
    İETT координаты в Turkish-формате с точками-разделителями:
        '410.191.700.005.564' → 41.01917000055640
        '286.843.529.999.755' → 28.6843529999755
    Логика: убираем все точки/запятые, ставим точку после 2-й цифры.
    """
    if not s:
        return None
    s = s.strip()
    # Может быть уже нормальный float
    if s.count(".") <= 1 and "," not in s:
        try:
            v = float(s)
            if v != 0:
                return v
        except ValueError:
            pass
    digits = s.replace(".", "").replace(",", "")
    if len(digits) < 2:
        return None
    try:
        return float(digits[:2] + "." + digits[2:])
    except ValueError:
        return None


def read_iett_csv(data: bytes) -> list:
    """
    İETT GTFS — encoding utf-8-sig (с BOM иногда), разделитель ; или ,
    (zipped версия stop_times использует ',', regular CSV — ';').
    Автодетект delimiter по первой строке.
    """
    text = data.decode("utf-8-sig", errors="replace")
    # Считаем символы в первой строке для определения разделителя
    first_line = text.split("\n", 1)[0]
    delim = ";" if first_line.count(";") > first_line.count(",") else ","
    reader = csv.DictReader(io.StringIO(text), delimiter=delim)
    rows = []
    for row in reader:
        rows.append({k: fix_mojibake(v) if isinstance(v, str) else v for k, v in row.items()})
    return rows


# ============================================================
# Часть 1: Metro İstanbul (metro / tram / funicular)
# ============================================================
def fetch_metro() -> dict:
    print("== Fetching Metro İstanbul API ==", file=sys.stderr)
    lines = http_get_json(f"{METRO_API}/GetLines")["Data"]
    stations = http_get_json(f"{METRO_API}/GetStations")["Data"]

    line_code_by_id = {}
    for ln in lines:
        line_id = ln.get("Id")
        code = ln.get("LineName") or ln.get("Name")
        if line_id is not None and code:
            line_code_by_id[line_id] = code.strip()

    by_line = defaultdict(list)
    for st in stations:
        line_id = st.get("LineId")
        if line_id not in line_code_by_id:
            continue
        by_line[line_id].append({
            "order": st.get("Order", 0),
            "name": (st.get("Name") or "").strip(),
            "lat": st.get("Latitude"),
            "lon": st.get("Longitude"),
        })

    result = {}
    for line_id, sts in by_line.items():
        code = line_code_by_id[line_id]
        sts.sort(key=lambda s: s["order"])
        clean = []
        for s in sts:
            if not s["name"]:
                continue
            lat = s["lat"] if s["lat"] is not None else 0.0
            lon = s["lon"] if s["lon"] is not None else 0.0
            clean.append({"name": s["name"], "lat": lat, "lon": lon})
        if clean:
            result[code] = clean

    print(f"  Metro lines: {len(result)} ({', '.join(sorted(result))})", file=sys.stderr)
    return result


# ============================================================
# Часть 2: İETT live GTFS (автобусы с реальными кодами)
# ============================================================
def fetch_iett() -> dict:
    print("== Fetching İETT live GTFS ==", file=sys.stderr)
    files = {}
    for name, rid in IETT_FILES.items():
        url = f"{IETT_GTFS_BASE}/{rid}/download/{name}.csv"
        files[name] = read_iett_csv(http_get(url))
        print(f"  {name}: {len(files[name])} rows", file=sys.stderr)

    # stop_times — из zip (полная версия, не обрезанная)
    print("  stop_times.zip (~22MB, разжимается в ~150MB)...", file=sys.stderr)
    zip_bytes = http_get(IETT_STOP_TIMES_ZIP)
    with zipfile.ZipFile(io.BytesIO(zip_bytes)) as z:
        # Внутри один файл — stop_times.txt
        member = z.namelist()[0]
        with z.open(member) as f:
            raw = f.read()
    files["stop_times"] = read_iett_csv(raw)
    print(f"  stop_times: {len(files['stop_times'])} rows (полные данные)", file=sys.stderr)

    # route_id -> route_short_name ("1", "10A", "34BZ"...)
    route_code = {}
    for r in files["routes"]:
        rid = r.get("route_id")
        short = (r.get("route_short_name") or "").strip()
        if rid and short:
            route_code[rid] = short

    # stop_id -> {name, lat, lon}
    stops_meta = {}
    bad_coords = 0
    for s in files["stops"]:
        sid = s.get("stop_id")
        if not sid:
            continue
        lat = parse_iett_coord(s.get("stop_lat") or "")
        lon = parse_iett_coord(s.get("stop_lon") or "")
        if lat is None or lon is None:
            bad_coords += 1
            continue
        # Sanity check: İstanbul lat ~40-42, lon ~27-30
        if not (39 < lat < 43 and 26 < lon < 32):
            bad_coords += 1
            continue
        stops_meta[sid] = {
            "name": (s.get("stop_name") or "").strip(),
            "lat": lat,
            "lon": lon,
        }
    print(f"  stops_meta: {len(stops_meta)} (skipped {bad_coords} bad coords)", file=sys.stderr)

    # trip_id -> route_id
    trip_route = {}
    for t in files["trips"]:
        tid = t.get("trip_id")
        rid = t.get("route_id")
        if tid and rid:
            trip_route[tid] = rid

    # trip_id -> [(seq, stop_id)]
    trip_stops = defaultdict(list)
    for st in files["stop_times"]:
        tid = st.get("trip_id")
        sid = st.get("stop_id")
        seq = st.get("stop_sequence")
        if not (tid and sid and seq):
            continue
        try:
            trip_stops[tid].append((int(seq), sid))
        except ValueError:
            continue
    print(f"  trip_stops: {len(trip_stops)}", file=sys.stderr)

    # Для каждого route_id (вариант маршрута) находим самый длинный trip
    # Потом группируем по route_short_name и берём вариант с наибольшим числом остановок.
    best_trip = {}  # route_id -> trip_id
    for tid, stops in trip_stops.items():
        rid = trip_route.get(tid)
        if not rid:
            continue
        if rid not in best_trip or len(stops) > len(trip_stops[best_trip[rid]]):
            best_trip[rid] = tid

    # Группируем по route_short_name, выбираем САМЫЙ ДЛИННЫЙ вариант
    result = {}
    for rid, tid in best_trip.items():
        code = route_code.get(rid)
        if not code:
            continue
        stops_sorted = sorted(trip_stops[tid], key=lambda x: x[0])
        ordered = []
        for _, sid in stops_sorted:
            meta = stops_meta.get(sid)
            if meta and meta["name"]:
                ordered.append(meta)
        if not ordered:
            continue
        if code in result and len(result[code]) >= len(ordered):
            continue
        result[code] = ordered

    print(f"  İETT routes (unique codes): {len(result)}", file=sys.stderr)
    return result


# ============================================================
# Main
# ============================================================
def main():
    metro = fetch_metro()
    iett = fetch_iett()

    # İETT даёт автобусы с кодами '1', '10A'... Metro даёт M4, T1, F1...
    # Объединяем (коды не пересекаются, кроме F2/M5 которые есть в обоих —
    # Metro версия точнее)
    combined = {**iett, **metro}

    out_file = OUT_DIR / "route_stops.json"
    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(combined, f, ensure_ascii=False, separators=(",", ":"))

    size_mb = out_file.stat().st_size / 1024 / 1024
    total_stops = sum(len(v) for v in combined.values())
    print(
        f"\n✓ Saved {len(combined)} routes ({total_stops} stops) → {out_file} ({size_mb:.2f} MB)",
        file=sys.stderr,
    )


if __name__ == "__main__":
    main()
