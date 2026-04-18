#!/usr/bin/env bash
# Installs OctoPrint plugins into the running container via pip, then restarts it.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
CONTAINER=${CONTAINER:-octoprint}
DOCKER="docker"
docker info >/dev/null 2>&1 || DOCKER="sudo docker"

plugins=(
  "https://github.com/cp2004/OctoPrint-AutoLoginConfig/archive/master.zip"
  "https://github.com/SimplyPrint/OctoPrint-Creality2xTemperatureReportingFix/archive/master.zip"
  "https://framagit.org/razer/octoprint_z_probe_offset/-/archive/latest/octoprint_z_probe_offset-latest.zip"
  "https://github.com/OctoPrint/OctoPrint-MQTT/archive/master.zip"
  "https://github.com/OctoPrint/OctoPrint-Slic3r/archive/master.zip"
  "https://github.com/jneilliii/OctoPrint-BLTouch/archive/master.zip"
  "https://github.com/BillyBlaze/OctoPrint-TouchUI/archive/master.zip"
)

for url in "${plugins[@]}"; do
  echo ">>> Installing $url"
  $DOCKER exec -u root "$CONTAINER" pip install --no-cache-dir "$url"
done

echo ">>> Restarting $CONTAINER"
$DOCKER compose -f "$HERE/docker-compose.yml" restart "$CONTAINER"
