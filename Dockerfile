# syntax=docker/dockerfile:1
FROM ubuntu:24.04@sha256:261d8cb462e9e7dba34577fd5e443220b1d9cc650157958bbab4523a5c5124e2 AS build
ARG SOURCE_COMMIT=7bb4fb2f9d650595b3cbf68616057cf4bcb963ed
ARG SOURCE_ARCHIVE_SHA256=120025c107fcdbc42428fc73a5220453cea546168ca5f2aa70ac779f87712054
ARG MAKE_JOBS=2
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    autoconf automake bsdmainutils build-essential ca-certificates curl libboost-chrono-dev \
    libboost-filesystem-dev libboost-program-options-dev libboost-system-dev libboost-thread-dev \
    libdb5.3++-dev libdb5.3-dev libevent-dev libssl-dev libtool pkg-config \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /build
RUN curl --fail --show-error --location --retry 3 \
      "https://codeload.github.com/arqop/worldcoin/tar.gz/${SOURCE_COMMIT}" -o source.tar.gz \
    && echo "${SOURCE_ARCHIVE_SHA256}  source.tar.gz" | sha256sum --check --strict \
    && mkdir source \
    && tar -xzf source.tar.gz -C source --strip-components=1
WORKDIR /build/source
RUN bash ./autogen.sh \
    && ./configure --without-gui --without-miniupnpc --disable-tests --disable-bench --with-incompatible-bdb \
    && chmod +x share/genbuild.sh && make -C src -j"${MAKE_JOBS}" \
    && install -d /out/bin \
    && install -m 0755 src/worldcoind /out/bin/worldcoind \
    && install -m 0755 src/worldcoin-cli /out/bin/worldcoin-cli \
    && strip --strip-unneeded /out/bin/worldcoind /out/bin/worldcoin-cli

FROM ubuntu:24.04@sha256:261d8cb462e9e7dba34577fd5e443220b1d9cc650157958bbab4523a5c5124e2
ARG SOURCE_COMMIT=7bb4fb2f9d650595b3cbf68616057cf4bcb963ed
ARG WORLDCOIN_VERSION=0.17.1-arqop1
LABEL org.opencontainers.image.title="ARQOP Worldcoin Core" \
      org.opencontainers.image.source="https://github.com/arqop/worldcoin" \
      org.opencontainers.image.revision="${SOURCE_COMMIT}" \
      org.opencontainers.image.version="${WORLDCOIN_VERSION}" \
      io.arqop.build-recipe="https://github.com/arqop/docker-worldcoin"
ENV HOME=/home/worldcoin
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates coreutils libboost-chrono1.83.0 libboost-filesystem1.83.0 \
    libboost-program-options1.83.0 libboost-system1.83.0 libboost-thread1.83.0 \
    libdb5.3++t64 libevent-2.1-7t64 libevent-pthreads-2.1-7t64 libssl3t64 \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --system --gid 10001 worldcoin \
    && useradd --system --uid 10001 --gid 10001 --create-home --home-dir /home/worldcoin \
       --shell /usr/sbin/nologin worldcoin \
    && install -d -o 10001 -g 10001 /home/worldcoin/.worldcoin /usr/share/doc/worldcoin
COPY --from=build /out/bin/worldcoind /usr/local/bin/worldcoind
COPY --from=build /out/bin/worldcoin-cli /usr/local/bin/worldcoin-cli
COPY --from=build /build/source/COPYING /usr/share/doc/worldcoin/COPYING
RUN ! (ldd /usr/local/bin/worldcoind; ldd /usr/local/bin/worldcoin-cli) | grep -F 'not found'
WORKDIR /home/worldcoin
USER 10001:10001
VOLUME ["/home/worldcoin/.worldcoin"]
EXPOSE 11081/tcp
HEALTHCHECK --interval=5m --timeout=10s --start-period=3m --retries=3 \
  CMD worldcoin-cli -datadir=/home/worldcoin/.worldcoin -conf=/home/worldcoin/.worldcoin/worldcoin.conf getblockcount >/dev/null || exit 1
ENTRYPOINT ["stdbuf", "-oL", "-eL", "worldcoind"]
CMD ["-datadir=/home/worldcoin/.worldcoin", "-conf=/home/worldcoin/.worldcoin/worldcoin.conf", "-printtoconsole"]
