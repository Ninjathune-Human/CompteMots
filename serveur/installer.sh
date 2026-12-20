#!/usr/bin/env bash
# CompteMots : installe LanguageTool (serveur local) et la page CompteMots sur une VM Debian,
# derrière nginx. La page et la vérification ont la même adresse : http://IP-DE-LA-VM:8088/
# LanguageTool n'écoute que sur la VM elle-même (127.0.0.1:8081) ; seul nginx lui transmet /v2/check.
# Relançable sans risque : met à jour la page et la configuration, garde LanguageTool s'il est déjà là.
set -euo pipefail

LT_VERSION=6.6
PORT_WEB=8088
PORT_LT=8081
LT_DIR=/opt/languagetool
WEB_DIR=/var/www/comptemots
PAGE_URL=https://ninjathune-human.github.io/CompteMots/comptemots.html
LOG=/tmp/comptemots-install.log

exec > >(tee "$LOG") 2>&1
[ "$(id -u)" -eq 0 ] || { echo "!! À lancer avec sudo"; exit 1; }

echo "== $(date '+%F %T') · $(uname -m) · $(. /etc/os-release; echo "$PRETTY_NAME")"
free -m
df -h / | tail -1

# Mémoire de Java : 40 % de la RAM, entre 384 et 1536 Mo
MEM=$(awk '/MemTotal/{print int($2/1024)}' /proc/meminfo)
XMX=$(( MEM * 40 / 100 )); (( XMX < 384 )) && XMX=384; (( XMX > 1536 )) && XMX=1536
echo "== RAM ${MEM} Mo : Java -Xmx${XMX}m"

# Port web libre, sauf s'il est déjà tenu par notre propre site
if [ ! -e /etc/nginx/sites-enabled/comptemots ] && grep -q LISTEN <<<"$(ss -ltn "( sport = :$PORT_WEB )")"; then
  echo "!! Le port $PORT_WEB est déjà utilisé sur la VM :"; ss -ltnp "( sport = :$PORT_WEB )"; exit 1
fi

# Place disque : l'archive LanguageTool fait 250 Mo, environ 600 Mo pendant l'installation
LIBRE=$(df -Pm / | awk 'NR==2{print $4}')
if [ ! -f "$LT_DIR/$LT_VERSION/languagetool-server.jar" ] && (( LIBRE < 900 )); then
  echo "!! Place insuffisante : ${LIBRE} Mo libres, 900 Mo nécessaires"; exit 1
fi

echo "== Paquets : Java, nginx"
apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq default-jre-headless nginx unzip curl
java -version 2>&1 | sed -n '1p'

if [ ! -f "$LT_DIR/$LT_VERSION/languagetool-server.jar" ]; then
  echo "== Téléchargement de LanguageTool $LT_VERSION (250 Mo)"
  curl -fL --progress-bar -o /tmp/lt.zip "https://languagetool.org/download/LanguageTool-$LT_VERSION.zip"
  rm -rf /tmp/lt && mkdir -p /tmp/lt && unzip -q /tmp/lt.zip -d /tmp/lt
  JAR=$(find /tmp/lt -name languagetool-server.jar -print -quit)
  [ -n "$JAR" ] || { echo "!! languagetool-server.jar introuvable dans l'archive"; exit 1; }
  mkdir -p "$LT_DIR" && rm -rf "${LT_DIR:?}/${LT_VERSION:?}"
  mv "$(dirname "$JAR")" "$LT_DIR/$LT_VERSION"
  rm -rf /tmp/lt /tmp/lt.zip
else
  echo "== LanguageTool $LT_VERSION déjà installé"
fi

id languagetool >/dev/null 2>&1 || useradd --system --no-create-home --shell /usr/sbin/nologin languagetool
touch "$LT_DIR/server.properties"

cat > /etc/systemd/system/languagetool.service <<EOF
[Unit]
Description=LanguageTool, serveur local pour CompteMots
After=network.target

[Service]
User=languagetool
WorkingDirectory=$LT_DIR/$LT_VERSION
ExecStart=/usr/bin/java -Xms128m -Xmx${XMX}m -cp languagetool-server.jar org.languagetool.server.HTTPServer --config $LT_DIR/server.properties --port $PORT_LT
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

echo "== Page CompteMots"
mkdir -p "$WEB_DIR"
curl -fsSL "$PAGE_URL" -o "$WEB_DIR/comptemots.html"

cat > /etc/nginx/sites-available/comptemots <<EOF
server {
  listen $PORT_WEB;
  root $WEB_DIR;
  index comptemots.html;
  client_max_body_size 4m;
  location /v2/ {
    proxy_pass http://127.0.0.1:$PORT_LT;
    proxy_read_timeout 180s;
  }
}
EOF
ln -sf /etc/nginx/sites-available/comptemots /etc/nginx/sites-enabled/comptemots
nginx -t

systemctl daemon-reload
systemctl enable --now languagetool
systemctl restart languagetool
systemctl enable nginx
systemctl reload nginx || systemctl restart nginx

echo "== Démarrage de LanguageTool (jusqu'à 3 minutes)"
OK=""
for _ in $(seq 1 90); do
  if R=$(curl -fsS -m 20 --data-urlencode "text=Les enfant mange des pomme." -d language=fr "http://127.0.0.1:$PORT_WEB/v2/check" 2>/dev/null); then
    OK=1; break
  fi
  sleep 2
done
if [ -z "$OK" ]; then
  echo "!! LanguageTool ne répond pas. Journal :"; journalctl -u languagetool -n 40 --no-pager || true; exit 1
fi
echo "== Test : $(echo "$R" | grep -o '"message":"[^"]*"' | sed -n '1,3p' | tr '\n' ' ')"
free -m | sed -n '1,2p'

IP=$(hostname -I | awk '{print $1}')
echo
echo "== Terminé. CompteMots avec vérification : http://$IP:$PORT_WEB/"
