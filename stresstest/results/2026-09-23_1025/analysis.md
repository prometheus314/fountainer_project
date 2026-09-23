# Auswertung results/2026-09-23_1025

Datensaetze: 31300  (Pi-Uhr-Offset 1015108 ms per SSH; Nachkalibrierung ueber 1 Relais-Flanken: Korrektur [11183] ms, Drift +0 ms/min)

## Operationen je Protokolldatei

| Datei | Pfad | Reads ok | Read-Latenz | Writes ok | Fehler | Fehlerarten |
|---|---|---|---|---|---|---|
| can_p3.jsonl | can | 5478 | min 1 / avg 1 / p95 1 / max 3 ms | 0 | 0 |  |
| can_p4.jsonl | can | 19914 | min 1 / avg 1 / p95 2 / max 15 ms | 0 | 0 |  |
| can_p5.jsonl | can | 5056 | min 1 / avg 1 / p95 2 / max 32 ms | 0 | 0 |  |
| cpp_p2.jsonl | cpp | 50 | min 15 / avg 21 / p95 26 / max 95 ms | 0 | 0 |  |
| cpp_p4.jsonl | cpp | 200 | min 15 / avg 25 / p95 40 / max 261 ms | 0 | 0 |  |
| cpp_p5.jsonl | cpp | 0 | - | 0 | 0 |  |
| web_p1.jsonl | web | 70 | min 18 / avg 118 / p95 65 / max 4386 ms | 3 | 2 | /api/dp_read: HTTP 504 timeout (no response); /api/dp_write: HTTP 504 timeout (no response) |
| web_p4.jsonl | web | 323 | min 18 / avg 30 / p95 68 / max 113 ms | 15 | 0 |  |
| web_p5.jsonl | web | 82 | min 19 / avg 31 / p95 68 / max 82 ms | 4 | 0 |  |

## Verbindungs-/Sonderereignisse

- t=1790155583743 cpp_p2.jsonl: conn state=1 cause=
- t=1790155586558 cpp_p2.jsonl: conn state=5 cause=
- t=1790155586670 cpp_p2.jsonl: conn state=6 cause=
- t=1790155601785 cpp_p2.jsonl: conn state=0 cause=
- t=1790155619877 cpp_p4.jsonl: conn state=1 cause=
- t=1790155622839 cpp_p4.jsonl: conn state=5 cause=
- t=1790155622949 cpp_p4.jsonl: conn state=6 cause=
- t=1790155633373 can_p4.jsonl: emcy code=65283
- t=1790155683169 cpp_p4.jsonl: conn state=0 cause=
- t=1790155692508 cpp_p5.jsonl: churn i=0 ok=True ms=3926 error=
- t=1790155696886 cpp_p5.jsonl: churn i=1 ok=True ms=3878 error=
- t=1790155701213 cpp_p5.jsonl: churn i=2 ok=True ms=3827 error=

## Ausgang (Fon_Relay_Output): Sichtbarkeit je Pfad nach jedem Schaltvorgang

| t (ms) | ausgeloest von | Aktion | Status | Web sieht nach | C++ sieht nach | CAN sieht nach |
|---|---|---|---|---|---|---|
| 1790155624004 | web | On |  | >60 s | - | >60 s |
| 1790155633374 | cpp | off | applied | 0.6 s | 0.1 s | 0.0 s |
| 1790155650003 | can | on | applied | - | - | >60 s |

## Geraet

- System_Uptime (web): 1865 s -> 2000 s, KEIN Reboot
- System_Uptime (cpp): 1891 s -> 1985 s, KEIN Reboot
- System_Uptime (can): 1905 s -> 2005 s, KEIN Reboot
- System_Min_Memory_Free: erster Wert 38432, Minimum 31120, letzter 31120 B
- System_Largest_Free_Block: erster Wert 31744, Minimum 31744, letzter 31744 B

## Zusammenfassungen der Werkzeuge

- `p1_web.summary.json`: `{"path": "web", "seconds": 15.0, "counts": {"read": 70, "write": 3, "devices": 12, "toggle": 0}, "errors": 2, "error_kinds": ["/api/dp_read: HTTP 504 timeout (no response)", "/api/dp_write: HTTP 504 timeout (no response)"], "latency": {"read": {"min_ms": 18, "avg_ms": 118, "p95_ms": 65, "max_ms": 4386}, "write": {"min_ms": 45, "avg_ms": 51, "p95_ms": 47, "max_ms": 62}, "devices": {"min_ms": 16, "a`
- `p2_cpp.summary.json`: `{"path":"cpp","seconds":15,"reads":50,"reads_per_s":3.33,"writes":2,"errors":0,"disconnects":0,"reconnects":0,"read_latency":{"min_ms":15.1,"avg_ms":21.2,"p95_ms":25.5,"max_ms":94.8},"write_latency":{"min_ms":82.7,"avg_ms":83.3,"p95_ms":82.7,"max_ms":83.8}}`
- `p3_can.summary.json`: `{"path":"can","seconds":15,"reads":12782,"reads_per_s":852.1,"writes":2,"errors":0,"pdo_frames":15,"emcy":0,"read_latency":{"min_ms":1.09,"avg_ms":1.16,"p95_ms":1.21,"max_ms":4.65},"write_latency":{"min_ms":26.79,"avg_ms":27.01,"p95_ms":26.79,"max_ms":27.24},"tx":12785,"rx":12829}`
- `p4_can.summary.json`: `{"path":"can","seconds":60,"reads":46464,"reads_per_s":774.4,"writes":11,"errors":0,"pdo_frames":61,"emcy":1,"read_latency":{"min_ms":1.08,"avg_ms":1.27,"p95_ms":1.59,"max_ms":18.29},"write_latency":{"min_ms":26.03,"avg_ms":28.20,"p95_ms":30.53,"max_ms":34.96},"tx":46477,"rx":46657}`
- `p4_cpp.summary.json`: `{"path":"cpp","seconds":60,"reads":200,"reads_per_s":3.33,"writes":11,"errors":0,"disconnects":0,"reconnects":0,"read_latency":{"min_ms":15.5,"avg_ms":25.3,"p95_ms":40.4,"max_ms":260.9},"write_latency":{"min_ms":88.2,"avg_ms":100.5,"p95_ms":116.1,"max_ms":123.9}}`
- `p4_web.summary.json`: `{"path": "web", "seconds": 60.0, "counts": {"read": 323, "write": 15, "devices": 57, "toggle": 1}, "errors": 0, "error_kinds": [], "latency": {"read": {"min_ms": 18, "avg_ms": 30, "p95_ms": 68, "max_ms": 113}, "write": {"min_ms": 48, "avg_ms": 57, "p95_ms": 66, "max_ms": 93}, "devices": {"min_ms": 15, "avg_ms": 47, "p95_ms": 55, "max_ms": 84}, "toggle": {"min_ms": 112, "avg_ms": 112, "p95_ms": 112`
- `p5_can.summary.json`: `{"path":"can","seconds":15,"reads":11796,"reads_per_s":786.4,"writes":3,"errors":0,"pdo_frames":15,"emcy":0,"read_latency":{"min_ms":1.10,"avg_ms":1.26,"p95_ms":1.55,"max_ms":32.41},"write_latency":{"min_ms":25.92,"avg_ms":26.09,"p95_ms":26.04,"max_ms":26.31},"tx":11800,"rx":11845}`
- `p5_cpp.summary.json`: `{"path":"cpp","mode":"churn","n":3,"ok":3,"failed":0,"cycle":{"min_ms":3826.5,"avg_ms":3876.8,"p95_ms":3877.5,"max_ms":3926.5}}`
- `p5_web.summary.json`: `{"path": "web", "seconds": 15.0, "counts": {"read": 82, "write": 4, "devices": 15, "toggle": 0}, "errors": 0, "error_kinds": [], "latency": {"read": {"min_ms": 19, "avg_ms": 31, "p95_ms": 68, "max_ms": 82}, "write": {"min_ms": 54, "avg_ms": 64, "p95_ms": 60, "max_ms": 85}, "devices": {"min_ms": 17, "avg_ms": 45, "p95_ms": 56, "max_ms": 57}}}`
