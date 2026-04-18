#!/bin/sh
# Wrapper around prusa-slicer to fix OctoPrint-Slic3r plugin's help parser:
# the plugin looks for "trace" in --help output and assumes a log prefix line.
# PrusaSlicer's --loglevel help text literally contains "5:trace", causing a false match.
# When the only arg is --help, drop the --loglevel line so the plugin parses correctly.
if [ $# -eq 1 ] && [ "$1" = "--help" ]; then
  /usr/bin/prusa-slicer --help 2>/dev/null | sed '/--loglevel/d'
  exit 0
fi
exec /usr/bin/prusa-slicer "$@"
