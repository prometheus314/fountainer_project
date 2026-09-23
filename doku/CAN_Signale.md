# CAN-Signale am Fountainer — Oszilloskop-Aufnahmen (2026-09-23)

Aufbau: Fountainer Rev. 1 (FNT-000003, ESP32-S3 TWAI + TJA1051T/3) ↔ Raspberry Pi
pi001 (MCP2515 + MCP2562), 250 kbit/s, beide Enden mit 120 Ω terminiert.
Tektronix MSO2002B per USBTMC am Pi: CH1 = CAN_L, CH2 = CAN_H, Masse an
Platinen-GND, 1 V/div, 100 000 Samples (4–20 ns). Die Rohkurven wurden
heruntergeladen, in Python bitgenau dekodiert (Abtastung in Bitmitte,
Stuff-Bit-Entfernung, CRC-15 geprüft, ACK ausgewertet) und mit Feldern,
Werten und Pegeln beschriftet (`tools/render_can.py`, Aufnahme mit
`tools/scope_capture.py`).

| Bild | Inhalt |
|---|---|
| `img/can_01_heartbeat_frame.png` | Kompletter Heartbeat-Frame 0x703, DLC 1, Daten 0x05 = Operational (55 Bit inkl. 3 Stuff-Bits, 220 µs). Pegel CAN_H 2560 → 3720 mV, CAN_L 2520 → 1480 mV, V_diff 40 → 2240 mV. ACK vom Pi im ACK-Slot sichtbar. |
| `img/can_02_bit_level_sof_identifier.png` | Zoom auf SOF und Identifier: einzelne 4,00-µs-Bits als Rechtecksignal, Bitwerte und Feldgrenzen. |
| `img/can_03_tpdo1_frame.png` | Prozessdaten TPDO1 0x183, DLC 7: Druck 2,50 bar (Float LE `00 00 20 40`), Zustand 5 (Fault), Relais aus, Fehlercode 1 — 110 Bit, 440 µs. |
| `img/can_03c_tpdo3_frame.png` | TPDO3 0x383: Uptime und Pumpenlaufzeit (2 × UINT32). |
| `img/can_04_sdo_request_response.png` | SDO-Verkehr unter `fcm bench`: Anfrage des Masters 0x603 (Upload 0x200B System_Uptime) und Antwort des Slaves 0x583 mit Wert; Antwortzeit vom Frame-Ende bis zum Antwort-SOF 48 µs. Der Pi treibt CAN_H auf 3600 mV, der ESP32 auf 3720 mV. |
| `img/can_05_sdo_request_frame.png` | SDO-Anfrage 0x603 im Detail (8 Datenbytes, Kommando 0x40, Index/Subindex). |
| `img/can_06_sdo_response_frame.png` | SDO-Antwort 0x583 im Detail (0x43, Index, 4 Datenbytes = Fon_Current_Pressure 2,50 bar). |
| `img/scope_original/*.png` | Unbearbeitete Bildschirmfotos des Oszilloskops (480×240): ganzer Frame, Bit-Ebene, Differenz (MATH CH2−CH1), Anfrage/Antwort, Busverkehr 2 ms/div, Flanken 10 µs/div. |

Kennzahlen aus den Aufnahmen: Bitzeit 4,00 µs (250 kbit/s, Abweichung < 0,1 %),
dominante Differenzspannung 2,1–2,2 V, rezessiv 40 mV, Flanken sauber ohne
Überschwingen, keine CRC-Fehler in allen dekodierten Frames.
