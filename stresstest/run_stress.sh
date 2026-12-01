#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Melowsyne Unipessoal Lda
# Author: Sascha G. Eurich <se@melowsyne.com>
#
# run_stress.sh — fuehrt den Stresstest aus PLAN.md aus (Phasen P0..P6) und
# legt alle Rohdaten unter results/<zeitstempel>/ ab.
#
#   bash run_stress.sh [--quick]           # --quick: Phasen verkuerzt (Smoke)
#
# Voraussetzungen: C++-Programme gebaut (samples/cpp_local/build_docker.sh),
# canopen_sdo auf dem Pi unter ~/fountainer_project/canopen_cpp, SSH-Zugang
# zum Pi (PI_SSH/PI_SCP ueberschreibbar, Default: ssh/scp pi@192.168.1.81).
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
PROJ="$(cd "$HERE/.." && pwd)"
WEB="$PROJ/samples/web/web_api_client.py"
RUN="$PROJ/samples/cpp_local/run_docker.sh"
CFG="/proj/samples/cpp_local/client.fnt-000003.json"
DEV="${DEVICE:-esp32-94a990ddc1a8}"
URL="${SERVER_URL:-http://localhost:8010}"
PI_SSH="${PI_SSH:-ssh pi@192.168.1.81}"
PI_SCP="${PI_SCP:-scp}"
PI_HOST="${PI_HOST:-pi@192.168.1.81}"
PI_BIN="~/fountainer_project/canopen_cpp/canopen_sdo"

[ "$DEV" = "esp32-a1b2c3d4e5f6" ] && { echo "Produktionspumpe ist tabu"; exit 2; }

P1=60; P2=60; P3=60; P4=270; P5_CHURN=20; P5=60
if [ "${1:-}" = "--quick" ]; then P1=15; P2=15; P3=15; P4=60; P5_CHURN=3; P5=15; fi
TOG_WEB="0:On,135:Off"; TOG_CPP="45:off,180:on"; TOG_CAN="90:on,225:off"
[ "${1:-}" = "--quick" ] && { TOG_WEB="0:On"; TOG_CPP="10:off"; TOG_CAN="20:on"; }

OUT="$HERE/results/$(date +%Y-%m-%d_%H%M)"
mkdir -p "$OUT"; cd "$OUT"
log() { echo "[$(date +%H:%M:%S)] $*" | tee -a run.log; }
web() { python3 "$WEB" --url "$URL" --device "$DEV" "$@"; }
snapshot() {   # $1 = dateiname
    web read System_Uptime System_Min_Memory_Free System_Largest_Free_Block System_Min_Stack_Free \
        Fon_Current_State Fon_Relay_Output Fon_Fault_Code Can_Bus_Errors Can_Bus_Off_Count \
        Can_Sdo_Count Can_Rx_Frames Can_Tx_Frames Can_Emcy_Count Net_Link_Score Log_Dropped \
        Fon_Pressure_Manual > "$1" 2>&1 || log "snapshot $1 FEHLER"
}

log "Stresstest -> $OUT  (Geraet $DEV)"

# ---- Uhren-Offset VM - Pi (Pi-Zeitstempel werden in analyze.py korrigiert) ----
T0=$(date +%s%3N); TP=$($PI_SSH 'date +%s%3N'); T1=$(date +%s%3N)
echo $(( (T0 + T1) / 2 - TP )) > pi_offset_ms
log "Pi-Uhr-Offset: $(cat pi_offset_ms) ms (RTT $((T1 - T0)) ms)"

# ---- P0 Baseline ---------------------------------------------------------------
log "P0 Baseline"
snapshot p0_baseline.json
$PI_SSH "$PI_BIN info" > p0_can_info.txt 2>&1 || log "P0 can info FEHLER"
cat p0_baseline.json | tr -d '\n' | tee -a run.log; echo

# ---- Vorbereitung Ausgang: Drucksimulation, Fehler quittieren, Manual --------------
log "Vorbereitung: Fon_Pressure_Manual=1, Fon_Pressure_Value=2.5, Dry_Run_Min_Rise=0, Fault_Ack, set_state Manual"
# Fon_Dry_Run_Min_Rise=0: die konstante Simulationsdruck-Kurve wuerde sonst nach
# Fon_Dry_Run_Detect_Time (30 s) als Trockenlauf (Fehler 4) gelatcht.
web write Fon_Pressure_Manual=true Fon_Pressure_Value=2.5 Fon_Dry_Run_Min_Rise=0 > prep_1.json 2>&1
sleep 1
web write Fon_Fault_Ack=1 > prep_2.json 2>&1
sleep 1
web command set_state Manual > prep_3.json 2>&1
sleep 2
web read Fon_Current_State Fon_Relay_Output Fon_Fault_Code | tr -d '\n' | tee -a run.log; echo

# ---- P1 Web allein ------------------------------------------------------------------
log "P1 Web-Einzellast ${P1}s"
python3 "$HERE/stress_web.py" --url "$URL" --device "$DEV" --seconds $P1 --workers 3 \
    --jsonl web_p1.jsonl > p1_web.summary.json 2>&1; log "P1 rc=$?"

# ---- P2 C++ lokal allein ------------------------------------------------------------------
log "P2 C++-Einzellast ${P2}s"
bash "$RUN" stress_local "$CFG" $P2 --jsonl /proj/stresstest/results/$(basename "$OUT")/cpp_p2.jsonl \
    > p2_cpp.summary.json 2>&1; log "P2 rc=$?"

# ---- P3 CAN allein ----------------------------------------------------------------------------
log "P3 CAN-Einzellast ${P3}s"
$PI_SSH "cd ~/fountainer_project/canopen_cpp && rm -f can_p3.jsonl && ./canopen_sdo bench $P3 --jsonl can_p3.jsonl" \
    > p3_can.summary.json 2>&1; log "P3 rc=$?"
$PI_SCP "$PI_HOST:~/fountainer_project/canopen_cpp/can_p3.jsonl" . 2>/dev/null

# ---- P4 Volllast + Ausgang -----------------------------------------------------------------------
log "P4 Volllast ${P4}s mit Ausgangs-Fahrplan (Web $TOG_WEB | C++ $TOG_CPP | CAN $TOG_CAN)"
$PI_SSH "cd ~/fountainer_project/canopen_cpp && rm -f can_p4.jsonl && ./canopen_sdo bench $P4 --jsonl can_p4.jsonl --toggle $TOG_CAN" \
    > p4_can.summary.json 2>&1 &
PID_CAN=$!
bash "$RUN" stress_local "$CFG" $P4 --jsonl /proj/stresstest/results/$(basename "$OUT")/cpp_p4.jsonl --toggle "$TOG_CPP" \
    > p4_cpp.summary.json 2>&1 &
PID_CPP=$!
sleep 4                                   # C++/CAN sind verbunden, dann Web mit t=0-Toggle
python3 "$HERE/stress_web.py" --url "$URL" --device "$DEV" --seconds $P4 --workers 3 \
    --jsonl web_p4.jsonl --toggle "$TOG_WEB" > p4_web.summary.json 2>&1; log "P4 web rc=$?"
wait $PID_CPP; log "P4 cpp rc=$?"
wait $PID_CAN; log "P4 can rc=$?"
$PI_SCP "$PI_HOST:~/fountainer_project/canopen_cpp/can_p4.jsonl" . 2>/dev/null

# ---- P5 Churn C++ unter Web+CAN-Last -------------------------------------------------------------
log "P5 Churn ${P5_CHURN}x C++ connect/disconnect unter Web+CAN-Last (${P5}s)"
$PI_SSH "cd ~/fountainer_project/canopen_cpp && rm -f can_p5.jsonl && ./canopen_sdo bench $P5 --jsonl can_p5.jsonl" \
    > p5_can.summary.json 2>&1 &
PID_CAN=$!
python3 "$HERE/stress_web.py" --url "$URL" --device "$DEV" --seconds $P5 --workers 3 \
    --jsonl web_p5.jsonl > p5_web.summary.json 2>&1 &
PID_WEB=$!
sleep 2
bash "$RUN" stress_local "$CFG" 0 --churn $P5_CHURN --jsonl /proj/stresstest/results/$(basename "$OUT")/cpp_p5.jsonl \
    > p5_cpp.summary.json 2>&1; log "P5 churn rc=$?"
wait $PID_WEB; wait $PID_CAN
$PI_SCP "$PI_HOST:~/fountainer_project/canopen_cpp/can_p5.jsonl" . 2>/dev/null

# ---- P6 Nachlauf + Aufraeumen --------------------------------------------------------------------------
log "P6 Nachlauf"
web command set_state Off > p6_off.json 2>&1
sleep 2
snapshot p6_after.json
cat p6_after.json | tr -d '\n' | tee -a run.log; echo
web write Fon_Pressure_Manual=false Fon_Dry_Run_Min_Rise=100 > p6_cleanup.json 2>&1
$PI_SSH "$PI_BIN nmt preop" >/dev/null 2>&1
$PI_SSH "$PI_BIN read Fon_Current_State Fon_Relay_Output Can_Bus_Errors" >> run.log 2>&1

python3 "$HERE/analyze.py" "$OUT" > analysis.md 2>&1
log "fertig: $OUT/analysis.md"
