# SSL for electrum1.wojakcoin.cash (Nginx + Certbot + ElectrumX)

## One-command setup (already done on this server)

```bash
./contrib/setup-ssl-here.sh
```

This installs nginx, creates the site config, runs certbot (webroot), and reloads nginx. ElectrumX then uses the certs automatically when you run `./run-wojakcoin.sh`.

Optional: `CERTBOT_EMAIL=you@example.com` to skip the email prompt.

---

## Manual steps (reference)

### 1. Point DNS to this server

Ensure **electrum1.wojakcoin.cash** has an A (or AAAA) record pointing to this host’s IP.

### 2. Nginx + webroot

- Config: `contrib/electrum1.wojakcoin.cash.conf` → `/etc/nginx/sites-available/`, enable site.
- Webroot: `/var/www/electrum1.wojakcoin.cash` (for `/.well-known/acme-challenge/`).

### 3. Certbot (webroot, no need to free port 80)

```bash
sudo certbot certonly --webroot -w /var/www/electrum1.wojakcoin.cash -d electrum1.wojakcoin.cash
```

Certificates:

- `/etc/letsencrypt/live/electrum1.wojakcoin.cash/fullchain.pem`
- `/etc/letsencrypt/live/electrum1.wojakcoin.cash/privkey.pem`

### 4. ElectrumX with SSL

`run-wojakcoin.sh` auto-detects those paths and enables SSL/WSS and REPORT_SERVICES. Just run:

```bash
./run-wojakcoin.sh
```

### 5. Renewal

Certbot has a scheduled task. To test: `sudo certbot renew --dry-run`. Optional: `sudo certbot renew --quiet` in cron.

### 6. Optional overrides

- Different hostname: `ELECTRUM_HOST=electrum2.wojakcoin.cash ./run-wojakcoin.sh`
- Custom cert path: set `SSL_CERTFILE` and `SSL_KEYFILE` before running.
