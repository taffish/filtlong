FROM debian:12-slim AS builder

ARG FILTLONG_VERSION=0.3.1
ARG FILTLONG_SHA256=09b43a0c9e2c6b40cd29e3025de8ff39302c0b5eabbf660a47c9c26bdf9dd35e
ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get -o Acquire::Retries=5 update; \
    apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
        ca-certificates \
        curl \
        g++ \
        make \
        zlib1g-dev; \
    rm -rf /var/lib/apt/lists/*

WORKDIR /tmp/filtlong-build

RUN set -eux; \
    curl -fsSL -o filtlong.tar.gz "https://github.com/rrwick/Filtlong/archive/refs/tags/v${FILTLONG_VERSION}.tar.gz"; \
    echo "${FILTLONG_SHA256}  filtlong.tar.gz" | sha256sum -c -; \
    mkdir src; \
    tar -xzf filtlong.tar.gz -C src --strip-components=1; \
    cd src; \
    make -j "$(nproc)" release CXXFLAGS="-Wall -Wextra -pedantic"; \
    strip bin/filtlong; \
    install -Dm0755 bin/filtlong /opt/filtlong/bin/filtlong; \
    install -Dm0644 LICENSE /opt/filtlong/share/doc/filtlong/LICENSE; \
    install -Dm0644 LICENSE /opt/filtlong/share/licenses/filtlong/LICENSE; \
    install -Dm0644 README.md /opt/filtlong/share/doc/filtlong/README.md; \
    { \
        echo "Filtlong ${FILTLONG_VERSION}"; \
        echo "source=https://github.com/rrwick/Filtlong/archive/refs/tags/v${FILTLONG_VERSION}.tar.gz"; \
        echo "source_sha256=${FILTLONG_SHA256}"; \
        echo "upstream_tag=v${FILTLONG_VERSION}"; \
        echo "upstream_commit=83893671ed26a271880973e87dfd3f3088ea9c09"; \
        echo "build=source, g++, zlib"; \
        echo "upstream_license=GPL-3.0-or-later"; \
    } > /opt/filtlong/share/doc/filtlong/source.txt; \
    { \
        echo "Filtlong vendors or uses these upstream header-only components:"; \
        echo "- Klib kseq.h: MIT License, Copyright Attractive Chaos."; \
        echo "- args.h: MIT License, Copyright Taylor C. Richberger."; \
        echo "- Open Bloom Filter Library: MIT License notice, Copyright Arash Partow."; \
        echo "The upstream README and source archive contain the full notices."; \
    } > /opt/filtlong/share/doc/filtlong/THIRD_PARTY_NOTICES.txt

FROM debian:12-slim

LABEL org.opencontainers.image.title="filtlong" \
      org.opencontainers.image.description="TAFFISH wrapper for Filtlong long-read quality filtering" \
      org.opencontainers.image.source="https://github.com/rrwick/Filtlong" \
      org.opencontainers.image.licenses="Apache-2.0"

ARG FILTLONG_VERSION=0.3.1
ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get -o Acquire::Retries=5 update; \
    apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
        gzip \
        grep \
        libc-bin \
        libstdc++6 \
        zlib1g; \
    rm -rf /var/lib/apt/lists/*

COPY --from=builder /opt/filtlong /opt/filtlong
COPY docker/filtlong-smoke.sh /opt/filtlong/share/testdata/filtlong-smoke.sh

RUN set -eux; \
    chmod 0755 /opt/filtlong/share/testdata/filtlong-smoke.sh; \
    ln -s /opt/filtlong/bin/filtlong /usr/local/bin/filtlong; \
    grep -F "source_sha256=09b43a0c9e2c6b40cd29e3025de8ff39302c0b5eabbf660a47c9c26bdf9dd35e" /opt/filtlong/share/doc/filtlong/source.txt >/dev/null; \
    filtlong --version 2>&1 | grep -Fx "Filtlong v${FILTLONG_VERSION}" >/dev/null; \
    filtlong --help 2>&1 | grep -F -- "--target_bases" >/dev/null; \
    filtlong --help 2>&1 | grep -F -- "--assembly" >/dev/null; \
    filtlong --help 2>&1 | grep -F -- "--version" >/dev/null; \
    /opt/filtlong/share/testdata/filtlong-smoke.sh /tmp/taf-filtlong-build-check; \
    ldd "$(command -v filtlong)" > /tmp/taf-filtlong-ldd.txt; \
    if grep -F "not found" /tmp/taf-filtlong-ldd.txt; then exit 1; fi; \
    rm -rf /tmp/taf-filtlong-ldd.txt

ENV TAFFISH_ENV=TAFFISH \
    TAFFISH_NAME=filtlong \
    TAFFISH_VERSION=${FILTLONG_VERSION} \
    TAFFISH_RELEASE=1

WORKDIR /work
