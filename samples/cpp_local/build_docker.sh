#!/usr/bin/env bash
# Baut local_access + stress_local im Docker-Image des Client-Frameworks
# (fountainer_client: Boost/OpenSSL/nlohmann vorhanden). Build-Ordner ist das
# Named Volume fproj_build (CIFS-Share verliert Exec-Bits).
#   bash build_docker.sh
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
WS="$(cd "$HERE/../../.." && pwd)"
docker run --rm --entrypoint bash \
    -v "$WS/fountainer_client_framework:/app" \
    -v "$WS/fountainer_project:/proj" \
    -v fproj_build:/build \
    fountainer_client -c "
        cmake -S /proj/samples/cpp_local -B /build -DFOUNTAINER_FRAMEWORK_DIR=/app -DCMAKE_BUILD_TYPE=Release >/dev/null &&
        cmake --build /build -j\$(nproc) --target local_access stress_local"
