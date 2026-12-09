FROM almalinux:minimal@sha256:61a5d87b6ef31f1db8ac1a6f24fe99bc90e93ecc1234c56a61fc5caf980d8a3b AS base

RUN microdnf upgrade -y \
    && microdnf clean all


FROM base AS node-builder

ENV NODE_VERSION=26.15.0

WORKDIR /temp_build

RUN microdnf install -y \
    tar \
    make \
    gcc \
    gcc-c++ \
    xz \
    python3 \
    ninja-build \
    findutils \
    && microdnf clean all

RUN curl -fsSLO --compressed \
    "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}.tar.xz" \
    && curl -fsSLO \
    "https://nodejs.org/dist/v${NODE_VERSION}/SHASUMS256.txt" \
    && grep "  node-v${NODE_VERSION}.tar.xz$" SHASUMS256.txt \
    | sha256sum -c - \
    && tar -xf "node-v${NODE_VERSION}.tar.xz" \
    && cd "node-v${NODE_VERSION}" \
    && ./configure \
        --prefix=/usr/local \
        --ninja \
        --without-npm \
        --without-ffi \
        --without-lief \
        --disable-single-executable-application \
    && make -j"$(nproc)" \
    && make install DESTDIR=/opt/node


FROM base AS runner

ENV YARN_VERSION=4.19.0

RUN microdnf install -y \
    git \
    openssh-clients \
    ca-certificates \
    libstdc++ \
    libgcc \
    && microdnf clean all

COPY --from=node-builder /opt/node/usr/local/ /usr/local/

RUN curl -fsSL \
    "https://repo.yarnpkg.com/${YARN_VERSION}/packages/yarnpkg-cli/bin/yarn.js" \
    -o /usr/local/bin/yarn \
    && chmod 755 /usr/local/bin/yarn \
    && ln -s /usr/local/bin/yarn /usr/local/bin/yarnpkg \
    && test "$(yarn --version)" = "${YARN_VERSION}"

RUN node --version \
    && yarn --version \
    && git --version \
    && ssh -V \
    && ! command -v npm \
    && ! command -v npx \
    && ! command -v corepack

WORKDIR /app