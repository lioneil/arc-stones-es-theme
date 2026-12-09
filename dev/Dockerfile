FROM debian:bookworm AS build
ARG ES_COMMIT
ARG ES_RENDERER=GLES2
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential cmake git ca-certificates pkg-config \
    libsdl2-dev libsdl2-mixer-dev libfreeimage-dev libfreetype6-dev \
    libcurl4-openssl-dev rapidjson-dev libasound2-dev libgles2-mesa-dev \
    libegl1-mesa-dev libgl1-mesa-dev libboost-all-dev libvlc-dev \
    libvlccore-dev libpugixml-dev gettext \
 && rm -rf /var/lib/apt/lists/*
# The pinned commit is on no branch of the upstream repo, so master does not contain it; fetch it by hash.
RUN git init /src \
 && git -C /src remote add origin https://github.com/ROCKNIX/emulationstation-next \
 && git -C /src fetch --depth 1 origin "$ES_COMMIT" \
 && git -C /src checkout FETCH_HEAD \
 && test "$(git -C /src rev-parse HEAD)" = "$ES_COMMIT" \
 && git -C /src submodule update --init --recursive
# ES's FindOpenGLES2 reads the include dir from pkg-config, which drops /usr/include unless this is set.
ENV PKG_CONFIG_ALLOW_SYSTEM_CFLAGS=1
RUN cmake -S /src -B /build -DCMAKE_BUILD_TYPE=Release -DROCKNIX=1 -D${ES_RENDERER}=1 \
    -DDISABLE_KODI=1 -DENABLE_FILEMANAGER=0 -DCEC=0 -DUSE_SYSTEM_PUGIXML=1 \
 && cmake --build /build -j"$(nproc)"

FROM debian:bookworm
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    libsdl2-2.0-0 libsdl2-mixer-2.0-0 libfreeimage3 libfreetype6 libcurl4 \
    libasound2 libgl1-mesa-dri libegl1 libgles2 libgl1 libvlc5 vlc-plugin-base \
    libpugixml1v5 libboost-filesystem1.74.0 libboost-locale1.74.0 \
    imagemagick libxml2-utils tini fonts-dejavu-core \
 && rm -rf /var/lib/apt/lists/*
COPY --from=build /src/emulationstation /opt/es/emulationstation
COPY --from=build /src/resources /opt/es/resources
RUN chmod 1777 /var/log
ENV LIBGL_ALWAYS_SOFTWARE=1
ENTRYPOINT ["/usr/bin/tini", "--", "/opt/preview/entrypoint.sh"]
