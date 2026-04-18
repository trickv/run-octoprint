#!/usr/bin/env bash
# Runs ON octopi. Installs docker if missing, seeds ./octoprint/ from old home,
# patches config.yaml, writes .env, and launches the stack.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
OLD=/home/trick/old-octopi-debian10-home/pi/.octoprint
DATA="$HERE/octoprint"

if ! command -v docker >/dev/null 2>&1; then
  echo ">>> Installing docker + compose..."
  sudo apt-get update
  sudo apt-get install -y docker.io docker-compose-v2 python3-yaml
  sudo usermod -aG docker "$USER"
  echo ">>> User added to 'docker' group. You may need to log out/in; this script uses sudo as a fallback."
fi

if [ ! -d "$DATA" ] || [ -z "$(ls -A "$DATA" 2>/dev/null || true)" ]; then
  echo ">>> Seeding $DATA from $OLD ..."
  mkdir -p "$DATA"
  cp -a "$OLD/." "$DATA/"
fi

echo ">>> Patching config.yaml for docker environment..."
python3 "$HERE/patch-config.py" "$DATA/config.yaml"

echo ">>> Syncing Slic3r profiles..."
mkdir -p "$DATA/slicingProfiles/slic3r"
install -m 644 "$HERE"/slicing-profiles/PLA*.profile "$DATA/slicingProfiles/slic3r/"

if [ ! -f "$HERE/.env" ]; then
  echo ">>> Writing .env with API key from config.yaml..."
  KEY=$(python3 -c "import yaml,sys; print(yaml.safe_load(open(sys.argv[1]))['api']['key'])" "$DATA/config.yaml")
  printf 'OCTOPRINT_API_KEY=%s\n' "$KEY" > "$HERE/.env"
fi

DOCKER="docker"
if ! docker info >/dev/null 2>&1; then
  DOCKER="sudo docker"
fi

echo ">>> Refusing to rebuild/redeploy if a print is in progress..."
KEY=$(grep '^OCTOPRINT_API_KEY=' "$HERE/.env" 2>/dev/null | cut -d= -f2 || true)
if [ -n "${KEY:-}" ]; then
  python3 - "$KEY" <<'PY'
import json, sys, urllib.request
try:
    req = urllib.request.Request("http://localhost:80/api/job",
                                 headers={"X-Api-Key": sys.argv[1]})
    with urllib.request.urlopen(req, timeout=5) as r:
        job = json.loads(r.read())
    state = (job.get("state") or "").lower()
    if any(s in state for s in ("printing", "paused", "cancelling", "resuming")):
        print(f"ABORT: a print is in progress ({job.get('state')}). Wait for it to finish.", file=sys.stderr)
        sys.exit(2)
except Exception:
    pass  # OctoPrint not running yet or unreachable — safe to build
PY
fi

echo ">>> Building images..."
$DOCKER compose -f "$HERE/docker-compose.yml" build

echo ">>> Starting stack..."
$DOCKER compose -f "$HERE/docker-compose.yml" up -d

echo ">>> Done. OctoPrint should be reachable at http://octopi/"
