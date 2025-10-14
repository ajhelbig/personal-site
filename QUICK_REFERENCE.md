# 🚀 Quick Reference Guide

## One-Time Setup

```bash
# 1. Clone repository
git clone <your-repo-url>
cd personal-site

# 2. Create .env file
cp env.template .env
nano .env  # Fill in: DOMAIN, LETSENCRYPT_EMAIL, RAILS_MASTER_KEY

# 3. Deploy!
./deploy.sh
```

---

## Common Commands

### Deployment & Updates

```bash
# Initial deployment
./deploy.sh

# Update to latest code
./scripts/update.sh

# View logs
./scripts/logs.sh              # All services
./scripts/logs.sh web          # Just Rails
./scripts/logs.sh nginx        # Just Nginx

# Restart services
docker compose -f docker-compose.prod.yml restart
docker compose -f docker-compose.prod.yml restart web  # Just Rails
```

### Backups

```bash
# Create backup
./scripts/backup.sh

# Restore backup
./scripts/restore.sh backup_20240101_120000.tar.gz

# List backups
ls -lh backups/
```

### Database

```bash
# Rails console
docker compose -f docker-compose.prod.yml exec web bin/rails console

# Run migrations
docker compose -f docker-compose.prod.yml exec web bin/rails db:migrate

# Database tasks
docker compose -f docker-compose.prod.yml exec web bin/rails db:seed
docker compose -f docker-compose.prod.yml exec web bin/rails db:reset
```

### Service Management

```bash
# Check status
docker compose -f docker-compose.prod.yml ps

# Stop all services
docker compose -f docker-compose.prod.yml down

# Start all services
docker compose -f docker-compose.prod.yml up -d

# Rebuild images
docker compose -f docker-compose.prod.yml build --no-cache
```

### SSL Certificates

```bash
# Renew certificates manually
docker compose -f docker-compose.prod.yml run --rm certbot renew
docker compose -f docker-compose.prod.yml exec nginx nginx -s reload

# Check certificate expiry
docker compose -f docker-compose.prod.yml exec nginx \
  openssl x509 -in /etc/letsencrypt/live/YOUR_DOMAIN/cert.pem -noout -dates
```

### Cleanup

```bash
# Remove unused Docker resources
docker system prune -a

# Remove old images
docker image prune -a
```

---

## Environment Variables (.env)

**Required:**
```bash
DOMAIN=your-domain.com
ADDITIONAL_DOMAINS=www.your-domain.com
LETSENCRYPT_EMAIL=your@email.com
LETSENCRYPT_STAGING=0  # 1 for testing, 0 for production
RAILS_MASTER_KEY=your_secret_key
```

**Optional:**
```bash
WEB_CONCURRENCY=2
RAILS_MAX_THREADS=5
```

---

## File Locations

```
personal-site/
├── deploy.sh              # Main deployment script
├── docker-compose.prod.yml # Production Docker config
├── env.template           # Environment template
├── .env                   # Your secrets (gitignored)
├── DEPLOYMENT.md          # Full deployment guide
├── certbot/               # SSL certificates (gitignored)
│   ├── conf/             # Certificate files
│   └── www/              # ACME challenge files
├── scripts/
│   ├── backup.sh         # Create backups
│   ├── restore.sh        # Restore backups
│   ├── update.sh         # Update & redeploy
│   └── logs.sh           # View logs
└── backups/              # Backup storage (gitignored)
```

---

## Troubleshooting

### Can't access site?
```bash
# Check services are running
docker compose -f docker-compose.prod.yml ps

# Check logs
./scripts/logs.sh

# Check DNS
ping your-domain.com

# Check firewall
sudo ufw status
```

### SSL certificate issues?
```bash
# Use staging first
# Edit .env: LETSENCRYPT_STAGING=1
./deploy.sh

# Then switch to production
# Edit .env: LETSENCRYPT_STAGING=0
./deploy.sh
```

### Out of memory?
```bash
# Add swap
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```

### Application errors?
```bash
# Check Rails logs
docker compose -f docker-compose.prod.yml logs web

# Access Rails console
docker compose -f docker-compose.prod.yml exec web bin/rails console

# Check environment
docker compose -f docker-compose.prod.yml exec web env | grep RAILS
```

---

## Port Reference

- **80** - HTTP (redirects to HTTPS)
- **443** - HTTPS (main application)
- **3000** - Rails (internal, not exposed)

Make sure these ports are open in your firewall:
```bash
sudo ufw allow 80,443/tcp
sudo ufw enable
```

---

## Cost Estimates (Monthly)

| Provider | RAM | CPU | Disk | Price |
|----------|-----|-----|------|-------|
| Hetzner | 2GB | 1 | 20GB | €4 |
| DigitalOcean | 1GB | 1 | 25GB | $6 |
| Vultr | 1GB | 1 | 25GB | $5 |
| Linode | 1GB | 1 | 25GB | $5 |

All perfectly sufficient for this application!

---

## Security Checklist

- ✅ SSL certificates auto-renewing
- ✅ `.env` file gitignored
- ✅ Firewall configured (ports 22, 80, 443 only)
- ✅ SSH key authentication enabled
- ✅ Regular backups scheduled
- ✅ System updates automated

---

## Support

For detailed information, see [DEPLOYMENT.md](DEPLOYMENT.md)

**Quick help:**
- Check logs: `./scripts/logs.sh`
- Create backup: `./scripts/backup.sh`
- Update app: `./scripts/update.sh`

