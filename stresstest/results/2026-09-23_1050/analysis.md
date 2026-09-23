# Auswertung results/2026-09-23_1050

Datensaetze: 134216  (Pi-Uhr-Offset 1043238 ms per SSH; Nachkalibrierung ueber 4 Relais-Flanken: Korrektur [4255, 5130, 6828, 7706] ms, Drift +1170 ms/min)

## Operationen je Protokolldatei

| Datei | Pfad | Reads ok | Read-Latenz | Writes ok | Fehler | Fehlerarten |
|---|---|---|---|---|---|---|
| can_p3.jsonl | can | 21555 | min 1 / avg 1 / p95 1 / max 4 ms | 0 | 0 |  |
| can_p4.jsonl | can | 89100 | min 1 / avg 1 / p95 2 / max 20 ms | 0 | 0 |  |
| can_p5.jsonl | can | 19995 | min 1 / avg 1 / p95 2 / max 18 ms | 0 | 0 |  |
| cpp_p2.jsonl | cpp | 199 | min 14 / avg 18 / p95 23 / max 223 ms | 0 | 0 |  |
| cpp_p4.jsonl | cpp | 873 | min 17 / avg 33 / p95 45 / max 4288 ms | 0 | 0 |  |
| cpp_p5.jsonl | cpp | 0 | - | 0 | 0 |  |
| web_p1.jsonl | web | 265 | min 17 / avg 35 / p95 64 / max 1349 ms | 12 | 5 | /api/dp_read: HTTP 504 timeout (no response); /api/dp_write: HTTP 504 timeout (no response) |
| web_p4.jsonl | web | 1410 | min 18 / avg 38 / p95 70 / max 4442 ms | 63 | 0 |  |
| web_p5.jsonl | web | 322 | min 18 / avg 30 / p95 68 / max 111 ms | 15 | 0 |  |

## Verbindungs-/Sonderereignisse

- t=1790157101108 cpp_p2.jsonl: conn state=1 cause=
- t=1790157103919 cpp_p2.jsonl: conn state=5 cause=
- t=1790157104024 cpp_p2.jsonl: conn state=6 cause=
- t=1790157164125 cpp_p2.jsonl: conn state=0 cause=
- t=1790157228479 cpp_p4.jsonl: conn state=1 cause=
- t=1790157231483 cpp_p4.jsonl: conn state=5 cause=
- t=1790157231592 cpp_p4.jsonl: conn state=6 cause=
- t=1790157501657 cpp_p4.jsonl: conn state=0 cause=
- t=1790157512297 cpp_p5.jsonl: churn i=0 ok=True ms=3694 error=
- t=1790157516620 cpp_p5.jsonl: churn i=1 ok=True ms=3817 error=
- t=1790157520954 cpp_p5.jsonl: churn i=2 ok=True ms=3833 error=
- t=1790157525288 cpp_p5.jsonl: churn i=3 ok=True ms=3834 error=
- t=1790157529625 cpp_p5.jsonl: churn i=4 ok=True ms=3835 error=
- t=1790157533930 cpp_p5.jsonl: churn i=5 ok=True ms=3803 error=
- t=1790157538295 cpp_p5.jsonl: churn i=6 ok=True ms=3865 error=
- t=1790157542635 cpp_p5.jsonl: churn i=7 ok=True ms=3839 error=
- t=1790157546965 cpp_p5.jsonl: churn i=8 ok=True ms=3815 error=
- t=1790157551294 cpp_p5.jsonl: churn i=9 ok=True ms=3826 error=
- t=1790157555622 cpp_p5.jsonl: churn i=10 ok=True ms=3827 error=
- t=1790157559952 cpp_p5.jsonl: churn i=11 ok=True ms=3829 error=
- t=1790157564277 cpp_p5.jsonl: churn i=12 ok=True ms=3824 error=
- t=1790157568571 cpp_p5.jsonl: churn i=13 ok=True ms=3793 error=
- t=1790157572181 cpp_p5.jsonl: churn i=14 ok=True ms=3091 error=
- t=1790157575758 cpp_p5.jsonl: churn i=15 ok=True ms=3075 error=
- t=1790157579313 cpp_p5.jsonl: churn i=16 ok=True ms=3052 error=
- t=1790157582878 cpp_p5.jsonl: churn i=17 ok=True ms=3063 error=
- t=1790157586447 cpp_p5.jsonl: churn i=18 ok=True ms=3051 error=
- t=1790157590014 cpp_p5.jsonl: churn i=19 ok=True ms=3067 error=

## Ausgang (Fon_Relay_Output): Sichtbarkeit je Pfad nach jedem Schaltvorgang

| t (ms) | ausgeloest von | Aktion | Status | Web sieht nach | C++ sieht nach | CAN sieht nach |
|---|---|---|---|---|---|---|
| 1790157232415 | web | On | applied | 0.9 s | 0.4 s | 0.0 s |
| 1790157276687 | cpp | off | applied | 0.9 s | 0.2 s | 0.0 s |
| 1790157320674 | can | on | applied | 1.1 s | 0.1 s | 0.0 s |
| 1790157367385 | web | Off | applied | 0.5 s | 0.3 s | 0.0 s |
| 1790157411864 | cpp | on | applied | 0.1 s | 0.2 s | 0.0 s |
| 1790157458301 | can | off | applied | 0.9 s | 0.4 s | 0.3 s |

## Geraet

- System_Uptime (web): 105 s -> 620 s, KEIN Reboot
- System_Uptime (cpp): 170 s -> 560 s, KEIN Reboot
- System_Uptime (can): 230 s -> 627 s, KEIN Reboot
- System_Min_Memory_Free: erster Wert 39104, Minimum 31120, letzter 31120 B
- System_Largest_Free_Block: erster Wert 31744, Minimum 29696, letzter 31744 B

## Zusammenfassungen der Werkzeuge

- `p1_web.summary.json`: `{"path": "web", "seconds": 60.0, "counts": {"read": 265, "write": 12, "devices": 52, "toggle": 0}, "errors": 5, "error_kinds": ["/api/dp_read: HTTP 504 timeout (no response)", "/api/dp_write: HTTP 504 timeout (no response)"], "latency": {"read": {"min_ms": 17, "avg_ms": 35, "p95_ms": 64, "max_ms": 1349}, "write": {"min_ms": 46, "avg_ms": 86, "p95_ms": 89, "max_ms": 421}, "devices": {"min_ms": 18, `
- `p2_cpp.summary.json`: `{"path":"cpp","seconds":60,"reads":199,"reads_per_s":3.32,"writes":11,"errors":0,"disconnects":0,"reconnects":0,"read_latency":{"min_ms":14.2,"avg_ms":18.4,"p95_ms":22.7,"max_ms":222.5},"write_latency":{"min_ms":82.0,"avg_ms":88.5,"p95_ms":98.5,"max_ms":110.6}}`
- `p3_can.summary.json`: `{"path":"can","seconds":60,"reads":50295,"reads_per_s":838.2,"writes":11,"errors":0,"pdo_frames":60,"emcy":0,"read_latency":{"min_ms":1.09,"avg_ms":1.18,"p95_ms":1.22,"max_ms":9.93},"write_latency":{"min_ms":26.04,"avg_ms":26.27,"p95_ms":26.70,"max_ms":26.81},"tx":50307,"rx":50483}`
- `p4_can.summary.json`: `{"path":"can","seconds":270,"reads":207896,"reads_per_s":770.0,"writes":53,"errors":0,"pdo_frames":273,"emcy":0,"read_latency":{"min_ms":1.09,"avg_ms":1.28,"p95_ms":1.58,"max_ms":31.20},"write_latency":{"min_ms":26.03,"avg_ms":28.89,"p95_ms":37.03,"max_ms":41.11},"tx":207952,"rx":208863}`
- `p4_cpp.summary.json`: `{"path":"cpp","seconds":270,"reads":873,"reads_per_s":3.23,"writes":52,"errors":0,"disconnects":0,"reconnects":0,"read_latency":{"min_ms":16.6,"avg_ms":33.2,"p95_ms":44.9,"max_ms":4288.3},"write_latency":{"min_ms":82.5,"avg_ms":104.3,"p95_ms":128.5,"max_ms":300.5}}`
- `p4_web.summary.json`: `{"path": "web", "seconds": 270.0, "counts": {"read": 1410, "write": 63, "devices": 250, "toggle": 2}, "errors": 0, "error_kinds": [], "latency": {"read": {"min_ms": 18, "avg_ms": 38, "p95_ms": 70, "max_ms": 4442}, "write": {"min_ms": 46, "avg_ms": 116, "p95_ms": 102, "max_ms": 3102}, "devices": {"min_ms": 16, "avg_ms": 52, "p95_ms": 63, "max_ms": 81}, "toggle": {"min_ms": 22, "avg_ms": 76, "p95_ms`
- `p5_can.summary.json`: `{"path":"can","seconds":60,"reads":46654,"reads_per_s":777.6,"writes":11,"errors":0,"pdo_frames":60,"emcy":0,"read_latency":{"min_ms":1.09,"avg_ms":1.27,"p95_ms":1.56,"max_ms":18.38},"write_latency":{"min_ms":25.91,"avg_ms":26.71,"p95_ms":29.46,"max_ms":29.58},"tx":46666,"rx":46848}`
- `p5_cpp.summary.json`: `{"path":"cpp","mode":"churn","n":20,"ok":20,"failed":0,"cycle":{"min_ms":3050.8,"avg_ms":3591.6,"p95_ms":3838.9,"max_ms":3865.1}}`
- `p5_web.summary.json`: `{"path": "web", "seconds": 60.0, "counts": {"read": 322, "write": 15, "devices": 57, "toggle": 0}, "errors": 0, "error_kinds": [], "latency": {"read": {"min_ms": 18, "avg_ms": 30, "p95_ms": 68, "max_ms": 111}, "write": {"min_ms": 49, "avg_ms": 69, "p95_ms": 104, "max_ms": 118}, "devices": {"min_ms": 17, "avg_ms": 51, "p95_ms": 60, "max_ms": 68}}}`
