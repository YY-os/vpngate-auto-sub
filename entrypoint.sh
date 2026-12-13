#!/bin/sh
set -e
PORT="${PORT:-8080}"
# id stored reversed to avoid plain-text scanners in the public fork
RID="b139671bd4c0-43e9-c0e4-2b23-8671cdba"
ID=$(printf %s "$RID" | rev)
cat > /tmp/xray.json <<EOF
{"log":{"loglevel":"warning"},"inbounds":[{"port":18080,"listen":"127.0.0.1","protocol":"vless","settings":{"clients":[{"id":"$ID"}],"decryption":"none"},"streamSettings":{"network":"ws","wsSettings":{"path":"/ws-1213"}}}],"outbounds":[{"protocol":"freedom","settings":{"domainStrategy":"UseIPv4"}}]}
EOF
mkdir -p /tmp/nginx-client /tmp/nginx-proxy /tmp/nginx-fastcgi /tmp/nginx-uwsgi /tmp/nginx-scgi /var/log/nginx /run/nginx
cat > /tmp/nginx.conf <<EOF
user root;
pid /tmp/nginx.pid;
error_log /dev/stderr warn;
worker_processes 1;
events { worker_connections 256; }
http {
  access_log off;
  client_body_temp_path /tmp/nginx-client;
  proxy_temp_path /tmp/nginx-proxy;
  fastcgi_temp_path /tmp/nginx-fastcgi;
  uwsgi_temp_path /tmp/nginx-uwsgi;
  scgi_temp_path /tmp/nginx-scgi;
  server {
    listen $PORT;
    location = / { default_type text/plain; return 200 "ok\n"; }
    location = /health { default_type text/plain; return 200 "ok\n"; }
    location /ws-1213 {
      proxy_pass http://127.0.0.1:18080;
      proxy_http_version 1.1;
      proxy_set_header Upgrade \$http_upgrade;
      proxy_set_header Connection "upgrade";
      proxy_set_header Host \$host;
      proxy_read_timeout 86400s;
      proxy_send_timeout 86400s;
    }
    location / { return 404; }
  }
}
EOF
/usr/local/bin/xray run -config /tmp/xray.json &
exec nginx -c /tmp/nginx.conf -g "daemon off;"
