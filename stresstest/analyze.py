#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Melowsyne Unipessoal Lda
# Author: Sascha G. Eurich <se@melowsyne.com>
"""analyze.py — wertet die JSONL-Protokolle eines Stresstest-Laufs aus.

    python3 analyze.py <results-dir>

Erwartet im Ordner: web_*.jsonl, cpp_*.jsonl, can_*.jsonl (beliebig viele),
optional pi_offset_ms (Datei mit VM-Uhr minus Pi-Uhr in ms, wird auf can_*
angewendet), *.summary.json (stdout-Zusammenfassungen der Werkzeuge).
Ausgabe: Markdown auf stdout (Zaehler je Pfad, Ausgangs-Latenzen je
Schaltvorgang, Uptime-/Heap-Verlauf).
"""
import glob
import json
import os
import statistics
import sys
from collections import defaultdict


def load(path, offset=0):
    out = []
    with open(path) as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                r = json.loads(line)
            except json.JSONDecodeError:
                continue
            r["t"] = r.get("t", 0) + offset
            r["_file"] = os.path.basename(path)
            out.append(r)
    return out


def st(xs):
    if not xs:
        return "-"
    xs = sorted(xs)
    return f"min {xs[0]:.0f} / avg {statistics.fmean(xs):.0f} / p95 {xs[int(len(xs) * 0.95) - 1]:.0f} / max {xs[-1]:.0f} ms"


def main():
    d = sys.argv[1] if len(sys.argv) > 1 else "."
    offset = 0
    if os.path.exists(os.path.join(d, "pi_offset_ms")):
        offset = int(open(os.path.join(d, "pi_offset_ms")).read().strip() or 0)
    recs = []
    for p in sorted(glob.glob(os.path.join(d, "*.jsonl"))):
        recs += load(p, offset if os.path.basename(p).startswith("can_") else 0)
    recs.sort(key=lambda r: r["t"])
    # Pi-Uhr nachkalibrieren: die TPDO1-Flanke (ereignisgesteuert, < 200 ms nach
    # dem Schalten) muss mit den Web-/C++-Toggles zusammenfallen; der per SSH
    # gemessene Offset ist nur auf ~1 s genau und die VM-Uhr driftet.
    edges = [r for r in recs if r.get("path") == "can" and r.get("op") == "tpdo1"]
    pairs = []                                  # (t_can, diff) je Flanke
    for tg in recs:
        if tg.get("op") != "toggle" or tg.get("path") == "can":
            continue
        want = 1 if tg.get("action", "").lower() == "on" else 0 if tg.get("action", "").lower() == "off" else None
        cands = [e for e in edges if e.get("relay") == want and abs(e["t"] - tg["t"]) < 30000]
        if cands:
            e = min(cands, key=lambda e: abs(e["t"] - tg["t"]))
            pairs.append((e["t"], tg["t"] - e["t"]))
    # Offset UND Drift (die VM-Uhr laeuft ~1 s/min gegen den Pi): lineare
    # Regression ueber alle Flanken, bei nur einer Flanke konstanter Offset.
    a = b = 0.0
    if len(pairs) >= 2:
        xs = [x for x, _ in pairs]; ys = [y for _, y in pairs]
        mx, my = statistics.fmean(xs), statistics.fmean(ys)
        vx = sum((x - mx) ** 2 for x in xs)
        b = sum((x - mx) * (y - my) for x, y in pairs) / vx if vx else 0.0
        a = my - b * mx
    elif pairs:
        a = pairs[0][1]
    for r in recs:
        if r.get("path") == "can":
            r["t"] = int(r["t"] + a + b * r["t"])
    recs.sort(key=lambda r: r["t"])
    print(f"# Auswertung {d}\n")
    print(f"Datensaetze: {len(recs)}  (Pi-Uhr-Offset {offset} ms per SSH; Nachkalibrierung ueber "
          f"{len(pairs)} Relais-Flanken: Korrektur {[round(y) for _, y in pairs]} ms, "
          f"Drift {b * 60000:+.0f} ms/min)\n")

    # ---- Zaehler je Datei/Pfad ---------------------------------------------------------------
    print("## Operationen je Protokolldatei\n")
    print("| Datei | Pfad | Reads ok | Read-Latenz | Writes ok | Fehler | Fehlerarten |")
    print("|---|---|---|---|---|---|---|")
    by_file = defaultdict(list)
    for r in recs:
        by_file[r["_file"]].append(r)
    for f, rs in sorted(by_file.items()):
        reads = [r for r in rs if r.get("op") == "read" and "error" not in r]
        writes = [r for r in rs if r.get("op") == "write" and "error" not in r]
        errs = [r for r in rs if r.get("error") or (r.get("op") == "toggle" and r.get("status") not in (None, "applied"))]
        kinds = sorted({(r.get("error") or r.get("status") or "")[:50] for r in errs})
        print(f"| {f} | {rs[0].get('path')} | {len(reads)} | {st([r['ms'] for r in reads if 'ms' in r])} | "
              f"{len(writes)} | {len(errs)} | {'; '.join(kinds)[:120]} |")

    # ---- Verbindungsereignisse -----------------------------------------------------------------
    conn = [r for r in recs if r.get("op") in ("conn", "churn", "emcy")]
    if conn:
        print("\n## Verbindungs-/Sonderereignisse\n")
        for r in conn[:60]:
            print(f"- t={r['t']} {r['_file']}: {r['op']} " +
                  " ".join(f"{k}={v}" for k, v in r.items() if k not in ("t", "_file", "op", "path")))
        if len(conn) > 60:
            print(f"- ... {len(conn) - 60} weitere")

    # ---- Ausgang: Sichtbarkeits-Latenz je Schaltvorgang -------------------------------------
    toggles = [r for r in recs if r.get("op") == "toggle"]
    if toggles:
        print("\n## Ausgang (Fon_Relay_Output): Sichtbarkeit je Pfad nach jedem Schaltvorgang\n")
        print("| t (ms) | ausgeloest von | Aktion | Status | Web sieht nach | C++ sieht nach | CAN sieht nach |")
        print("|---|---|---|---|---|---|---|")
        observers = {
            "web": [r for r in recs if r.get("path") == "web" and r.get("op") == "read" and "relay" in r],
            "cpp": [r for r in recs if r.get("path") == "cpp" and r.get("op") == "read" and "relay" in r],
            "can": [r for r in recs if r.get("path") == "can" and
                    ((r.get("op") == "tpdo1") or (r.get("op") == "read" and r.get("name") == "Fon_Relay_Output"))],
        }
        for tg in toggles:
            want = 1 if tg.get("action", "").lower() == "on" else 0 if tg.get("action", "").lower() == "off" else None
            cells = []
            for p in ("web", "cpp", "can"):
                seen = "-"
                if want is not None:
                    for r in observers[p]:
                        if r["t"] < tg["t"]:
                            continue
                        val = r.get("relay") if "relay" in r else r.get("value")
                        if val is not None and int(float(val)) == want:
                            seen = f"{(r['t'] - tg['t']) / 1000:.1f} s"
                            break
                        if r["t"] - tg["t"] > 60000:
                            seen = ">60 s"
                            break
                cells.append(seen)
            print(f"| {tg['t']} | {tg.get('path')} | {tg.get('action')} | {tg.get('status', '')[:40]} | " + " | ".join(cells) + " |")

    # ---- Uptime / Heap -----------------------------------------------------------------------------
    # Uptime je Pfad pruefen (die Pfade lesen unterschiedlich frische Werte:
    # dp_read refresht System_*, SDO liest den bis zu 5 s alten Speicherwert).
    print("\n## Geraet\n")
    for p in ("web", "cpp", "can"):
        ups = [(r["t"], r["uptime"]) for r in recs if r.get("path") == p and r.get("uptime") not in (None, -1)]
        ups += [(r["t"], r["value"]) for r in recs if r.get("path") == p and r.get("op") == "read"
                and r.get("name") == "System_Uptime" and "value" in r]
        ups.sort()
        if ups:
            resets = [(a, b) for a, b in zip(ups, ups[1:]) if b[1] < a[1] - 5]
            print(f"- System_Uptime ({p}): {ups[0][1]:.0f} s -> {ups[-1][1]:.0f} s, "
                  f"{'KEIN Reboot' if not resets else f'{len(resets)} REBOOT(S): {resets[:3]}'}")
    mf = [r["min_free"] for r in recs if r.get("min_free") not in (None, -1)]
    lg = [r["largest"] for r in recs if r.get("largest") not in (None, -1)]
    if mf:
        print(f"- System_Min_Memory_Free: erster Wert {mf[0]:.0f}, Minimum {min(mf):.0f}, letzter {mf[-1]:.0f} B")
    if lg:
        print(f"- System_Largest_Free_Block: erster Wert {lg[0]:.0f}, Minimum {min(lg):.0f}, letzter {lg[-1]:.0f} B")

    # ---- Werkzeug-Zusammenfassungen ---------------------------------------------------------------
    sums = sorted(glob.glob(os.path.join(d, "*.summary.json")))
    if sums:
        print("\n## Zusammenfassungen der Werkzeuge\n")
        for p in sums:
            txt = open(p).read().strip()
            for line in txt.splitlines():
                line = line.strip()
                if line.startswith("{"):
                    print(f"- `{os.path.basename(p)}`: `{line[:400]}`")
    return 0


if __name__ == "__main__":
    sys.exit(main())
