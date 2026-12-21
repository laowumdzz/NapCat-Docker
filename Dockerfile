FROM laowu000/napcat-docker:base

RUN useradd --no-log-init -d /app napcat

WORKDIR /app

COPY NapCat.Shell.zip entrypoint.sh /app/
COPY templates/templates/ /app/templates/
COPY .github/scripts/sign.js /tmp

RUN curl -fsSL https://raw.githubusercontent.com/mklement0/n-install/stable/bin/n-install | bash -s 24

ENV N_PREFIX=/root/n
ENV PATH="/root/n/bin:${PATH}"

RUN set -eux; \
    arch=$(arch | sed s/aarch64/arm64/ | sed s/x86_64/amd64/); \
    RAW_URL="https://qqdl.gtimg.cn/qqfile/QQNTV2/9.9.37/release/816b3c79/QQ_3.2.35_261103_${arch}_01.deb"; \
    SIGN_URL=$(node /tmp/sign.js "$RAW_URL"); \
    curl --retry 3 --connect-timeout 30 --max-time 600 -fL -o linuxqq.deb "$SIGN_URL"; \
    dpkg -i --force-depends linuxqq.deb && rm linuxqq.deb

RUN chmod +x entrypoint.sh && \
    echo "(async () => {await import('file:///app/napcat/napcat.mjs');})();" > /opt/QQ/resources/app/loadNapCat.js && \
    sed -i 's|"main": "[^"]*"|"main": "./loadNapCat.js"|' /opt/QQ/resources/app/package.json

VOLUME /app/napcat/config
VOLUME /app/.config/QQ

ENTRYPOINT ["bash", "entrypoint.sh"]

