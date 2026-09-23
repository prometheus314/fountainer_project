# Auswertung results/2026-09-23_1035

Datensaetze: 133965  (Pi-Uhr-Offset 1026070 ms per SSH; Nachkalibrierung ueber 4 Relais-Flanken: Korrektur [4213, 5066, 6814, 7604] ms, Drift +1162 ms/min)

## Operationen je Protokolldatei

| Datei | Pfad | Reads ok | Read-Latenz | Writes ok | Fehler | Fehlerarten |
|---|---|---|---|---|---|---|
| can_p3.jsonl | can | 21511 | min 1 / avg 1 / p95 1 / max 11 ms | 0 | 0 |  |
| can_p4.jsonl | can | 88873 | min 1 / avg 1 / p95 2 / max 33 ms | 0 | 0 |  |
| can_p5.jsonl | can | 19953 | min 1 / avg 1 / p95 2 / max 18 ms | 0 | 0 |  |
| cpp_p2.jsonl | cpp | 200 | min 15 / avg 21 / p95 26 / max 258 ms | 0 | 0 |  |
| cpp_p4.jsonl | cpp | 880 | min 17 / avg 33 / p95 49 / max 1466 ms | 0 | 0 |  |
| cpp_p5.jsonl | cpp | 0 | - | 0 | 1 | tls/tls_handshake_failed: TLS handshake failed: Th |
| web_p1.jsonl | web | 323 | min 17 / avg 30 / p95 66 / max 112 ms | 15 | 0 |  |
| web_p4.jsonl | web | 1402 | min 18 / avg 41 / p95 73 / max 1318 ms | 63 | 0 |  |
| web_p5.jsonl | web | 321 | min 19 / avg 31 / p95 69 / max 113 ms | 15 | 0 |  |

## Verbindungs-/Sonderereignisse

- t=1790156199334 cpp_p2.jsonl: conn state=1 cause=
- t=1790156202128 cpp_p2.jsonl: conn state=5 cause=
- t=1790156202245 cpp_p2.jsonl: conn state=6 cause=
- t=1790156262533 cpp_p2.jsonl: conn state=0 cause=
- t=1790156326709 cpp_p4.jsonl: conn state=1 cause=
- t=1790156329678 cpp_p4.jsonl: conn state=5 cause=
- t=1790156329788 cpp_p4.jsonl: conn state=6 cause=
- t=1790156599827 cpp_p4.jsonl: conn state=0 cause=
- t=1790156610824 cpp_p5.jsonl: churn i=0 ok=True ms=3798 error=
- t=1790156615166 cpp_p5.jsonl: churn i=1 ok=True ms=3832 error=
- t=1790156619484 cpp_p5.jsonl: churn i=2 ok=True ms=3817 error=
- t=1790156623811 cpp_p5.jsonl: churn i=3 ok=True ms=3827 error=
- t=1790156627886 cpp_p5.jsonl: churn i=4 ok=True ms=3573 error=
- t=1790156631969 cpp_p5.jsonl: churn i=5 ok=True ms=3583 error=
- t=1790156642480 cpp_p5.jsonl: churn i=6 ok=False ms=10010 error=tls/tls_handshake_failed: TLS handshake failed: The socket was closed due to a timeout
- t=1790156646753 cpp_p5.jsonl: churn i=7 ok=True ms=3772 error=
- t=1790156651086 cpp_p5.jsonl: churn i=8 ok=True ms=3831 error=
- t=1790156655409 cpp_p5.jsonl: churn i=9 ok=True ms=3802 error=
- t=1790156659765 cpp_p5.jsonl: churn i=10 ok=True ms=3856 error=
- t=1790156664094 cpp_p5.jsonl: churn i=11 ok=True ms=3828 error=
- t=1790156668146 cpp_p5.jsonl: churn i=12 ok=True ms=3549 error=
- t=1790156671720 cpp_p5.jsonl: churn i=13 ok=True ms=3071 error=
- t=1790156675289 cpp_p5.jsonl: churn i=14 ok=True ms=3068 error=
- t=1790156678851 cpp_p5.jsonl: churn i=15 ok=True ms=3060 error=
- t=1790156682422 cpp_p5.jsonl: churn i=16 ok=True ms=3068 error=
- t=1790156685995 cpp_p5.jsonl: churn i=17 ok=True ms=3073 error=
- t=1790156689560 cpp_p5.jsonl: churn i=18 ok=True ms=3064 error=
- t=1790156693128 cpp_p5.jsonl: churn i=19 ok=True ms=3067 error=

## Ausgang (Fon_Relay_Output): Sichtbarkeit je Pfad nach jedem Schaltvorgang

| t (ms) | ausgeloest von | Aktion | Status | Web sieht nach | C++ sieht nach | CAN sieht nach |
|---|---|---|---|---|---|---|
| 1790156330764 | web | On | applied | 0.9 s | 0.2 s | 0.0 s |
| 1790156375017 | cpp | off | applied | 0.8 s | 0.2 s | 0.0 s |
| 1790156419010 | can | on | applied | 0.8 s | 0.2 s | 0.0 s |
| 1790156465768 | web | Off | applied | 0.1 s | 0.4 s | 0.0 s |
| 1790156509951 | cpp | on | applied | 1.0 s | 0.2 s | 0.0 s |
| 1790156556624 | can | off | applied | 1.7 s | 1.6 s | 0.2 s |

## Geraet

- System_Uptime (web): 2430 s -> 2945 s, KEIN Reboot
- System_Uptime (cpp): 2495 s -> 2885 s, KEIN Reboot
- System_Uptime (can): 2555 s -> 2951 s, KEIN Reboot
- System_Min_Memory_Free: erster Wert 31120, Minimum 31120, letzter 31120 B
- System_Largest_Free_Block: erster Wert 31744, Minimum 31744, letzter 31744 B

## Zusammenfassungen der Werkzeuge

- `p1_web.summary.json`: `{"path": "web", "seconds": 60.0, "counts": {"read": 323, "write": 15, "devices": 57, "toggle": 0}, "errors": 0, "error_kinds": [], "latency": {"read": {"min_ms": 17, "avg_ms": 30, "p95_ms": 66, "max_ms": 112}, "write": {"min_ms": 46, "avg_ms": 64, "p95_ms": 93, "max_ms": 99}, "devices": {"min_ms": 25, "avg_ms": 53, "p95_ms": 63, "max_ms": 100}}}`
- `p2_cpp.summary.json`: `{"path":"cpp","seconds":60,"reads":200,"reads_per_s":3.33,"writes":11,"errors":0,"disconnects":0,"reconnects":0,"read_latency":{"min_ms":15.0,"avg_ms":21.0,"p95_ms":26.0,"max_ms":257.6},"write_latency":{"min_ms":81.9,"avg_ms":87.6,"p95_ms":91.8,"max_ms":95.5}}`
- `p3_can.summary.json`: `{"path":"can","seconds":60,"reads":50191,"reads_per_s":836.5,"writes":11,"errors":0,"pdo_frames":60,"emcy":0,"read_latency":{"min_ms":1.09,"avg_ms":1.18,"p95_ms":1.23,"max_ms":10.71},"write_latency":{"min_ms":26.34,"avg_ms":26.77,"p95_ms":27.17,"max_ms":28.11},"tx":50203,"rx":50378}`
- `p4_can.summary.json`: `{"path":"can","seconds":270,"reads":207369,"reads_per_s":768.0,"writes":53,"errors":0,"pdo_frames":273,"emcy":0,"read_latency":{"min_ms":1.09,"avg_ms":1.28,"p95_ms":1.59,"max_ms":35.43},"write_latency":{"min_ms":26.10,"avg_ms":28.06,"p95_ms":31.20,"max_ms":45.02},"tx":207425,"rx":208326}`
- `p4_cpp.summary.json`: `{"path":"cpp","seconds":270,"reads":880,"reads_per_s":3.26,"writes":52,"errors":0,"disconnects":0,"reconnects":0,"read_latency":{"min_ms":17.0,"avg_ms":33.2,"p95_ms":49.3,"max_ms":1465.7},"write_latency":{"min_ms":88.8,"avg_ms":101.7,"p95_ms":125.1,"max_ms":135.4}}`
- `p4_web.summary.json`: `{"path": "web", "seconds": 270.0, "counts": {"read": 1402, "write": 63, "devices": 252, "toggle": 2}, "errors": 0, "error_kinds": [], "latency": {"read": {"min_ms": 18, "avg_ms": 41, "p95_ms": 73, "max_ms": 1318}, "write": {"min_ms": 47, "avg_ms": 73, "p95_ms": 105, "max_ms": 489}, "devices": {"min_ms": 16, "avg_ms": 54, "p95_ms": 65, "max_ms": 87}, "toggle": {"min_ms": 38, "avg_ms": 51, "p95_ms":`
- `p5_can.summary.json`: `{"path":"can","seconds":60,"reads":46556,"reads_per_s":775.9,"writes":11,"errors":0,"pdo_frames":60,"emcy":0,"read_latency":{"min_ms":1.09,"avg_ms":1.27,"p95_ms":1.55,"max_ms":20.07},"write_latency":{"min_ms":26.60,"avg_ms":27.80,"p95_ms":28.05,"max_ms":34.50},"tx":46568,"rx":46749}`
- `p5_cpp.summary.json`: `{"path":"cpp","mode":"churn","n":20,"ok":19,"failed":1,"cycle":{"min_ms":3060.3,"avg_ms":3502.0,"p95_ms":3832.0,"max_ms":3855.6}}`
- `p5_web.summary.json`: `{"path": "web", "seconds": 60.0, "counts": {"read": 321, "write": 15, "devices": 57, "toggle": 0}, "errors": 0, "error_kinds": [], "latency": {"read": {"min_ms": 19, "avg_ms": 31, "p95_ms": 69, "max_ms": 113}, "write": {"min_ms": 50, "avg_ms": 65, "p95_ms": 93, "max_ms": 99}, "devices": {"min_ms": 17, "avg_ms": 49, "p95_ms": 58, "max_ms": 68}}}`
