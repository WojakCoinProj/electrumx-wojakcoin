#!/bin/bash
# ElectrumX for WojakCoin (WojakCore)
# RPC creds from ~/.wojakcoin/wojakcoin.conf

cd "$(dirname "$0")"

# Create venv and install deps if needed (fixes ModuleNotFoundError: aiorpcx)
if [[ ! -d .venv ]]; then
    echo "Creating .venv and installing dependencies..."
    python3 -m venv .venv
    .venv/bin/pip install -e . -q
fi

# Ensure DB directory exists
mkdir -p db

# Pull RPC credentials from WojakCoin config if DAEMON_URL not set
WOJAKCOIN_CONF="${WOJAKCOIN_CONF:-$HOME/.wojakcoin/wojakcoin.conf}"
if [[ -z "${DAEMON_URL}" ]] && [[ -f "$WOJAKCOIN_CONF" ]]; then
    RPCUSER=$(grep -E '^\s*rpcuser=' "$WOJAKCOIN_CONF" | sed -E 's/^\s*rpcuser=//' | head -n1)
    RPCPASS=$(grep -E '^\s*rpcpassword=' "$WOJAKCOIN_CONF" | sed -E 's/^\s*rpcpassword=//' | head -n1)
    RPCPORT=$(grep -E '^\s*rpcport=' "$WOJAKCOIN_CONF" | sed -E 's/^\s*rpcport=//' | head -n1)
    RPCPORT=${RPCPORT:-20760}
    # rpchost or rpcconnect = daemon host (default localhost for same-machine)
    RPCHOST=$(grep -E '^\s*rpchost=' "$WOJAKCOIN_CONF" | sed -E 's/^\s*rpchost=//' | head -n1)
    [[ -z "$RPCHOST" ]] && RPCHOST=$(grep -E '^\s*rpcconnect=' "$WOJAKCOIN_CONF" | sed -E 's/^\s*rpcconnect=//' | head -n1)
    RPCHOST=${RPCHOST:-localhost}
    if [[ -n "$RPCUSER" && -n "$RPCPASS" ]]; then
        export DAEMON_URL='http://'"$RPCUSER"':'"$RPCPASS"'@'"$RPCHOST"':'"$RPCPORT"'/'
    fi
fi
if [[ -z "${DAEMON_URL}" ]] || [[ "${DAEMON_URL}" == *"rpcuser:rpcpassword"* ]]; then
    echo "Could not get RPC credentials. Either:"
    echo "  1. Set DAEMON_URL (e.g. export DAEMON_URL='http://user:pass@localhost:20760/')"
    echo "  2. Or ensure $WOJAKCOIN_CONF has rpcuser= and rpcpassword="
    echo "     Optional: rpchost= or rpcconnect= (default localhost), rpcport= (default 20760)"
    exit 1
fi

# Required
export COIN=WojakCoin
export DB_DIRECTORY="${DB_DIRECTORY:-$(pwd)/db}"

# Public hostname (for SSL and REPORT_SERVICES)
ELECTRUM_HOST="${ELECTRUM_HOST:-electrum1.wojakcoin.cash}"

# SSL: if certbot certs exist for ELECTRUM_HOST, enable SSL/WSS and report services
CERT_DIR="/etc/letsencrypt/live/${ELECTRUM_HOST}"
if [[ -z "${SSL_CERTFILE}" ]] && [[ -f "${CERT_DIR}/fullchain.pem" ]] && [[ -f "${CERT_DIR}/privkey.pem" ]]; then
    export SSL_CERTFILE="${CERT_DIR}/fullchain.pem"
    export SSL_KEYFILE="${CERT_DIR}/privkey.pem"
    # ssl on 50102 so Electrum wallets connect with raw SSL; wss on 50104 for WebSocket clients
    export SERVICES="${SERVICES:-tcp://:50101,ssl://:50102,wss://:50104,rpc://:8011}"
    export REPORT_SERVICES="${REPORT_SERVICES:-tcp://${ELECTRUM_HOST}:50101,ssl://${ELECTRUM_HOST}:50102,wss://${ELECTRUM_HOST}:50104}"
fi
if [[ -z "${SERVICES}" ]]; then
    export SERVICES="tcp://:50101,rpc://:8011"
fi

# Optional: override SSL or host manually:
# export SSL_CERTFILE=/etc/letsencrypt/live/electrum1.wojakcoin.cash/fullchain.pem
# export SSL_KEYFILE=/etc/letsencrypt/live/electrum1.wojakcoin.cash/privkey.pem
# export ELECTRUM_HOST=electrum1.wojakcoin.cash
# export REPORT_SERVICES="tcp://electrum1.wojakcoin.cash:50101,ssl://electrum1.wojakcoin.cash:50102,wss://electrum1.wojakcoin.cash:50104"

# Tuning
export LOG_LEVEL="${LOG_LEVEL:-info}"
export CACHE_MB="${CACHE_MB:-200}"
export MAX_SESSIONS="${MAX_SESSIONS:-100}"
export ALLOW_ROOT=1

exec .venv/bin/electrumx_server
