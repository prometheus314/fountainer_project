# Stresstest 2026-09-23 — Ergebnisse

Geraet FNT-000003 (`esp32-94a990ddc1a8`, HW2.0), Cloud-Server 192.168.1.12,
CAN-Master Raspberry Pi 192.168.1.81. Plan: [`../PLAN.md`](../PLAN.md).
Rohdaten und automatische Auswertung (`analysis.md`) je Lauf in den
Unterordnern.

| Lauf | Firmware | Umfang | Ordner |
|---|---|---|---|
| 1 (Smoke) | 4.40.0 | `--quick`: P1-P3 je 15 s, P4 60 s (3 Toggles), P5 3x | `2026-09-23_1025/` |
| 2 (Voll) | 4.40.0 | P1-P3 je 60 s, P4 270 s (6 Toggles), P5 20x + 60 s | `2026-09-23_1035/` |
| 3 (Voll, nach Fix) | **4.40.1** | wie Lauf 2 | `2026-09-23_1050/` |

## 1. Durchsatz und Latenz je Zugriffsweg (Lauf 2, Firmware 4.40.0)

| Phase | Web (Server-REST -> WSS) | C++ lokal (WSS 4443) | CAN (SDO) |
|---|---|---|---|
| Einzellast 60 s | 323 Reads, 15 Writes, 57 devices; Read avg 30 / p95 66 / max 112 ms; **0 Fehler** | 200 Reads (3,3/s), 11 Writes; Read avg 21 / p95 26 / max 258 ms; Write avg 88 ms; 0 Fehler | 50 191 Reads (**836/s**), 11 Writes; Read avg 1,18 / p95 1,23 / max 10,7 ms; Write avg 26,8 ms; 0 Fehler |
| Volllast 270 s (alle drei parallel) | 1402 Reads, 63 Writes, 252 devices, 2 Toggles; Read avg 41 / p95 73 / max 1318 ms; 0 Fehler | 880 Reads, 52 Writes, 2 Toggles; Read avg 33 / p95 49 / max 1466 ms; Write avg 102 ms; 0 Fehler, 0 Disconnects | 207 369 Reads (**768/s**), 53 Writes, 2 Toggles; Read avg 1,28 / p95 1,59 / max 35 ms; 0 Fehler; 273 TPDO1 |
| Churn (20x C++ connect/read/disconnect unter Web+CAN-Last) | 321 Reads, 0 Fehler | **19/20 ok**, Zyklus avg 3,5 s (mTLS-Handshake auf dem ESP32); 1x `tls_handshake_failed` (Socket-Timeout 10 s), naechster Versuch ok | 46 556 Reads (776/s), 0 Fehler |

Unter Volllast kostet der CAN-Pfad ca. 8 % Durchsatz (836 -> 768 Reads/s),
die WSS-Pfade werden im Mittel ~10 ms langsamer; Ausreisser bis 1,5 s
stammen vom WLAN (Link-Score des Prototyps 0-13).

## 2. Ausgang (Relais) unter Volllast

Schaltfolge alle 45 s, jeweils von einem anderen Weg ausgeloest; Sichtbarkeit
des neuen `Fon_Relay_Output`-Werts auf den anderen Wegen (Web-Beobachter
1 Read/s, C++ 3 Reads/s, CAN TPDO1 ereignisgesteuert + SDO):

| Ausgeloest von | Aktion | Web sieht nach | C++ sieht nach | CAN sieht nach |
|---|---|---|---|---|
| Web `set_state On` | On | 0,9 s | 0,2 s | 0,0 s |
| C++ `set_state(Off)` | Off | 0,8 s | 0,2 s | 0,0 s |
| CAN `Fon_Pump_Command=1` | On | 0,8 s | 0,2 s | 0,0 s |
| Web `set_state Off` | Off | 0,1 s | 0,4 s | 0,0 s |
| C++ `set_state(On)` | On | 1,0 s | 0,2 s | 0,0 s |
| CAN `Fon_Pump_Command=2` | Off | 1,7 s | 1,6 s | 0,2 s |

Alle 6 Schaltvorgaenge wurden angenommen (`applied`) und auf allen drei
Wegen innerhalb von 1,7 s sichtbar (Kriterium: 10 s). Die CAN-Zeitstempel
wurden ueber die Relais-Flanken nachkalibriert, weil die VM-Uhr gegen den Pi
mit ~1,2 s/min driftet (per SSH gemessener Offset allein reicht nicht).

Geraet: `System_Uptime` monoton (kein Reboot), `System_Min_Memory_Free`
konstant 31 120 B, `System_Largest_Free_Block` 31 744 B (keine
Fragmentierung), `Can_Bus_Errors` 0, `Can_Bus_Off_Count` 0.

## 3. Befunde

### B1 — Firmware: `set_state On` latcht sofort Fehler 3 (Max-Runtime) — BEHOBEN

Im Smoke-Lauf (Lauf 1) fuehrte das Web-`set_state On` bei Zustand Off
direkt zu `Fon_Current_State=5`, `Fon_Fault_Code=3`, EMCY 0xFF03, ohne
dass das Relais je einschaltete (Geraetelog: `pump state 1 -> 7`,
`pump fault [3]` im selben Zyklus). Der Befehl selbst meldete `applied`.
Ueber CAN (`Fon_Pump_Command`) trat das nie auf.

Ursache (`src/device/pump_task.c` / `pump_manager.c`): der Pumpenzyklus
zieht `ullNow` am Zyklusanfang, nimmt die Sperre aber erst nach ADC-Messung
und Filtern. Ein Remote-Request (`pump_request_on` aus dem Cloud-/Lokal-
Kommando-Kontext) in diesem Fenster stempelt `pump_start_ms` mit einem
**juengeren** `now_ms()`. `pm_update` rechnet dann `ullNow - pump_start_ms`
vorzeichenlos -> ~2^64 ms >= `max_on_ms` -> `PM_FAULT_MAX_RUNTIME`. Der
CAN-Pfad (`poll_command_dps`) laeuft im Zyklus mit demselben `ullNow` und
ist deshalb nicht betroffen. Trefferwahrscheinlichkeit = Anteil des
Fensters am Zyklus (im Volllauf 2 traf es bei 3 Web-/C++-Einschaltungen
nicht, im Smoke-Lauf beim ersten Versuch).

Fix (Firmware 4.40.1, nicht committet): `run_ms()`-Helfer in
`pump_manager.c` (Laufzeit ohne Unterlauf, an allen drei Stellen) und
`ullNow = now_ms()` erst unter der Sperre in `pump_task.c`.
Host-Regressionstest `test_request_newer_than_cycle_time` in
`test/host/test_pump_manager.c` (alter Code: 3 FAIL, neuer: PASS; `bash
test/host/run.sh` komplett gruen). Per OTA auf FNT-000003 ausgerollt
(10:48, Download+Apply 35 s); Verifikation: Lauf 3.

### B2 — Client-Framework: Datenpunktkatalog veraltet — BEHOBEN

`fountainer_client_framework/include/fountainer/datapoints/generated.hpp`
kannte 104 Datenpunkte (Firmware 4.40.0: 126; `Fon_Pump_Command`, alle
`Can_*` fehlten; `generate_datapoints.py --check` schlug an). Neu generiert
(Schema-Hash `0ed6ba7b…`), nicht committet.

### B3 — CAN-Sample: U64 ueber `double` dekodiert — BEHOBEN

`Device_Serial_Number` (0x00464E5400000003) kam als `…0004` an: 64-Bit-
Werte > 2^53 runden in `double`. Eigener `to_u64`-Pfad in
`canopen_sdo.cpp`; gegen `fcm read` und den Web-Pfad verifiziert.

### B4 — Cloud-Pfad: sporadische HTTP 504 (Geraet antwortet nicht in 5 s) — OFFEN (Umgebung)

Im Smoke-Lauf 2 von 85 Web-Operationen (dp_read, dp_write) mit 504 nach
5 s; in den 60-s-/270-s-Phasen der Vollaeufe 0 Fehler. `Net_Link_Score`
des Prototyps lag bei 0-13 (WLAN-Alert `link_poor`). Kein Firmware- oder
Serverfehler erkennbar; Empfehlung: Aufruf wiederholen (Client-Retry) und
WLAN-Position des Prototyps verbessern.

### B5 — Lokaler Pfad: mTLS-Handshake-Timeout unter Last (1/20 Churn) — OFFEN (bekannt)

Beim 7. von 20 Verbindungsaufbauten unter gleichzeitiger Web+CAN-Last
brach der TLS-Handshake nach 10 s ab (`tls/tls_handshake_failed`); der
naechste Aufbau 4 s spaeter gelang. Passt zum bekannten Verhalten
"Latecomer-mTLS-Handshake scheitert unter Last" (SESSION.md Firmware);
Handshake-Dauer auf dem ESP32 ~3-3,8 s. Kein Slot-Leak (alle folgenden
Verbindungen ok).

### B6 — Beobachtungen ohne Handlungsbedarf

- `Log_Dropped` stieg waehrend der Laeufe (0 -> 662): Ueberschreibungen im
  RAM-Logring, weil der 60-s-Log-Poller des Servers bei schwachem WLAN nicht
  nachkam; kein Verlust von Fehlerinformation fuer den Test.
- `System_Min_Stack_Free` 888 B (unveraendert vor/nach Test).
- Konstanter Simulationsdruck loest nach `Fon_Dry_Run_Detect_Time` (30 s)
  korrekt den Trockenlauf-Schutz (Fehler 4) aus — fuer den Test wurde
  `Fon_Dry_Run_Min_Rise=0` gesetzt und danach auf 100 zurueckgesetzt.
- Ein `set_state Off` innerhalb `Fon_Min_On_Time` wird als Deadline
  vorgemerkt (nicht abgelehnt); der Fahrplan mit 45 s Abstand haelt die
  Mindestzeiten ein.

## 4. Lauf 3 (Firmware 4.40.1)

Gleicher Ablauf wie Lauf 2, ~2 min nach dem OTA-Reboot gestartet (Uptime 105 s).

| Phase | Web | C++ lokal | CAN |
|---|---|---|---|
| Einzellast 60 s | 265 Reads, 12 Writes; **5x HTTP 504** (Burst um 10:51:04, ~70 s nach dem Reboot: WLAN-Link noch im Aufbau, Link-Score 0); Read avg 35 ms | 199 Reads, avg 18 / p95 23 ms, 0 Fehler | 50 295 Reads (838/s), avg 1,18 ms, 0 Fehler |
| Volllast 270 s | 1410 Reads, 63 Writes, 2 Toggles, **0 Fehler**; avg 38 / p95 70 / max 4442 ms | 873 Reads, 52 Writes, 2 Toggles, 0 Fehler, 0 Disconnects; avg 33 / p95 45 / max 4288 ms | 207 896 Reads (770/s), 53 Writes, 2 Toggles, 0 Fehler, 0 EMCY |
| Churn 20x | 322 Reads, 0 Fehler | **20/20 ok**, Zyklus 3,05-3,87 s | 46 654 Reads (778/s), 0 Fehler |

Ausgang: alle 6 Schaltvorgaenge `applied`, Sichtbarkeit Web 0,1-1,1 s,
C++ 0,1-0,4 s, CAN 0,0-0,3 s — **keine Max-Runtime-Fehlauslösung mehr**,
kein EMCY, `Fon_Fault_Code` blieb 0 (Lauf 1 auf 4.40.0: Fehler 3 beim
ersten Web-`On`). Geraet: kein Reboot (Uptime 105 -> 627 s), Min-Free-Heap
39 104 -> 31 120 B (Tiefstand waehrend der mTLS-Handshakes des Churn-Tests,
wie in Lauf 2), groesster freier Block einmal transient 29 696 B, danach
wieder 31 744 B; `Can_Bus_Errors` 0.

Gesamtergebnis: **bestanden** auf 4.40.1 (Kriterien aus PLAN.md §4). Offen
bleiben nur die umgebungsbedingten Web-Timeouts bei schwachem WLAN (B4) und
der bekannte Handshake-Ausreisser unter Last (B5, in Lauf 3 nicht
aufgetreten).

