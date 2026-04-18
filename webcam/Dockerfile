FROM debian:trixie-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends \
      build-essential cmake libjpeg-dev git ca-certificates \
 && rm -rf /var/lib/apt/lists/*
RUN git clone --depth=1 https://github.com/jacksonliam/mjpg-streamer /src
WORKDIR /src/mjpg-streamer-experimental
RUN make

FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
      libjpeg62-turbo python3-minimal \
 && rm -rf /var/lib/apt/lists/*
COPY --from=build /src/mjpg-streamer-experimental/mjpg_streamer /usr/local/bin/
COPY --from=build /src/mjpg-streamer-experimental/*.so /usr/local/lib/mjpg-streamer/
COPY --from=build /src/mjpg-streamer-experimental/www /usr/local/share/mjpg-streamer/www
ENV LD_LIBRARY_PATH=/usr/local/lib/mjpg-streamer
ENV DEVICE=/dev/video0 PORT=8080 RESOLUTION=640x480 FPS=15
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
CMD ["/entrypoint.sh"]
