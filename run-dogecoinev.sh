#!/bin/bash
# ElectrumX for DogecoinEV - api.dogecoinev.com
# RPC creds from ~/.dogecoinev/dogecoinev.conf
# SSL certs from certbot (api.dogecoinev.com)

cd /root/electrumx-dev

# Ensure DB directory exists
mkdir -p db

# RPC credentials (from ~/.dogecoinev/dogecoinev.conf)
export DAEMON_URL='http://danny:glova48$@localhost:42069/'

# Required
export COIN=DogecoinEV
export DB_DIRECTORY=/root/electrumx-dev/db

# Services - TCP, SSL, WSS, RPC (match coins repo: url=50003 ssl, ws_url=50002 wss)
export SERVICES="tcp://:50001,ssl://:50003,wss://:50002,rpc://:8001"

# SSL certs from certbot
export SSL_CERTFILE=/etc/letsencrypt/live/api.dogecoinev.com/fullchain.pem
export SSL_KEYFILE=/etc/letsencrypt/live/api.dogecoinev.com/privkey.pem

# Report to peers
export REPORT_SERVICES="tcp://api.dogecoinev.com:50001,ssl://api.dogecoinev.com:50003,wss://api.dogecoinev.com:50002"

# Tuning
export LOG_LEVEL=debug
export CACHE_MB=2000
export MAX_SESSIONS=500
export ALLOW_ROOT=1

# Disable cost limits (behind nginx all connections come from 127.0.0.1 - single IP hits limit)
export COST_SOFT_LIMIT=0
export COST_HARD_LIMIT=0

exec /root/electrumx-dev/.venv/bin/electrumx_server
