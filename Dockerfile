FROM almalinux:minimal@sha256:61a5d87b6ef31f1db8ac1a6f24fe99bc90e93ecc1234c56a61fc5caf980d8a3b AS node-builder

ENV NODE_VERSION=26.14.0

WORKDIR /temp_build

RUN microdnf install -y \
    tar \
    make \
    gcc \
    xz \
    python3 \
    ninja-build \
    g++ \
    findutils \
    && microdnf clean all

RUN curl -fsSLO --compressed \
    "https://nodejs.org/dist/v$NODE_VERSION/node-v$NODE_VERSION.tar.xz" \
    && tar -xf "node-v$NODE_VERSION.tar.xz" \
    && cd "node-v$NODE_VERSION" \
    && ./configure --ninja \
    && make \
    && make install \
    && cd / \
    && rm -rf /temp_build

FROM node-builder AS runner

RUN microdnf install -y \
    git \
    openssh-clients \
    && microdnf clean all

RUN curl -fsSL https://dl.yarnpkg.com/rpm/yarn.repo \
    -o /etc/yum.repos.d/yarn.repo \
    && rpm --import https://dl.yarnpkg.com/rpm/pubkey.gpg \
    && microdnf install -y yarn \
    && microdnf clean all

WORKDIR /app