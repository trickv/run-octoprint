#!/bin/sh
set -eu
exec mjpg_streamer \
  -i "input_uvc.so -d ${DEVICE} -r ${RESOLUTION} -f ${FPS}" \
  -o "output_http.so -p ${PORT} -w /usr/local/share/mjpg-streamer/www"
