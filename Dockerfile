FROM hackinglab/alpine-base-hl:latest@sha256:cb19da6ac69c4d43068cb11b1d33b2d0831cf2f1bb833faf44565f2db5cc5aef AS base
LABEL maintainer="Ivan Buetler <ivan.buetler@hacking-lab.com>"

RUN set -eux; \
    apk upgrade --no-cache; \
    apk add --no-cache \
        libuv \
        json-c \
        libwebsockets \
        libwebsockets-evlib_uv \
        openssl

FROM base AS builder
ARG TTYD_REV=2922cb89f518bae4d0fcf4d757a7419638fc71fc
RUN set -eux; \
    apk add --no-cache \
        alpine-sdk \
        cmake \
        git \
        json-c-dev \
        libuv-dev \
        libwebsockets-dev \
        openssl-dev \
        zlib-dev; \
    git init /ttyd; \
    git -C /ttyd fetch --depth=1 https://github.com/tsl0922/ttyd.git "$TTYD_REV"; \
    git -C /ttyd checkout --detach FETCH_HEAD

COPY libwebsockets-config.cmake /usr/lib/cmake/libwebsockets/

RUN set -eux; \
    cmake -S /ttyd -B /ttyd/build; \
    cmake --build /ttyd/build; \
    cmake --install /ttyd/build

FROM base
RUN set -eux; \
    apk add --no-cache \
        bash \
        bind-tools \
        ca-certificates \
        coreutils \
        curl \
        findutils \
        git \
        iproute2 \
        iputils \
        john \
        jq \
        lftp \
        ldns-tools \
        nano \
        net-tools \
        netcat-openbsd \
        ngrep \
        nmap \
        nmap-ncat \
        nmap-scripts \
        openssh-client \
        openssl \
        proxychains-ng \
        py3-pip \
        py3-virtualenv \
        python3 \
        samba-client \
        socat \
        tcpdump \
        tshark \
        vim \
        wget \
        whois; \
    update-ca-certificates

RUN set -eux; \
    python3 -m venv /opt/sslyze-venv; \
    /opt/sslyze-venv/bin/pip install --no-cache-dir --upgrade pip setuptools wheel; \
    /opt/sslyze-venv/bin/pip install --no-cache-dir sslyze==7.0.0; \
    /opt/sslyze-venv/bin/pip check; \
    ln -s /opt/sslyze-venv/bin/sslyze /usr/local/bin/sslyze; \
    rm -rf /var/cache/apk/*

COPY --from=builder /usr/local/bin/ttyd /usr/local/bin/
COPY --from=builder /usr/local/share/man/man1/ttyd.1 /usr/local/share/man/man1/
COPY root /

EXPOSE 7681
