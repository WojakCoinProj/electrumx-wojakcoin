#!/bin/bash
# Setup SSL for electrum1.wojakcoin.cash: nginx → certbot → ElectrumX uses certs
# Run from repo root: ./contrib/setup-ssl-here.sh
# Prereq: DNS for electrum1.wojakcoin.cash points to this server
# Optional: CERTBOT_EMAIL=you@example.com (otherwise certbot will prompt)

set -e
SITE=electrum1.wojakcoin.cash
WEBROOT=/var/www/${SITE}
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
NGINX_CONF="$(dirname "$0")/electrum1.wojakcoin.cash.conf"

echo "[1/5] Installing nginx and certbot..."
sudo apt-get update -qq
sudo apt-get install -y nginx certbot

echo "[2/5] Creating webroot and nginx site..."
sudo mkdir -p "$WEBROOT"
sudo cp "$NGINX_CONF" /etc/nginx/sites-available/${SITE}.conf
sudo ln -sf /etc/nginx/sites-available/${SITE}.conf /etc/nginx/sites-enabled/${SITE}.conf 2>/dev/null || true
sudo nginx -t
sudo systemctl reload nginx

echo "[3/5] Getting certificate (certbot webroot)..."
CERTBOT_OPTS=(--webroot -w "$WEBROOT" -d "$SITE" --non-interactive --agree-tos)
[[ -n "${CERTBOT_EMAIL}" ]] && CERTBOT_OPTS+=(--email "$CERTBOT_EMAIL")
sudo certbot certonly "${CERTBOT_OPTS[@]}" 2>/dev/null || sudo certbot certonly --webroot -w "$WEBROOT" -d "$SITE"

echo "[4/5] Reloading nginx..."
sudo systemctl reload nginx

echo "[5/5] SSL ready. ElectrumX will use certs when you run run-wojakcoin.sh"
echo ""
echo "Certs: /etc/letsencrypt/live/${SITE}/fullchain.pem (and privkey.pem)"
echo "Run: cd $REPO_ROOT && ./run-wojakcoin.sh   (SSL/WSS enabled automatically)"
echo ""
echo "Renewal: sudo certbot renew --quiet (add to cron or systemd timer)"
