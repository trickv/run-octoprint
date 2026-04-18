FROM octoprint/octoprint:latest

RUN apt-get update \
 && apt-get install -y --no-install-recommends prusa-slicer \
 && rm -rf /var/lib/apt/lists/*

# Wrapper for OctoPrint-Slic3r: PrusaSlicer's --help output contains "trace" inside the
# --loglevel help text ("5:trace"), which the plugin false-matches as a debug log line
# and then crashes on. Strip that line when --help is requested; otherwise pass through.
COPY slic3r-wrapper.sh /usr/local/bin/slic3r
RUN chmod +x /usr/local/bin/slic3r
