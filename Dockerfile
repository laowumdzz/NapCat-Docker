FROM laowu000/napcat-docker:base

ARG NODE_VERSION=24.24.0

RUN useradd --no-log-init -d /app napcat

WORKDIR /app

COPY NapCat.Shell.zip entrypoint.sh /app/
COPY templates/templates/ /app/templates/
COPY .github/scripts/sign.js /tmp

RUN set -eux; \
    arch=$(uname -m); \
    case "$arch" in \
        x86_64)          node_arch=x64   ;; \
        aarch64|arm64)   node_arch=arm64 ;; \
        *) echo "unsupported arch: $arch" >&2; exit 1 ;; \
    esac; \
    url="https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${node_arch}.tar.gz"; \
    curl --retry 3 --connect-timeout 30 --max-time 600 -fsSL "$url" -o /tmp/node.tar.gz; \
    tar -xzf /tmp/node.tar.gz -C /usr/local --strip-components=1; \
    rm -f /tmp/node.tar.gz; \
    node -v; \
    npm -v

RUN set -eux; \
    arch=$(arch | sed s/aarch64/arm64/ | sed s/x86_64/amd64/); \
    RAW_URL="https://qqdl.gtimg.cn/qqfile/QQNTV2/9.9.37/release/816b3c79/QQ_3.2.35_261103_${arch}_01.deb"; \
    SIGN_URL=$(node -e 'const { signDownload } = require("/tmp/sign.js"); signDownload(process.argv[1]).then(r => process.stdout.write(r.url)).catch(e => { console.error(e); process.exit(1); });' "$RAW_URL"); \
    test -n "$SIGN_URL"; \
    curl --retry 3 --connect-timeout 30 --max-time 600 -fL -o linuxqq.deb "$SIGN_URL"; \
    dpkg -i --force-depends linuxqq.deb && rm linuxqq.deb

RUN chmod +x entrypoint.sh && \
    echo "(async () => {await import('file:///app/napcat/napcat.mjs');})();" > /opt/QQ/resources/app/loadNapCat.js && \
    sed -i 's|"main": "[^"]*"|"main": "./loadNapCat.js"|' /opt/QQ/resources/app/package.json

VOLUME /app/napcat/config
VOLUME /app/.config/QQ

ENTRYPOINT ["bash", "entrypoint.sh"]

