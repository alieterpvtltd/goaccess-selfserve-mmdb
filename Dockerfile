FROM alpine:3.20 AS builds
RUN apk add --no-cache \
    autoconf \
    automake \
    build-base \
    clang \
    gettext-dev \
    libmaxminddb-dev \
    openssl-dev \
    linux-headers \
    ncurses-dev \
    pkgconf \
    tzdata

COPY . /goaccess
WORKDIR /goaccess
RUN autoreconf -fiv && rm -rf autom4te.cache
RUN CC="clang" CFLAGS="-O3" LIBS="$(pkg-config --libs openssl)" ./configure --prefix=/usr --enable-utf8 --with-openssl --enable-geoip=mmdb
RUN make -j$(nproc) && make DESTDIR=/dist install
RUN ldd /dist/usr/bin/goaccess && echo "Dependencies checked"

FROM alpine:3.20
RUN apk add --no-cache \
    gettext-libs \
    libmaxminddb \
    ncurses-libs \
    openssl \
    tzdata
COPY --from=builds /dist/usr/bin/goaccess /usr/bin/goaccess
COPY --from=builds /dist/usr/share /usr/share
COPY --from=builds /usr/share/zoneinfo /usr/share/zoneinfo
WORKDIR /goaccess
VOLUME /goaccess
ENTRYPOINT ["/usr/bin/goaccess"]
CMD ["--help"]
