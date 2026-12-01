# fountainer_project — Gesamtdokumentation: Zugriff auf den Fountainer

Dieses Projekt buendelt die Dokumentation des Fountainer-Systems (ESP32-S3-
Pumpencontroller) aus Sicht eines Integrators: **wie greife ich auf das
Geraet zu**, welche Wege gibt es, welche Grenzen gelten, und wie stabil ist
das Geraet, wenn alle Wege gleichzeitig benutzt werden (Stresstest).

| Repo | Inhalt |
|---|---|
| `../fountainer_firmware` | ESP32-S3-Firmware 4.45.2 fuer die 24-V-Platine (HW2.x, einzige unterstuetzte Hardware): Cloud-Client, lokaler WSS-Server, CANopen-Slave, signiertes OTA; Host-Tests, Simulator, On-Target-Selbsttest und Fertigungswerkzeuge; Doku unter `docs/`. Apache-2.0, CI auf GitHub Actions. Branch `main` ohne Scripting, `feature/javascript` mit Duktape-Skripten und lokaler Web-UI |
| `../fountainer_server` | Cloud-Server (Python >= 3.12, websockets + aiohttp): WSS-Endpunkt fuer Geraete (:8443), Firmware-Server fuer OTA (:8080), Admin-Web-UI + REST-API (:8010), Log-/Historien-Poller, geraetespezifische OTA-Sperre (`ota_hold`), Robustheitstests (`tests/robustness/`); Doku unter `docs/`. Apache-2.0, CI auf GitHub Actions |
| `../fountainer_client_framework` | C++23-Bibliothek 0.2.0 fuer den lokalen mTLS-Zugriff (Boost.Beast, OpenSSL, nlohmann-json; GCC >= 14) mit `fountainer-cli`, Beispielen, Install-Regeln und CMake-Paket `fountainer`; Doku unter `docs/`. Apache-2.0, CI auf GitHub Actions |
| `../fountainer_can_master_linux` | CANopen-Master in Python (python-canopen/SocketCAN), CLI `fcm` |
| **dieses Projekt** | Zugriffsdoku mit Quellcode-Samples (`samples/`), Stresstest-Plan/-Werkzeuge/-Ergebnisse (`stresstest/`) |

```
fountainer_project/
  README.md                 diese Doku
  SESSION.md                Wiedereinstieg / Stand
  samples/
    web/                    web_api_client.py, web_api_curl.sh   (Python / curl gegen die Server-REST-API)
    cpp_local/              local_access.cpp, stress_local.cpp, CMakeLists.txt, client.fnt-000003.json,
                            build_docker.sh, run_docker.sh       (C++ auf dem Client-Framework, lokaler WSS-Server)
    canopen_cpp/            canopen_sdo.cpp                      (C++ CANopen-Master mit rohem SocketCAN)
  doku/                     CAN_Signale.md + img/: Oszilloskop-Aufnahmen der CAN-Frames, bitgenau dekodiert
  resources/                Fotos und Renderings der Hardware (Abbildungen dieser README)
  stresstest/
    PLAN.md                 Testplan
    run_stress.sh           Orchestrierung aller Phasen
    stress_web.py           Web-Last / Ausgangsbeobachter
    analyze.py              Auswertung der JSONL-Protokolle
    results/<datum>/        Rohdaten + analysis.md je Lauf
```

Testbed (Stand 2026-09-23): Prototyp **FNT-000003** (`esp32-94a990ddc1a8`,
HW2.0, Firmware 4.40.1 seit dem OTA vom 23.09.) mit WLAN-IP 192.168.1.50 und CAN-Node 3; Cloud-Server
auf 192.168.1.12 (`fountain_server`, Docker); CAN-Master Raspberry Pi 3B
`raspberrypi3` (192.168.1.81, MCP2515-HAT, `can0` 250 kbit/s). Die
Produktionspumpe `esp32-a1b2c3d4e5f6` (192.168.1.51) wird von keinem
Werkzeug dieses Projekts angesprochen.

Stand der Repos (2026-12-01): Firmware **4.45.2** mit **124 Datenpunkten**
(4.40.1: 126; die Klimasensor-Punkte `Ambient_Temperature`/
`Ambient_Humidity` sind mit dem AM2302-Treiber entfallen), Client-Framework 0.2.0
mit dazu passendem Katalog. Die Messwerte, Programmausgaben und
Bus-Mitschnitte in dieser Doku stammen vom 2026-09-23 (Firmware 4.40.0/4.40.1)
und sind als solche gekennzeichnet.

---

## Vom Entwurf zum Prototyp

Das Geraet unter Test ist die Steuerplatine **Fountainer 24V** (v1.0 Rev 1,
`../fountainer_hw_24v`): eine sechslagige Leiterplatte um ein
ESP32-S3-WROOM-1U, die vollstaendig mit 24 V DC (SELV) arbeitet und die Pumpe
ueber ein externes SSR schaltet. Entworfen in KiCad, extern gefertigt und im
eigenen Haus per Reflow-Loetung bestueckt.

Vor der eigenen Platine stand ein modularer Testaufbau aus handelsueblichen
Baugruppen: ESP32-S3-Modul, ADS1115-Modul als A/D-Wandler, 5-V-
Hutschienennetzteil und SSR, dazu ein Temperatur-/Feuchtefuehler fuer die
Elektrobox. Mit ihm liefen die Vorabtests an der 1-kW-Tiefbrunnenpumpe und
die erste Steuerung in C einschliesslich OTA-Update ueber WLAN; aus den dabei
gewonnenen Anforderungen entstand die Schaltung der Platine.

<p align="center"><img src="resources/testaufbau.jpg" alt="Testaufbau" width="70%"></p>

*Abbildung 1: Modularer Testaufbau vor der Fertigung der Platine, in einem
3D-gedruckten Gehaeuse mit eigenen Hutschienenhalterungen: ESP32-S3-Modul mit
Antenne, A/D-Wandler, Hutschienennetzteil, SSR und Reihenklemmen.*

<p align="center"><img src="resources/layout.png" alt="KiCad-Layout" width="70%"></p>

*Abbildung 2: KiCad-Layout der sechslagigen Platine. Umriss, Befestigungslaschen
und Ausschnitte folgen dem Hutschienengehaeuse Phoenix Contact BC 71,6; 24
vergoldete Testpunkte und ein unbestuecktes JTAG-Padfeld sind fuer einen
Nadelbett-Adapter vorgesehen.*

<p align="center"><img src="resources/rendering.png" alt="KiCad-3D-Ansicht" width="70%"></p>

*Abbildung 3: 3D-Ansicht desselben Entwurfs: ESP32-S3-Modul (U1) mit
u.FL-Antennenbuchse, 24-V- und SSR-Klemmen, 0-5-V-Drucksensoreingang,
CAN-Klemme mit 120-R-Terminierungsschalter, USB-C fuer Programmierung und
Diagnose.*

<p align="center"><img src="resources/leerplatinen.jpg" alt="Leerplatinen" width="70%"></p>

*Abbildung 4: Die Leerplatinen wie vom Leiterplattenhersteller geliefert,
Vorder- und Rueckseite.*

<p align="center"><img src="resources/bestueckung.jpg" alt="Vor dem Reflow" width="70%"></p>

*Abbildung 5: Rueckseite mit Lotpaste und aufgesetzten Bauteilen auf dem
Tablett des eigenen Reflow-Ofens, vor dem Loeten ueber das definierte
Temperaturprofil.*

<p align="center"><img src="resources/platine.jpg" alt="Nach dem Reflow" width="70%"></p>

*Abbildung 6: Vorderseite nach der Reflow-Loetung: ESP32-S3-Modul,
Spannungswandler, CAN-Sektion und Klemmen. Diese Platine wurde zum Prototyp
FNT-000003, der in allen folgenden Messungen verwendet wird.*

<p align="center"><img src="resources/gehaeuse.jpg" alt="Gehaeuse" width="70%"></p>

*Abbildung 7: Die bestueckte Platine im Hutschienengehaeuse Phoenix Contact
BC 71,6: sie sitzt wie geplant, die Anschluesse (USB-C, Sensor-, CAN- und
Versorgungsklemmen) liegen in den Gehaeuseoeffnungen; ueber die obere
Aussparung lassen sich Taster, LEDs und Antenne herausfuehren.*

---

## 1. Die drei Zugriffswege im Ueberblick

```mermaid
flowchart LR
    web["Browser / HTTP-Client"]
    app["C++-App<br/>fountainer_client_framework"]
    can["CANopen-Master<br/>Raspberry Pi, SocketCAN can0"]
    srv["Cloud-Server 192.168.1.12<br/>fountain_server (Python)"]
    dev["Fountainer ESP32-S3<br/>FNT-000003<br/>Node 3 @ 250 kbit/s"]

    web -- "REST :8010" --> srv
    srv -- "WSS 8443, mTLS, HMAC-signiert" --> dev
    app -- "WSS 4443, mTLS, HMAC" --> dev
    can -- "CiA 301 SDO/PDO/NMT" --> dev
```

| | Web (Server-REST) | C++ lokal (Framework) | CANopen |
|---|---|---|---|
| Transport | HTTP zum Server, Server haelt WSS zum Geraet | WSS direkt zum Geraet, Port 4443 | CAN-Bus, SocketCAN |
| Auth | Web-Login (Cookie); Server signiert Steuer-RPCs (HMAC-SHA256, scope `control`) | mTLS-Client-Zertifikat + HMAC-Key des Geraets (kid) | keine (Bus unauthentifiziert; Passwoerter write-only) |
| Reichweite | ueberall, wo der Server erreichbar ist | gleiches LAN/WLAN wie das Geraet | Bus-Verkabelung (J3 CANH/CANL) |
| Lesen | `dp_read` (alle 124 Datenpunkte) | `dp_read` typisiert / dynamisch, Polling, Subscriptions | SDO-Upload je Datenpunkt (`0x2000+i`), TPDO1-4 zyklisch/ereignisgesteuert |
| Schreiben | `dp_write` (Batch, validiert, NVS) | `dp_write` (Compile-Zeit-Typpruefung) | SDO-Download (gleicher validierter Pfad), RPDO |
| Pumpe steuern | `command set_state/turn_on_duration/restart/reboot` | `commands().set_state(...)` usw. | `Fon_Pump_Command` = 1 On, 2 Off, 3 Auto, 4 Manual, 5 Restart |
| Grenzen | Latenz haengt am WLAN-Link des Geraets; ein Timeout = HTTP 504 | 1 Client-Slot, 5 Frames/s (Burst 20, 3 Verstoesse in 10 s = Trennung), Frame <= 2048 B, Idle 300 s | SDO ~1-2 ms; Writes ~30 ms (NVS); 1 Master pro Bus sinnvoll |
| Gemessen (Stresstest) | ~5-6 Reads/s, avg 30-60 ms | 3,3 Reads/s (Budget 4/s), avg ~20 ms | 850 Reads/s, avg 1,2 ms |

Alle drei Wege enden im Geraet im **selben** validierten Datenpunkt-Pfad
(`task_com_apply_dp_write` / Kommandologik des `pump_task`); Wertebereich,
Cross-Field-Regeln (z. B. `Fon_Min_Pressure < Fon_Max_Pressure`), Min-On/Off-
Zeiten und Fehler-Latch gelten ueberall gleich.

---

## 2. Zugriff per Webserver (REST-API des Cloud-Servers)

Der Server (`fountainer_server`) haelt zu jedem Geraet die Fountain-v2.2-
Session (WSS 8443, mTLS, HMAC). Die Admin-Weboberflaeche auf **Port 8010**
bietet dieselben Funktionen als REST-API; die Buttons der UI rufen genau
diese Endpunkte. Device-Server, Firmware-Server (OTA-Download, Port 8080) und
Admin-Web laufen in einem Prozess im Docker-Container `fountain_server`. Die
Geraete-Registry `devices.json` (Bearer-Token, Auth-Keys, `ota_hold`) liegt
nicht mehr im Repository; Vorlage ist `devices.example.json`
(`fountainer_server/docs/INSTALL.md`).

| Endpunkt | Methode | Body / Query | Antwort |
|---|---|---|---|
| `/login` | POST (Formular) | `username`, `password` (Testbed: admin/admin) | 302 + Cookie `session` |
| `/api/devices` | GET | – | `{devices:[{device_id, serial, online, fw_version, uptime_s, dp{}, dp_ages{}, config{}, alerts[], events[], logs[]}], firmware:[]}` |
| `/api/dp_read` | POST | `{device_id, names:[...]}` (leer = Snapshot) | `{ok, result:{dp:{name:wert}}}` |
| `/api/dp_write` | POST | `{device_id, dp:{name:wert,...}}` | `{ok, result:{status:"applied"/"rejected", errors{}, readback{}}}` |
| `/api/command` | POST | `{device_id, command, target_state?, duration_steps?}` | `{ok, result:{status:"applied"/"rejected", error?}}` |
| `/api/history` | GET | `?device_id=&since_i=` | 1-Hz-Druckhistorie |
| `/api/ota_cancel` | POST | `{device_id, reason?}` | `{ok, result:{status:"sent"}}` (bricht ein laufendes OTA ab) |
| `/logout` | GET | – | Abmelden |
| `/health` | GET | – | `{status, devices_online}` (ohne Login) |

Fehlerbilder: **401** ohne Login, **409** Geraet nicht verbunden, **504**
Geraet hat innerhalb des RPC-Timeouts nicht geantwortet (typisch bei
schwachem WLAN — der Aufruf ist dann einfach zu wiederholen), **400**
Parameterfehler.

Sample: [`samples/web/web_api_client.py`](samples/web/web_api_client.py)
(Klasse `FountainerWebClient` + CLI) und
[`samples/web/web_api_curl.sh`](samples/web/web_api_curl.sh).

```python
from web_api_client import FountainerWebClient

c = FountainerWebClient("http://192.168.1.12:8010", "admin", "admin")   # Login -> Cookie
dev = "esp32-94a990ddc1a8"

for d in c.devices():                                   # Geraeteliste + Schatten
    print(d["device_id"], d["online"], d["fw_version"])

dp = c.dp_read(dev, ["Fon_Current_State", "Fon_Relay_Output", "Fon_Current_Pressure"])
print(dp)                                               # {'Fon_Current_State': 5, 'Fon_Relay_Output': False, ...}

res = c.dp_write(dev, Fon_Max_Pressure=3.5)             # signiertes dp_write, atomarer Batch
assert res["status"] == "applied", res["errors"]

res = c.set_state(dev, "On")                            # signiertes command set_state
print(res["status"], res.get("error"))                  # applied | rejected, z. B. not_permitted
```

Dasselbe mit curl:

```bash
curl -s -c cj -d "username=admin&password=admin" http://192.168.1.12:8010/login
curl -s -b cj http://192.168.1.12:8010/api/devices | python3 -m json.tool | head
curl -s -b cj -H "Content-Type: application/json" http://192.168.1.12:8010/api/dp_read \
     -d '{"device_id":"esp32-94a990ddc1a8","names":["Fon_Relay_Output"]}'
curl -s -b cj -H "Content-Type: application/json" http://192.168.1.12:8010/api/command \
     -d '{"device_id":"esp32-94a990ddc1a8","command":"set_state","target_state":"Off"}'
```

Was dabei auf der Leitung passiert (Server -> Geraet): `dp_read` unsigniert,
`dp_write`/`command` als HMAC-signierte Control-Nachricht mit fortlaufender
`seq` (Anti-Replay); das Geraet antwortet mit `dp_report` /
`dp_write_result` / `command_result` (`in_reply_to`). Details:
`fountainer_firmware/docs/Protocol_Reference.md` (Geraeteseite) und
`fountainer_server/docs/PROTOCOL.md` (Serverseite, Admin-Web-API).

---

## 3. Zugriff per C++ (fountainer_client_framework, lokaler WSS-Server)

Das Geraet betreibt einen lokalen WSS-Server (Port **4443**, Pfad `/ws`,
Subprotocol `fountain`, **mTLS Pflicht**, 1 Client-Slot). Das C++-Framework
uebernimmt Transport, Handshake (`hello` -> `hello_ack` -> signierter
`ota_check`-Proof -> `ota_none`), HMAC-Signierung der Steuer-Nachrichten,
Rate-Budget (4/s, Burst 8, hoechstens 4 offene Requests — unter den 5/s der
Firmware), Keepalive und Reconnect. Lange `dp_read`-Namenslisten (`read_all()`,
Poller) teilt es auf mehrere Frames auf, damit das 2048-B-Frame-Limit des
Geraets eingehalten wird. Jeder Aufruf liefert `Result<T>`; Exceptions wirft
nur `load_config()`.

Benoetigt werden: Root-CA der Testbed-PKI, ein Client-Zertifikat/-Key
(`service-laptop-01`), der HMAC-Key des Geraets (`hmac.key`, kid "1") und
die erwartete `device_id`. Im Docker-Betrieb sind diese unter `/certs`
und `/secrets` gemountet; die Konfiguration nennt nur Pfade
([`samples/cpp_local/client.fnt-000003.json`](samples/cpp_local/client.fnt-000003.json)).

Sample: [`samples/cpp_local/local_access.cpp`](samples/cpp_local/local_access.cpp)

```cpp
#include <fountainer/client.hpp>
#include <fountainer/config.hpp>
#include <fountainer/datapoints/generated.hpp>
using namespace fountainer;

Config cfg = load_config("client.fnt-000003.json");

auto hmac = HmacCredentials::from_file(cfg.fountain.kid, cfg.fountain.hmac_key_file);
auto built = Client::builder(Endpoint{cfg.device.host, cfg.device.port})
    .with_tls(TlsCredentials::mutual_tls(cfg.tls.ca_file, cfg.tls.client_cert_file,
                                         cfg.tls.client_key_file,
                                         EndpointIdentityPolicy::VerifyCertificateChainOnly)) // IP statt DNS-Name
    .with_hmac(std::move(*hmac))
    .with_expected_device(cfg.fountain.device_id)
    .build();                                  // Result<Client>: Konfigfehler kommen hier
Client client = std::move(*built);
// Kurzform seit Framework 0.2.0: auto built = make_client(cfg);   (wertet auch tls.use_mtls aus)

auto conn = client.connect();                  // Erfolg == Fountain-Session RUNNING
std::cout << conn->device_id << " fw=" << conn->firmware_version << '\n';

auto p = client.datapoints().read(dp::Fon_Current_Pressure);           // Result<float>
auto s = client.datapoints().read(dp::Fon_Current_State, dp::Fon_Relay_Output);   // Snapshot
auto v = client.datapoints().read("Can_State");                          // dynamisch per Name

auto wr = client.datapoints().write(dp::Fon_Event_Label, std::uint8_t{2});   // RO-Punkt = Compile-Fehler
if (wr && !wr->applied()) { /* Firmware hat abgelehnt: wr->errors */ }

auto cr = client.commands().set_state(FountainState::On);               // signiertes command
if (cr && !cr->applied()) std::cerr << cr->error.value_or("") << '\n';  // z. B. not_permitted

auto sub = client.datapoints().subscribe(dp::Fon_Relay_Output,
    [](const DatapointChange<bool>& c) { std::cout << "Relais " << c.value << '\n'; });
client.polling().every(std::chrono::seconds(1), dp::Fon_Relay_Output, dp::Fon_Current_State);
client.polling().start();
// ...
client.disconnect();
```

Bauen und starten (im Docker-Image des Frameworks, Build-Ordner im Named
Volume `fproj_build`, weil das CIFS-Share Exec-Bits verliert):

```bash
bash samples/cpp_local/build_docker.sh
bash samples/cpp_local/run_docker.sh local_access /proj/samples/cpp_local/client.fnt-000003.json [on|off|auto|manual]
```

Ausgabe gegen FNT-000003 (2026-09-23, Firmware 4.40.0):

```
verbunden: esp32-94a990ddc1a8 fw=4.40.0
Fon_Current_Pressure = 2.5 bar
  Fon_Current_State = 5
  Fon_Fault_Code = 1
  Fon_Relay_Output = false
  System_Uptime = 1755
  Can_State = 2
Fon_Event_Label geschrieben, readback ok
```

Zu beachten: nur **ein** lokaler Client gleichzeitig (der zweite wird am
Slot abgewiesen; ein Client mit `auto_reconnect` haelt den Slot dauerhaft);
das Framework-CLI (`fountainer-cli <config>
info|read|read-all|write|watch|logs|command|raw|script`) und das
Python-Wartungstool `fountainer_server/local_maintenance_client.py` nutzen
denselben Slot. Der Datenpunktkatalog `generated.hpp` wird aus `dp_list.def`
der Firmware generiert (aktuell 124 Datenpunkte, Firmware-`main`) und muss
zur Firmware passen:

```bash
python3 tools/generate_datapoints.py --check \
        --dp-list ../fountainer_firmware/src/components/datapoints/dp_list.def
```

Bauen des Frameworks selbst: `bash build.sh` (out-of-tree, inkl. Unit-Tests),
Hardwaretest nur ausdruecklich mit `bash build.sh --hw <config.json>`;
Einbindung in eigene Projekte per `find_package(fountainer)` /
`fountainer::client`. Details: `fountainer_client_framework/README.md` und
`docs/development.md`.

---

## 4. Zugriff per CANopen (C++-Programm mit SocketCAN)

Die Firmware (ab 4.40.0; HW2.x mit TJA1051-Transceiver, seit 4.45.x die
einzige unterstuetzte Hardware) ist ein CiA-301-
Slave: NMT, Heartbeat (`0x700+id`), SDO-Server (`0x600+id` -> `0x580+id`,
expedited + segmentiert), 4 TPDO / 2 RPDO, EMCY (`0x80+id`). **Jeder
Datenpunkt i ist Objekt `0x2000+i` (Sub 0)**, die Anzahl steht in `0x2FFF`,
und `0x3000+i` liefert einen Descriptor-Record (Sub 1 Name, Sub 2 Typcode,
Sub 3 Zugriff) — ein Master kann sein Objektverzeichnis ohne EDS direkt vom
Geraet lernen. Defaults: Node-ID 3, 250 kbit/s, Heartbeat 1 s
(`Can_Node_Id`, `Can_Bitrate`, `Can_Heartbeat_Ms`, `Can_Enabled`).
Zusaetzlich erzeugt der Firmware-Build `docs/canopen/fountainer.eds` und
`fountainer_od.json` aus `dp_list.def`.

Der Index eines Datenpunkts haengt an seiner Position in `dp_list.def` und
damit an der Firmware-Version. Die Indizes in den Mitschnitten unten gelten
fuer 4.40.1 (126 Datenpunkte); in 4.45.2 (124) liegt z. B.
`Fon_Current_Pressure` auf `0x2017` statt `0x2019`, `Fon_Sensor_Voltage_mV`
auf `0x2018`, `Fon_Max_Pressure` auf `0x202F`, `Network_Password` auf `0x204A`.
Deshalb immer per Name ueber die Discovery zugreifen und nach einem
Firmware-Update den Katalog-Cache `od_cache.txt` loeschen.

Sample: [`samples/canopen_cpp/canopen_sdo.cpp`](samples/canopen_cpp/canopen_sdo.cpp)
— ein eigenstaendiges C++17-Programm ohne Fremdbibliothek (roher
SocketCAN), das den Katalog per Discovery lernt und typisiert liest/schreibt.

```bash
# auf dem Pi (can0 ist per systemd-Unit fountainer-can0 hochgefahren)
g++ -O2 -std=c++17 -o canopen_sdo canopen_sdo.cpp
./canopen_sdo info                                   # Identitaet 0x1018, Name, SW, Heartbeat
./canopen_sdo list | head                            # Katalog (Discovery 0.8 s, danach od_cache.txt)
./canopen_sdo read Fon_Current_State Fon_Relay_Output Device_Serial_Number
./canopen_sdo write Fon_Max_Pressure 3.8             # -> SDO abort 0x06090030 bei Bereichsfehler
./canopen_sdo pump on                                # Fon_Pump_Command = 1
./canopen_sdo nmt start && ./canopen_sdo monitor 10  # TPDO1..4, Heartbeat, EMCY
./canopen_sdo bench 60 --jsonl can.jsonl --toggle 10:on,55:off   # Stresslast
```

**Begriffe:** CANopen benennt die SDO-Richtung aus Sicht des *Slaves*:
**SDO Upload** = der Master liest ein Objekt (der Slave "laedt hoch"),
**SDO Download** = der Master schreibt. Bei Prozessdaten heisst es **TPDO**
(Transmit-PDO: der Slave sendet, z. B. Druck/Zustand zyklisch oder bei
Aenderung) und **RPDO** (Receive-PDO: der Slave empfaengt, z. B.
`Fon_Fault_Ack`). "transmit/receive" ist die Ebene der CAN-Frames
(SocketCAN `write()`/`read()`). Das Sample folgt dieser Konvention:
`sdo_upload()`/`sdo_download()` sind die Protokollprimitive, darueber
liegen typisierte Leser (`read_f32`, `read_u32`, `read_i32`, `read_str`)
und `read()`/`write()` per Datenpunktname.

Kern des Zugriffs (gekuerzt aus `canopen_sdo.cpp`):

```cpp
// Socket auf can0, Filter auf die COB-IDs des Knotens (SDO-Antwort, TPDO1-4, HB, EMCY)
int fd = socket(PF_CAN, SOCK_RAW, CAN_RAW);
ifreq ifr{}; std::strncpy(ifr.ifr_name, "can0", IFNAMSIZ - 1); ioctl(fd, SIOCGIFINDEX, &ifr);
sockaddr_can addr{AF_CAN, ifr.ifr_ifindex}; bind(fd, (sockaddr*)&addr, sizeof addr);

// SDO-Upload (Master liest): Request 0x600+Node = [0x40, idx_lo, idx_hi, sub, 0,0,0,0]
// Antwort 0x580+Node: 0x4F/0x4B/0x47/0x43 (1..4 Byte expedited in Byte 4..7),
// 0x41 = segmentiert (Strings, U64), 0x80 = Abort mit Fehlercode in Byte 4..7
std::vector<std::uint8_t> sdo_upload(std::uint16_t index, std::uint8_t sub);

// SDO-Download (Master schreibt, 1..4 Byte): cs = 0x23 | ((4-n) << 2); Antwort 0x60
void sdo_download(std::uint16_t index, std::uint8_t sub, const std::uint8_t* d, std::size_t n);

// Katalog vom Geraet lernen: 0x2FFF = Anzahl, 0x3000+i = {Name, Typcode, Zugriff}
int count = to_u64(sdo_upload(0x2FFF, 0), 2);
for (int i = 0; i < count; ++i)
    od[str(sdo_upload(0x3000 + i, 1))] = Entry{0x2000 + i, sdo_upload(0x3000 + i, 2)[0], sdo_upload(0x3000 + i, 3)[0]};
// Typcodes: 0 BOOL 1 U8 2 U16 3 U32 4 U64 5 I8 6 I16 8 F32 9 ENUM 10 STR, alles little-endian
```

**Konkrete Beispiele** (`./canopen_sdo demo`, Auszug aus `run_demo()`):

```cpp
// Drucksensor: F32 in bar (Objekt 0x2019 in 4.40.1, 0x2017 in 4.45.2), gefilterter Druck, Sensorspannung U32 mV
float bar  = m.read_f32("Fon_Current_Pressure");
float filt = m.read_f32("Fon_Pressure_Filtered");
std::uint32_t mv = m.read_u32("Fon_Sensor_Voltage_mV");

// CPU-Temperatur des ESP32-S3 (F32 Grad C, Objekt 0x2004) und Auslastung (U8 %)
float temp = m.read_f32("System_Temperature");
std::uint32_t load = m.read_u32("System_Utilization");

// Systemwerte: Uptime U32 s, freier Heap U32 B, WLAN-RSSI I8 dBm
std::uint32_t up = m.read_u32("System_Uptime");
std::uint32_t heap = m.read_u32("System_Memory_Free");
std::int32_t rssi = m.read_i32("System_RSSI");

// Pumpe: Zustand ENUM (1 Off 2 On 3 Auto 4 Manual 5 Fehler), Relais BOOL, Fehlercode U8
std::uint32_t state = m.read_u32("Fon_Current_State");
bool relay = m.read_u32("Fon_Relay_Output") != 0;

// Identitaet: Strings kommen segmentiert (2 Round-Trips), U64 als 8 Byte
std::string sw = m.read_str("Device_SW_Version");

// Konfiguration schreiben = SDO-Download; der Slave validiert und persistiert (NVS)
m.write("Fon_Event_Label", "3");                       // ok, Readback 3
try { m.write("Fon_Max_Pressure", "99"); }             // -> SDO abort 0x06090030 (out of range)
catch (const SdoError& e) { std::puts(e.what()); }

// Pumpe steuern: Fon_Pump_Command (U8) 1 On, 2 Off, 3 Auto, 4 Manual, 5 Restart
std::uint8_t on = 1; m.sdo_download(m.entry("Fon_Pump_Command").index, 0, &on, 1);

// Prozessdaten ohne Polling: NMT Operational (0x000 [0x01, node]) -> TPDO1 auf 0x180+node
// = F32 Druck | U8 Zustand | U8 Relais | U8 Fehlercode (7 Byte), bei Aenderung + mind. 1x/s
m.on_async = [&](const can_frame& fr) { Tpdo1 t{}; if (decode_tpdo1(fr, m.node(), t)) /* ... */; };
m.nmt(0x01);  while (...) m.pump(200);  m.nmt(0x80);   // zurueck nach Pre-Operational
```

Ausgabe gegen FNT-000003 (Firmware 4.40.1, Drucksimulation 2,5 bar aktiv,
kein Sensor angeschlossen):

```
$ ./canopen_sdo demo
Druck            2.50 bar (gefiltert 2.50 bar, Sensor 71 mV)
CPU-Temperatur   35.2 C, Auslastung 4 %
Uptime           5820 s (1 h 37 min)
Heap frei        81368 B (Minimum 31120 B, groesster Block 31744 B)
WLAN             RSSI -86 dBm, Link-Score 11
Pumpe            Zustand 5 (Fehler), Relais aus, Fehlercode 1
Geraet           4.40.1, HW HW2.0, Serial 00464E5400000003
Fon_Event_Label  geschrieben, Readback 3
Fon_Max_Pressure=99 -> abgelehnt: SDO abort 0x06090030 value out of range (0x2031:0)
TPDO1 3 s mithoeren (NMT start):
  TPDO1  2.50 bar  state=5 relay=0 fault=1
  TPDO1  2.50 bar  state=5 relay=0 fault=1
  TPDO1  2.50 bar  state=5 relay=0 fault=1
```

Dieselben Zugriffe auf dem Bus (`candump can0`), Node 3, Firmware 4.40.1:

```
603  [8]  40 19 20 00 00 00 00 00     SDO-Upload-Request  0x2019:0 (Fon_Current_Pressure)
583  [8]  43 19 20 00 00 00 20 40     Antwort: 4 Byte expedited, F32 LE 0x40200000 = 2.5 bar
603  [8]  40 1A 20 00 00 00 00 00     0x201A:0 Fon_Sensor_Voltage_mV
583  [8]  43 1A 20 00 47 00 00 00     U32 = 0x47 = 71 mV
603  [8]  40 04 20 00 00 00 00 00     0x2004:0 System_Temperature
583  [8]  43 04 20 00 CD CC 0C 42     F32 0x420CCCCD = 35.2 C
603  [8]  40 05 20 00 00 00 00 00     0x2005:0 System_Utilization
583  [8]  4F 05 20 00 04 00 00 00     1 Byte expedited (0x4F), U8 = 4 %
000  [2]  01 03                       NMT Start Node 3 -> Operational
183  [7]  00 00 20 40 05 00 01        TPDO1: 2.5 bar, Zustand 5, Relais 0, Fehler 1
703  [1]  05                          Heartbeat: Operational
```

Weitere Kommandos des Samples: `info`, `list`, `read NAME...`, `write NAME WERT`,
`pump on|off|auto|manual|restart`, `nmt start|stop|preop|reset`, `monitor SEK`,
`bench SEK [--jsonl F] [--toggle T:on,...]` (Stresslast). Erste Ausgabe von
`info`/`read`:

```
node 3 on can0
  name       Fountainer
  hw/sw      HW2.0 / 4.40.1
  product    0x464E5400
  heartbeat  1000 ms
  datapoints 126
Device_Serial_Number         = 00464E5400000003
FEHLER: SDO abort 0x06010001 write-only object (read refused) (0x204C:0)   <- Network_Password
```

Alternative ohne C++: der Python-Master `fountainer_can_master_linux`
(`fcm scan|info|read|write|pdo-map|monitor|bench`, API `FountainerMaster`).
Zwei SDO-Clients gleichzeitig am selben Knoten sind zu vermeiden (die
Antworten sind nicht unterscheidbar).

Wertebereiche und Semantik aller Datenpunkte: `fountainer_firmware/docs/Datapoints.md`;
CANopen-Details: `fountainer_firmware/docs/CANopen.md`. Wie die Frames physisch
auf dem Bus aussehen (Heartbeat, TPDO1/3, SDO-Request/-Response bitgenau
dekodiert, Pegel CAN_H/CAN_L, 4-µs-Bits): [`doku/CAN_Signale.md`](doku/CAN_Signale.md)
mit Oszilloskop-Aufnahmen vom 2026-09-23.

<p align="center"><img src="resources/oszilloskop.png" alt="SDO-Anfrage auf dem Bus" width="70%"></p>

*Abbildung 8: Oszilloskop-Aufnahme einer SDO-Upload-Anfrage des Masters an
Node 3 (Objekt 0x200B): Pegel CAN_H/CAN_L gegen GND, Differenzsignal und
bitgenaue Dekodierung des Frames bei 4 µs Bitzeit (250 kbit/s). Tektronix
MSO2002B, Prototyp mit TJA1051-Transceiver, Raspberry Pi mit MCP2515/MCP2562
als Master.*

---

## 5. Stresstest: alle Wege gleichzeitig, Ausgang bleibt steuerbar

Plan: [`stresstest/PLAN.md`](stresstest/PLAN.md). Ausfuehrung:

```bash
bash samples/cpp_local/build_docker.sh                       # einmal
scp samples/canopen_cpp/canopen_sdo.cpp pi@192.168.1.81:~/fountainer_project/canopen_cpp/ && ssh ... g++ ...
bash stresstest/run_stress.sh [--quick]                      # Ergebnisse: stresstest/results/<datum>/
```

Drei Laeufe am 2026-09-23 (Smoke auf 4.40.0, Volllauf auf 4.40.0, Volllauf
auf 4.40.1 nach dem Fix), Details und Rohdaten in
[`stresstest/results/2026-09-23_stresstest.md`](stresstest/results/2026-09-23_stresstest.md).

**Ergebnis (Volllauf auf 4.40.1, `results/2026-09-23_1050/`)**

| | Web (REST -> Server -> WSS) | C++ lokal (WSS 4443) | CAN (SDO/TPDO) |
|---|---|---|---|
| Volllast 270 s, alle drei parallel | 1410 Reads, 63 Writes, 0 Fehler; avg 38 / p95 70 ms | 873 Reads, 52 Writes, 0 Fehler, 0 Disconnects; avg 33 / p95 45 ms | 207 896 Reads (770/s), 53 Writes, 0 Fehler; avg 1,3 / p95 1,6 ms |
| Ausgang schalten (6x, reihum Web/C++/CAN) | 6/6 `applied`; neuer Relaiszustand auf allen Wegen in <= 1,1 s sichtbar (Kriterium 10 s) | | |
| Churn 20x connect/read/disconnect unter Last | – | 20/20 ok, Zyklus 3,1-3,9 s (mTLS auf dem ESP32) | – |
| Geraet | kein Reboot, Heap-Tiefstand 31,1 kB (mTLS-Handshakes), keine Fragmentierung, `Can_Bus_Errors` 0 | | |

**Befunde und Massnahmen**

| # | Befund | Status |
|---|---|---|
| B1 | Firmware: `set_state On` aus Cloud/lokal latchte sporadisch sofort Fehler 3 (Max-Runtime): Zyklus-Zeitstempel aelter als `pump_start_ms` des Remote-Requests -> vorzeichenloser Unterlauf der Laufzeit. CAN-Pfad nie betroffen. | **behoben** in 4.40.1 (`run_ms()` + Zeitstempel unter der Sperre, Host-Regressionstest), per OTA auf FNT-000003 |
| B2 | C++-Framework: `generated.hpp` veraltet (104 statt 126 Datenpunkte) | **behoben** (neu generiert; inzwischen 124 Datenpunkte passend zu Firmware 4.45.2) |
| B3 | CAN-Sample: U64 ueber `double` dekodiert (Seriennummer falsch) | **behoben** |
| B4 | Web-Pfad: sporadische HTTP 504 (Geraet antwortet nicht in 5 s) bei WLAN-Link-Score 0 des Prototyps; 5x in 60 s direkt nach einem Reboot, sonst 0 | offen (Umgebung): Aufruf wiederholen, WLAN-Position verbessern |
| B5 | Lokaler Pfad: 1/20 mTLS-Handshake-Timeout unter Web+CAN-Last (Lauf 2), naechster Versuch ok; Lauf 3: 20/20 | offen (bekanntes Latecomer-Verhalten), kein Slot-Leak |

<p align="center"><img src="resources/testlauf.jpg" alt="Testlauf" width="70%"></p>

*Abbildung 9: Testlauf am Labortisch: der Prototyp wird mit 24 V versorgt, der
SSR-Ausgang treibt eine Test-LED, die CAN-Klemme ist mit dem Raspberry-Pi-Master
verbunden, Oszilloskop-Tastkoepfe liegen an CAN_H/CAN_L, USB-C dient zum
Flashen und als serielle Konsole.*

## License

Apache License 2.0, siehe [LICENSE](LICENSE) und [NOTICE](NOTICE) — dieselbe
Lizenz wie `fountainer_firmware`, `fountainer_server` und
`fountainer_client_framework`. Die Software wird ohne Gewaehrleistung
bereitgestellt; "Melowsyne" und "Fountainer" sind Namen der Melowsyne
Unipessoal Lda, fuer die die Lizenz keine Markenrechte einraeumt.

Autor: Sascha G. Eurich (<se@melowsyne.com>), Melowsyne Unipessoal Lda.
