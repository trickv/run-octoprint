# run-octoprint

OctoPrint-in-Docker on a Raspberry Pi, managed as a `docker-compose` stack.

Built to replace an aging OctoPi image (Debian 10) on an Ender 3 Pro V2 setup, while keeping the same
data, plugins, webcams, and workflow. Opinionated choices live in the files — this README is a map.

## Stack

Four services in [`docker-compose.yml`](./docker-compose.yml):

| service | port | notes |
|---|---|---|
| `octoprint` | 80 | Custom image: `octoprint/octoprint:latest` + `prusa-slicer` baked in. Binds `/dev` for hot-plug serial + video. |
| `webcam1` | 8080 | `mjpg-streamer` built from source, pinned to `/dev/video0`. |
| `webcam2` | 8081 | Same image, pinned to `/dev/video2`. |
| `watchtower` | — | `nickfedor/watchtower`, label-enabled, lifecycle hooks on. |

## Deploy

On the Pi, after cloning:

```sh
cp .env.example .env    # fill in OCTOPRINT_API_KEY (bootstrap will do it for you if .env is missing and config.yaml has the key)
./bootstrap.sh
```

`bootstrap.sh` is idempotent:

- Installs `docker.io` + `docker-compose` if missing.
- Seeds `./octoprint/` (the basedir) from a pre-existing `~/.octoprint` if the target is empty.
- Patches `config.yaml` for the docker environment (webcam URLs, slicer path, drops host-level sudo commands).
- Syncs the 24 generated slicing profiles into `./octoprint/slicingProfiles/slic3r/`.
- Refuses to run if `/api/job` reports a print in progress — restarting containers mid-print is bad.
- Builds + starts the stack.

After first boot, install plugins:

```sh
./install-plugins.sh
```

This `pip install`s a curated set of plugins into the running OctoPrint container and restarts it.

## Serial device hot-plug

OctoPrint's serial device disappears when the printer powers off. Instead of `devices:` (which
fails at container start if the device is missing), the container bind-mounts `/dev` and uses
`device_cgroup_rules` for tty + video majors. When the printer powers back on, the device
re-appears inside the container automatically and OctoPrint's auto-connect picks it up.

## Slicer

The OctoPrint-Slic3r plugin is used with **PrusaSlicer** as the backing binary (Slic3r classic is
abandoned; PrusaSlicer ships with sane Ender 3 profiles and has a compatible CLI).
[`octoprint-image/Dockerfile`](./octoprint-image/Dockerfile) installs `prusa-slicer` from apt.

### The wrapper

PrusaSlicer's `--help` output contains the string `5:trace` inside the `--loglevel` help text.
OctoPrint-Slic3r's version detection naively `find()`s `trace` anywhere in help, assumes it's a
timestamped log line, grabs stderr instead (which is `None`), and crashes on
`None.startswith(...)` — and then "catches" that crash with Python 2 syntax (`except e:`) that is
broken in Python 3. Net effect: silent slicing failure with a near-empty output file.

[`octoprint-image/slic3r-wrapper.sh`](./octoprint-image/slic3r-wrapper.sh) is a thin shell wrapper
installed as `/usr/local/bin/slic3r`. When invoked with just `--help`, it strips the
`--loglevel` line before returning; otherwise it passes through to `prusa-slicer`. That's the
minimal patch that makes the plugin's detection succeed without forking the plugin.

### Slicing profiles

Twenty-four profiles in [`slicing-profiles/`](./slicing-profiles), named
`PLA{200|210|220}_{raft|skirt}_{20|100}fill_{no|all}supp.profile`. Generated from
[`generate.py`](./slicing-profiles/generate.py) — edit the base, regenerate all 24.
`fill_pattern` differs by density because `grid` errors out at 100% (`rectilinear` is used there).

## Watchtower print gating

Watchtower runs lifecycle hooks inside each managed container before applying an update.
[`lifecycle/pre-update.sh`](./lifecycle/pre-update.sh) is mounted into all three non-watchtower
services. It queries `http://octoprint:5000/api/printer`; if the printer flags say
`printing/paused/cancelling/resuming`, the hook exits `1` and Watchtower defers the update to
the next cycle. On any error (including `409` from a powered-off printer), it exits `0` —
OctoPrint being offline must not block its own recovery update.

## What's *not* in this repo

- `.env` with the API key.
- `./octoprint/` (the OctoPrint basedir — config, users, uploads, timelapses).

Both are `.gitignore`d. Don't commit them.

## Caveats

- `prusa-slicer` 2.3.0 (from Debian stable) is older than current upstream. Works, but missing
  newer features. Upgrading means pulling from Debian testing/unstable or building from source.
- The OctoPrint container runs as root. This is how the upstream image is configured and is
  what makes tty + video passthrough easy without group fiddling.
- OctoPrint 1.13.0 will remove the global API key we rely on. At that point switch to per-user
  API keys via the AppKeys plugin.
