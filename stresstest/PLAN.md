# Stresstest-Plan: Fountainer-Zugriff ueber Web, C++ (lokal) und CANopen

Stand: 2026-09-23 · Testgeraet: **FNT-000003** (`esp32-94a990ddc1a8`, HW2.0,
Firmware 4.40.0, WLAN-IP 192.168.1.50, CAN-Node 3) · CAN-Master: Raspberry Pi
`raspberrypi3` (192.168.1.81, MCP2515-HAT, can0 @ 250 kbit/s) · Cloud-Server:
Docker `fountain_server` auf 192.168.1.12 (Web-UI/API :8010, WSS :8443).

**Nie beruehrt:** Produktionspumpe `esp32-a1b2c3d4e5f6` @ 192.168.1.51.

## 1. Ziel

Nachweisen, dass das Geraet unter gleichzeitiger Last auf allen drei
Zugriffswegen stabil bleibt und der **Pumpenausgang** (`Fon_Relay_Output`)
dabei jederzeit steuer- und beobachtbar ist:

| Weg | Transport | Werkzeug im Test |
|---|---|---|
| **Web** | Browser/HTTP -> Cloud-Server -> signiertes WSS (8443) -> Geraet | `stress_web.py` (REST-API des Servers: `/api/dp_read`, `/api/dp_write`, `/api/command`, `/api/devices`) |
| **C++** | `fountainer_client_framework` -> lokaler WSS-Server des Geraets (4443, mTLS, 1 Slot) | `stress_local` (C++, Public API des Frameworks) |
| **CAN** | CANopen SDO/PDO ueber SocketCAN vom Pi | `canopen_sdo bench` (C++, roher SocketCAN) |

## 2. Lastprofile

Grenzen aus der Firmware, die der Test respektiert bzw. gezielt anfaehrt:

- lokaler Server: 5 Frames/s (Burst 20), 3 Verstoesse/10 s -> Disconnect,
  1 Client-Slot, TX-Frame <= 4096 B, Idle 300 s
- Cloud-Pfad: keine explizite Rate-Grenze, aber WLAN-Link des Prototyps
  ist schwach (`Net_Link_Score` 11-13) -> Timeouts sind zu erwarten und
  werden gezaehlt, nicht verschwiegen
- CAN: SDO ~2 ms Latenz (gemessen 521 Reads/s), Schreiben ~35 ms (NVS)
- Pumpe: `Fon_Min_On_Time` = `Fon_Min_Off_Time` = 30 s -> Ausgang wird
  hoechstens alle 45 s umgeschaltet

| Phase | Dauer | Web | C++ lokal | CAN | Zweck |
|---|---|---|---|---|---|
| P0 Baseline | - | 1 Snapshot | connect + read_all | info + read_all | Erreichbarkeit, Zaehlerstaende (Heap, Stack, CAN-Zaehler, Uptime) |
| P1 Einzellast Web | 60 s | 3 Worker, dp_read/dp_write/devices im Wechsel | - | - | Cloud-Pfad allein: Latenz, Timeouts |
| P2 Einzellast C++ | 60 s | - | Reads 4/s + Write alle 5 s | - | lokaler Pfad allein, knapp unter Rate-Limit |
| P3 Einzellast CAN | 60 s | - | - | SDO round-robin so schnell wie moeglich + Writes | CAN allein |
| P4 **Volllast + Ausgang** | 6 x 45 s = 270 s | wie P1 | wie P2 | wie P3 | alle drei gleichzeitig; alle 45 s schaltet ein anderer Weg den Ausgang (Web -> C++ -> CAN -> ...), **alle drei** Wege muessen den neuen Zustand innerhalb 10 s sehen |
| P5 Churn | 20 x | - | connect/disconnect | Last laeuft weiter | Slot-Freigabe, Handshake unter Last |
| P6 Nachlauf | - | Snapshot | read_all | info | Zaehler vergleichen: kein Reboot (Uptime monoton), Heap/Stack nicht eingebrochen, `Can_Bus_Errors` = 0, keine neuen Alerts |

## 3. Ausgangs-Test (P4) im Detail

Vorbereitung (der Prototyp hat keinen Drucksensor angeschlossen, Fehler 1
"sensor" ist gelatcht):

1. `Fon_Pressure_Manual = 1`, `Fon_Pressure_Value = 2.5` (Simulation, volatil),
   `Fon_Dry_Run_Min_Rise = 0` (sonst latcht die konstante Simulationskurve
   nach 30 s als Trockenlauf, Fehler 4; wird am Ende auf 100 zurueckgesetzt)
2. `Fon_Fault_Ack = 1` -> Fehler quittiert, Zustand Off (1)
3. `set_state Manual`

Schaltfolge, jeweils vom genannten Weg ausgeloest:

| t | Weg | Aktion | Erwartung |
|---|---|---|---|
| 0 s | Web | `command set_state On` | Relais 1 auf allen Wegen <= 10 s |
| 45 s | C++ | `commands().set_state(Off)` | Relais 0 |
| 90 s | CAN | SDO `Fon_Pump_Command = 1` | Relais 1 |
| 135 s | Web | `set_state Off` | Relais 0 |
| 180 s | C++ | `set_state(On)` | Relais 1 |
| 225 s | CAN | `Fon_Pump_Command = 2` | Relais 0 |

Beobachtung: Web ueber `/api/dp_read Fon_Relay_Output` (1/s), C++ ueber
`read(dp::Fon_Relay_Output)` im Lastloop, CAN ueber TPDO1 (Byte 5) und SDO.
Jeder Weg schreibt Zeitstempel + Wert als JSONL; `analyze.py` misst pro
Schaltvorgang die Sichtbarkeits-Latenz je Weg.

Aufraeumen: `set_state Off`, `Fon_Pressure_Manual = 0` (Sensorbetrieb) —
der Fehler kommt dann wieder (kein Sensor), das ist der Ausgangszustand.

## 4. Messgroessen / Bestehenskriterien

- kein Geraete-Reboot (`System_Uptime` monoton), kein Watchdog-Reset
- `System_Min_Memory_Free` / `System_Largest_Free_Block` nach dem Test
  nicht unter 50 % des Baseline-Werts (Fragmentierung)
- `Can_Bus_Errors` = 0, `Can_Bus_Off_Count` unveraendert
- lokaler Pfad: 0 Disconnects durch Rate-Limit, keine Sessionabbrueche
  ausser durch den Churn-Test selbst
- Cloud-Pfad: Timeouts werden gezaehlt; Kriterium ist Wiederherstellung
  ohne Eingriff (Session kommt zurueck, keine Dauerstoerung)
- Ausgang: jeder der 6 Schaltvorgaenge auf allen 3 Wegen <= 10 s sichtbar

## 5. Werkzeuge

```
stresstest/
  run_stress.sh        Orchestrierung (VM): startet Web-Last, C++-Last (Docker)
                       und die CAN-Last auf dem Pi (ssh), sammelt JSONL
  stress_web.py        Web-Last + Web-Ausgangsbeobachter (requests, Threads)
  analyze.py           wertet die JSONL-Logs aus -> results/<datum>_stresstest.md
samples/cpp_local/     stress_local.cpp (C++-Last, Framework-API)
samples/canopen_cpp/   canopen_sdo.cpp   (bench-Modus = CAN-Last)
```

Alle Rohdaten liegen unter `stresstest/results/`.
