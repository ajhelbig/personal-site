# Personal Site - Complete Guide

**A Rails 8 personal website with Docker deployment, SSL certificates, and nginx reverse proxy.**

This guide covers both **development** (local work) and **production deployment** (hosting on a cheap VPS).

---

## 📋 Table of Contents

- [Quick Start (Development)](#quick-start-development)
- [Production Deployment](#production-deployment)
- [Architecture Overview](#architecture-overview)
- [Common Commands](#common-commands)
- [Troubleshooting](#troubleshooting)
- [Cost & Hosting](#cost--hosting)
- [Learning Resources](#learning-resources)

---

## 🚀 Quick Start (Development)

### Start Your Development Environment

```bash
cd /root/personal-site
docker-compose up
# Visit https://drewbit.dev
```

### The 3 Containers

Your development environment uses **3 Docker containers**:

1. **`web`** - Rails application (port 3000 internally)
2. **`nginx`** - Reverse proxy handling SSL (ports 80/443)
3. **`certbot`** - Automatic SSL certificate renewal

### Request Flow

```
User → nginx (443, SSL) → Rails (3000) → Response
```

### Common Development Tasks

```bash
# Start services
docker-compose up          # Foreground
docker-compose up -d       # Background

# Stop services
docker-compose down

# View logs
docker-compose logs -f web

# Rails console
docker-compose exec web rails console

# Generate controller
docker-compose exec web rails g controller Pages home

# Run migrations
docker-compose exec web rails db:migrate

# Access container shell
docker-compose exec web bash

# Rebuild (after Gemfile changes)
docker-compose down
docker-compose build
docker-compose up
```

### Key Files

| File | Purpose |
|------|---------|
| `config/routes.rb` | URL routing |
| `app/controllers/` | Request handlers |
| `app/views/` | HTML templates |
| `app/models/` | Database models |
| `nginx/nginx.conf` | Web server config |
| `docker-compose.yml` | Dev orchestration |
| `Dockerfile.dev` | Dev container build |

---

## 🌐 Production Deployment

Your project is **completely self-contained** and can deploy to **any** server with Docker for **$4-10/month**.

### What You Get

✅ **One-command deployment** - Just run `./deploy.sh`  
✅ **Automatic SSL certificates** - Let's Encrypt setup & renewal  
✅ **80-95% cost savings** - $4-6/mo vs $25-50/mo  
✅ **Complete portability** - Works on any Docker host  
✅ **Helper scripts** - Backup, update, logs, restore  
✅ **Production-ready** - Health checks, auto-restart, persistent data  

### Quick Deployment

```bash
# 1. Get a VPS ($4-6/month)
#    Hetzner (€4), DigitalOcean ($6), Vultr ($5)

# 2. Install Docker
curl -fsSL https://get.docker.com | sh

# 3. Point domain to server IP

# 4. Clone repository
git clone <your-repo>
cd personal-site

# 5. Configure environment
cp env.template .env
nano .env  # Add: DOMAIN, LETSENCRYPT_EMAIL, RAILS_MASTER_KEY

# 6. Deploy!
./deploy.sh
```

**Your site will be live with SSL in 2-3 minutes!** 🎉

### Environment Configuration

Edit `.env` with these required values:

```bash
DOMAIN=your-domain.com
ADDITIONAL_DOMAINS=www.your-domain.com
LETSENCRYPT_EMAIL=your@email.com
LETSENCRYPT_STAGING=0  # 1 for testing, 0 for production
RAILS_MASTER_KEY=your_secret_key  # From config/master.key
```

Optional performance tuning:

```bash
WEB_CONCURRENCY=2      # Puma workers
RAILS_MAX_THREADS=5    # Threads per worker
```

### Production Files Created

```
personal-site/
├── deploy.sh                   # Main deployment script
├── docker-compose.prod.yml     # Production orchestration
├── env.template                # Environment template
├── .env                        # Your secrets (gitignored)
├── scripts/
│   ├── backup.sh              # Create backups
│   ├── restore.sh             # Restore backups
│   ├── update.sh              # Update & redeploy
│   └── logs.sh                # View logs
├── certbot/                   # SSL certs (gitignored)
└── backups/                   # Backups (gitignored)
```

### Server Setup Steps

**1. Get a VPS**

| Provider | Price | RAM | Recommended |
|----------|-------|-----|-------------|
| Hetzner | €4/mo | 2GB | ⭐ Best value |
| DigitalOcean | $6/mo | 1GB | Great docs |
| Vultr | $5/mo | 1GB | Good global reach |
| Linode | $5/mo | 1GB | Excellent support |

**2. Install Docker**

```bash
sudo apt update && sudo apt upgrade -y
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
docker --version
```

**3. Configure DNS**

Add A records for your domain:

```
Type: A
Name: @
Value: <server-ip>

Type: A  
Name: www
Value: <server-ip>
```

Wait 5-60 minutes, then verify: `ping your-domain.com`

**4. Deploy**

```bash
git clone <your-repo>
cd personal-site
cp env.template .env
nano .env  # Fill in your values
./deploy.sh
```

---

## 🏗️ Architecture Overview

### Production Architecture

```
Internet (Port 443)
       ↓
Nginx (Reverse Proxy)
  - SSL Termination
  - Static Files
  - Request Forwarding
       ↓
Rails Application (Port 3000)
  - Business Logic
  - Database (SQLite)
  - File Storage

Certbot (Background)
  - SSL Auto-Renewal (every 12h)
  - Let's Encrypt Integration
```

### Data Persistence

All data persists across deployments:

- **Database** → Docker volume `rails_db`
- **Uploaded files** → Docker volume `rails_storage`
- **Logs** → Docker volume `rails_log`
- **SSL certificates** → Mounted from `./certbot/conf`

Even if you rebuild containers, your data is safe!

### Security Features

✅ **Automatic SSL** - Let's Encrypt with auto-renewal  
✅ **Secrets management** - All sensitive data in gitignored `.env`  
✅ **Modern TLS** - Latest protocols and ciphers  
✅ **Isolated containers** - Services separated  
✅ **Minimal exposure** - Only ports 80/443 open  
✅ **Health checks** - Auto-restart on failure  

---

## 💻 Common Commands

### Production Deployment

```bash
# Initial deployment
./deploy.sh

# Update application
./scripts/update.sh

# View logs
./scripts/logs.sh              # All services
./scripts/logs.sh web          # Just Rails
./scripts/logs.sh nginx        # Just nginx

# Restart services
docker compose -f docker-compose.prod.yml restart
docker compose -f docker-compose.prod.yml restart web
```

### Backups & Restore

```bash
# Create backup
./scripts/backup.sh

# List backups
ls -lh backups/

# Restore backup
./scripts/restore.sh backup_20240101_120000.tar.gz
```

### Database Operations

```bash
# Rails console
docker compose -f docker-compose.prod.yml exec web bin/rails console

# Run migrations
docker compose -f docker-compose.prod.yml exec web bin/rails db:migrate

# Seed database
docker compose -f docker-compose.prod.yml exec web bin/rails db:seed
```

### Service Management

```bash
# Check status
docker compose -f docker-compose.prod.yml ps

# Stop all
docker compose -f docker-compose.prod.yml down

# Start all
docker compose -f docker-compose.prod.yml up -d

# Rebuild images
docker compose -f docker-compose.prod.yml build --no-cache
```

### SSL Certificates

```bash
# Manual renewal
docker compose -f docker-compose.prod.yml run --rm certbot renew
docker compose -f docker-compose.prod.yml exec nginx nginx -s reload

# Check expiry
docker compose -f docker-compose.prod.yml exec nginx \
  openssl x509 -in /etc/letsencrypt/live/YOUR_DOMAIN/cert.pem -noout -dates
```

---

## 🐛 Troubleshooting

### Development Issues

**Rails won't start?**

```bash
docker-compose exec web rm -f tmp/pids/server.pid
docker-compose restart web
```

**Port 80/443 already in use?**

```bash
docker-compose down
# Or check: sudo lsof -i :80
```

**Need to rebuild after Gemfile changes?**

```bash
docker-compose down
docker-compose build
docker-compose up
```

### Production Issues

**Can't access site?**

```bash
# Check services
docker compose -f docker-compose.prod.yml ps

# Check logs
./scripts/logs.sh

# Verify DNS
ping your-domain.com

# Check firewall
sudo ufw allow 80,443/tcp
sudo ufw enable
```

**SSL certificate fails?**

```bash
# Use staging mode first (to avoid rate limits)
# Edit .env: LETSENCRYPT_STAGING=1
./deploy.sh

# Once working, switch to production
# Edit .env: LETSENCRYPT_STAGING=0
./deploy.sh
```

**Out of memory?**

```bash
# Add swap space
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```

**Application errors?**

```bash
# Check logs
docker compose -f docker-compose.prod.yml logs web

# Wrong RAILS_MASTER_KEY? Check .env file

# Database migration needed?
docker compose -f docker-compose.prod.yml exec web bin/rails db:migrate
```

### nginx Configuration

**Test config:**

```bash
docker-compose exec nginx nginx -t
```

**Reload nginx:**

```bash
docker-compose exec nginx nginx -s reload
```

### SSL Details

Your certificates cover:
- `drewbit.dev`
- `www.drewbit.dev`

Auto-renewal runs every 12 hours. nginx reloads every 6 hours to pick up renewed certificates.

---

## 💰 Cost & Hosting

### Cost Comparison

| Platform | Before | After | Savings |
|----------|--------|-------|---------|
| Heroku | $25-50/mo | **€4-6/mo** | **90%** |
| AWS/GCP | $20-100/mo | **€4-6/mo** | **95%** |
| Managed Rails | $30-100/mo | **€4-6/mo** | **92%** |

### Recommended VPS Providers

| Provider | Plan | Price | RAM | CPU | Disk |
|----------|------|-------|-----|-----|------|
| **Hetzner** ⭐ | CX11 | €4/mo | 2GB | 1 | 20GB |
| **DigitalOcean** | Basic | $6/mo | 1GB | 1 | 25GB |
| **Vultr** | Regular | $5/mo | 1GB | 1 | 25GB |
| **Linode** | Nanode | $5/mo | 1GB | 1 | 25GB |

All are perfectly sufficient for a personal site!

### System Requirements

**Minimum:**
- 1GB RAM (2GB recommended)
- 1 CPU core
- 10GB disk space
- Ubuntu 20.04+ (or any Linux with Docker)

### Ports Used

- **80** - HTTP (redirects to HTTPS)
- **443** - HTTPS (main application)
- **3000** - Rails (internal only)
- **22** - SSH (server access)

**Firewall setup:**

```bash
sudo ufw allow 22,80,443/tcp
sudo ufw enable
```

---

## 📚 Learning Resources

### Rails

- [Rails Guides](https://guides.rubyonrails.org/) - Official documentation
- [Rails Getting Started](https://guides.rubyonrails.org/getting_started.html) - Tutorial
- [Rails API Docs](https://api.rubyonrails.org/) - Reference

### Docker

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Reference](https://docs.docker.com/compose/)

### nginx

- [nginx Beginner's Guide](http://nginx.org/en/docs/beginners_guide.html)
- [nginx Documentation](https://nginx.org/en/docs/)

### SSL/TLS

- [Let's Encrypt Documentation](https://letsencrypt.org/docs/)
- [SSL Labs](https://www.ssllabs.com/ssltest/) - Test your SSL

### Your First Feature

**Create a homepage:**

```bash
# 1. Generate controller
docker-compose exec web rails g controller Pages home

# 2. Set as root route in config/routes.rb
Rails.application.routes.draw do
  root "pages#home"
end

# 3. Edit app/views/pages/home.html.erb
<h1>Welcome to My Personal Site!</h1>
<p>Built with Rails 8 🚀</p>

# 4. Visit https://drewbit.dev
```

---

## 🔐 Security Checklist

### Development

- ✅ SSL certificates (Let's Encrypt) installed
- ✅ Auto-renewal enabled
- ✅ `.env` files gitignored
- ✅ `config/master.key` gitignored

### Production

- ✅ Firewall configured (ports 22, 80, 443 only)
- ✅ SSH key authentication enabled
- ✅ Password auth disabled
- ✅ Regular backups scheduled
- ✅ System updates automated
- ✅ SSL certificates auto-renewing
- ✅ Modern TLS protocols only

### What's Gitignored

**Protected from version control:**

- ❌ `.env` (secrets)
- ❌ `certbot/` (SSL certificates)
- ❌ `backups/` (database backups)
- ❌ `*.sqlite3` (database files)
- ❌ `config/master.key` (Rails secret)
- ❌ `log/*` (log files)
- ❌ `tmp/*` (temporary files)

Your `.gitignore` has **75+ security rules** to protect sensitive data!

---

## 🆚 Deployment Comparison

### This Setup vs Alternatives

**vs Heroku:**
- 💰 Cost: $4/mo vs $25/mo minimum
- 🎛️ Control: Full server access vs limited
- 🚀 Performance: Dedicated resources vs shared

**vs Kamal:**
- 📖 Simpler: No Ruby on server needed
- 🔍 Transparent: Plain docker-compose
- 📚 Easier learning curve

**vs Kubernetes:**
- 🎯 Complexity: Much simpler setup
- 💵 Cost: Single VPS vs cluster
- 🎓 Perfect for: Personal sites & small apps

**vs Manual Setup:**
- ⚡ Speed: Deploy in minutes vs hours
- 🔄 Consistency: Same every time
- 📖 Documentation: Fully documented

---

## 🎯 Use Cases

### Perfect For

✅ Personal websites & portfolios  
✅ Side projects & MVPs  
✅ Small business sites  
✅ Learning & experimentation  
✅ Low-traffic apps (< 10k visitors/month)  
✅ Budget-conscious deployments  

### Not Ideal For

❌ High-traffic production apps (use Kubernetes)  
❌ Multi-region deployments  
❌ Applications needing auto-scaling  
❌ Teams wanting managed infrastructure  

---

## 📈 Next Steps

### Immediate

1. ✅ Get your development environment running: `docker-compose up`
2. 🏠 Create your homepage (see "Your First Feature" above)
3. 📝 Add an About page
4. 💼 Add a Projects/Portfolio section

### Short Term

5. 🎨 Style your site with CSS (Tailwind is included)
6. 📊 Add a database model (blog posts, projects, etc.)
7. 📚 Learn Rails routing, controllers, views
8. 🚀 Deploy to production when ready

### Long Term

9. 🔧 Add features (contact form, admin panel, etc.)
10. 📱 Make it responsive
11. ⚡ Optimize performance
12. 📊 Add analytics
13. 🔄 Set up CI/CD (GitHub Actions)

---

## 🎁 What You've Learned

By using this setup, you're gaining experience with:

1. **Rails** - Modern web framework
2. **Docker** - Containerization & orchestration
3. **nginx** - Reverse proxy & web server
4. **SSL/TLS** - Security & certificates
5. **Linux** - Server administration
6. **DevOps** - Deployment automation
7. **Cost optimization** - Running production cheaply

---

## 📞 Support & Help

### Quick Help

- **Check logs**: `./scripts/logs.sh`
- **Create backup**: `./scripts/backup.sh`
- **Update app**: `./scripts/update.sh`
- **Check status**: `docker compose -f docker-compose.prod.yml ps`

### Troubleshooting Order

1. Check application logs
2. Verify service status
3. Test nginx configuration
4. Check DNS settings
5. Verify `.env` values
6. Review firewall rules

### Common Issues

- **SSL fails** → Use staging mode first
- **Out of memory** → Add swap space
- **Can't connect** → Check firewall
- **Rails won't start** → Verify RAILS_MASTER_KEY

---

## 🎉 Summary

You have a **complete Rails development and deployment system** with:

- ✅ Local development with Docker
- ✅ Production deployment ($4-6/month)
- ✅ Automatic SSL certificates
- ✅ One-command deployment
- ✅ Backup/restore scripts
- ✅ Complete portability
- ✅ 90% cost savings vs managed hosting

**Start building your personal site today!** 🚀

---

## 📄 Additional Documentation

For more detailed information, see individual files in this directory:

- `QUICKSTART.md` - Quick development start
- `SETUP_GUIDE.md` - Detailed development setup
- `DEPLOYMENT.md` - Full production deployment guide
- `DOCKER_DEPLOYMENT_SETUP.md` - Architecture details
- `QUICK_REFERENCE.md` - Command cheat sheet
- `MIGRATION_NOTES.md` - Migration information

---

*Last updated: October 2025*  
*Project: drewbit.dev personal site*  
*Built with Rails 8, Docker, nginx, and Let's Encrypt*
