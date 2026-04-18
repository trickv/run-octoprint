#!/usr/bin/env python3
# Watchtower pre-update hook: defer update while OctoPrint is busy.
# Exit 0 allows update, exit 1 defers to next cycle.
import json, os, sys, urllib.request

api_key = os.environ.get("OCTOPRINT_API_KEY", "")
api_url = os.environ.get("API_URL", "http://octoprint:5000/api/printer")
if not api_key:
    sys.exit(0)
try:
    req = urllib.request.Request(api_url, headers={"X-Api-Key": api_key})
    with urllib.request.urlopen(req, timeout=5) as r:
        flags = json.loads(r.read())["state"]["flags"]
except Exception as e:
    print(f"pre-update: OctoPrint unreachable ({e}), allowing update")
    sys.exit(0)
if any(flags.get(k) for k in ("printing", "paused", "cancelling", "resuming")):
    print("pre-update: OctoPrint busy, deferring update")
    sys.exit(1)
sys.exit(0)
