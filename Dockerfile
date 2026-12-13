FROM alpine:3.20
RUN apk add --no-cache nginx curl unzip ca-certificates \
 && curl -fsSL -o /tmp/xray.zip https://github.com/XTLS/Xray-core/releases/latest/download/Xray-linux-64.zip \
 && unzip -o /tmp/xray.zip xray geoip.dat geosite.dat -d /usr/local/bin \
 && chmod +x /usr/local/bin/xray && rm /tmp/xray.zip
COPY entrypoint.sh /entrypoint.sh
EXPOSE 8080
CMD ["/bin/sh", "/entrypoint.sh"]
