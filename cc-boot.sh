#!/bin/sh
echo "=== cranecloud boot $(date -u) ==="
apk add --no-cache curl tar unzip bash >/dev/null 2>&1 || true
cd /tmp

if [ ! -x /usr/local/bin/sing-box ]; then
  echo "downloading sing-box"
  curl -fsSL -o sb.tgz https://github.com/SagerNet/sing-box/releases/download/v1.12.0/sing-box-1.12.0-linux-amd64.tar.gz && \
  tar -xzf sb.tgz && cp sing-box-1.12.0-linux-amd64/sing-box /usr/local/bin/sing-box && chmod +x /usr/local/bin/sing-box
fi

if [ ! -x /opt/nezha/nezha-agent ]; then
  echo "downloading nezha-agent"
  curl -fsSL -o nz.zip https://github.com/nezhahq/agent/releases/latest/download/nezha-agent_linux_amd64.zip && \
  mkdir -p /opt/nezha && unzip -oq nz.zip -d /opt/nezha && chmod +x /opt/nezha/nezha-agent
fi

cat > /tmp/sb.json <<'JSON'
{
  "log": { "level": "info" },
  "inbounds": [
    {
      "type": "vless",
      "tag": "vless-ws",
      "listen": "::",
      "listen_port": 8080,
      "users": [ { "uuid": "e25b4b65-fb49-41b5-bae6-d0eb73deb471" } ],
      "transport": { "type": "ws", "path": "/ray66x" }
    }
  ],
  "outbounds": [ { "type": "direct" } ]
}
JSON

export NZ_SERVER="nezhav2.btppone.hidns.vip:443"
export NZ_TLS="true"
export NZ_CLIENT_SECRET="wOIK3itdRwYqRpZWAbBdrR8a347I1415"
export NZ_DISABLE_AUTO_UPDATE="true"
export NZ_DISABLE_FORCE_UPDATE="true"
/opt/nezha/nezha-agent > /tmp/nz.log 2>&1 &

exec /usr/local/bin/sing-box run -c /tmp/sb.json
