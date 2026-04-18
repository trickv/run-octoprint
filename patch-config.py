#!/usr/bin/env python3
"""Adjust migrated OctoPrint config.yaml for the dockerized setup.

- Point classicwebcam at the mjpg-streamer containers (ports 8080/8081).
- Drop server.commands (host-level sudo commands don't apply inside the container).
- Point the Slic3r plugin at /usr/local/bin/slic3r (symlink → prusa-slicer in the container).
- Set a sensible default slicing profile.
"""
import sys, pathlib, yaml

path = pathlib.Path(sys.argv[1])
cfg = yaml.safe_load(path.read_text()) or {}

plugins = cfg.setdefault("plugins", {})
cw = plugins.setdefault("classicwebcam", {})
cw["stream"] = "http://octopi.local:8080/?action=stream"
cw["snapshot"] = "http://octopi.local:8080/?action=snapshot"
cw.setdefault("_config_version", 1)

multicam = plugins.setdefault("multicam", {})
multicam["multicam_profiles"] = [
    {
        "name": "Primary",
        "URL": "http://octopi.local:8080/?action=stream",
        "snapshot": "http://octopi.local:8080/?action=snapshot",
        "flipH": True, "flipV": True, "rotate90": True,
        "streamRatio": "4:3",
        "isButtonEnabled": "true",
    },
    {
        "name": "Secondary",
        "URL": "http://octopi.local:8081/?action=stream",
        "snapshot": "http://octopi.local:8081/?action=snapshot",
        "flipH": False, "flipV": False, "rotate90": False,
        "streamRatio": "4:3",
        "isButtonEnabled": "true",
    },
]

cfg.get("server", {}).pop("commands", None)

slic3r = plugins.setdefault("slic3r", {})
slic3r["slic3r_engine"] = "/usr/local/bin/slic3r"
slic3r.setdefault("debug_logging", False)

slicing = cfg.setdefault("slicing", {})
slicing.setdefault("defaultSlicer", "slic3r")
slicing.setdefault("defaultProfiles", {})["slic3r"] = "PLA220_skirt_20fill_nosupp"

path.write_text(yaml.safe_dump(cfg, default_flow_style=False, sort_keys=False))
print(f"patched {path}")
