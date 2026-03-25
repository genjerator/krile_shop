<<<<<<< HEAD
# Bagisto E-commerce Shop with Docker

This project sets up a complete Bagisto e-commerce platform using Docker with Laravel, MySQL, Redis, and Nginx.

## 🚀 Development vs Production

This project includes **separate Docker configurations** for different environments:

### Development Setup (`docker-compose.yml`)
- 🔓 Exposed ports for easy access (MySQL: 3309, Redis: 6381)
- 🐛 Debug mode enabled
- 📝 Detailed error messages
- 🔧 Hot-reload friendly
- 📊 No SSL required

**Quick Start Development:**
```bash
chmod +x install.sh
./install.sh
```
Access: http://localhost:8888

### Production Setup (`docker-compose.prod.yml`)
- 🔒 Secured with SSL/TLS (HTTPS)
- ⚡ Optimized with OPcache and caching
- 🛡️ Security headers enabled
- 🔐 Password-protected Redis
- 🚫 No exposed database ports
- 🔄 Auto-restart on failure
- 📦 Production-ready Nginx config

**Quick Start Production:**
```bash
cp .env.production .env
nano .env  # Configure your settings
chmod +x install.prod.sh
./install.prod.sh
```
Access: https://yourdomain.com

## Prerequisites

- Docker Desktop installed
- Docker Compose installed
- At least 4GB of RAM available for Docker

## Configuration

All credentials are managed in the `.env` file. The default `.env` file is already created with these values:

```env
DB_DATABASE=bagisto
DB_USERNAME=bagisto
DB_PASSWORD=bagisto_password
DB_ROOT_PASSWORD=root_password
REDIS_PASSWORD=
APP_URL=http://localhost
```

**You can customize these values before installation if needed.**

## Quick Start

### Option 1: Automated Installation (Recommended)

```bash
# Make the install script executable
chmod +x install.sh

# Run the installation
./install.sh
```

### Option 2: Manual Installation

```bash
# 1. Start Docker containers
docker-compose up -d --build

# 2. Wait for MySQL to initialize (about 15 seconds)

# 3. Create Bagisto project
docker-compose exec -u www-data php composer create-project bagisto/bagisto .

# 4. Copy environment file
docker-compose exec -u www-data php cp .env.example .env

# 5. Update database credentials in .env
docker-compose exec php sed -i 's/DB_HOST=127.0.0.1/DB_HOST=mysql/' .env
docker-compose exec php sed -i 's/DB_USERNAME=root/DB_USERNAME=bagisto/' .env
docker-compose exec php sed -i 's/DB_PASSWORD=/DB_PASSWORD=bagisto_password/' .env
docker-compose exec php sed -i 's/REDIS_HOST=127.0.0.1/REDIS_HOST=redis/' .env

# 6. Generate application key
docker-compose exec -u www-data php php artisan key:generate

# 7. Run Bagisto installer
docker-compose exec -u www-data php php artisan bagisto:install

# 8. Set permissions
docker-compose exec php chown -R www-data:www-data /var/www/html
docker-compose exec php chmod -R 755 /var/www/html/storage
docker-compose exec php chmod -R 755 /var/www/html/bootstrap/cache
```

## Access URLs

- **Storefront**: http://localhost:8888
- **Admin Panel**: http://localhost:8888/admin

## Default Credentials

### Admin Panel
- **Email**: admin@example.com
- **Password**: admin123

### Database Access
- **Host**: localhost
- **Port**: 3309
- **Database**: Set in `.env` file (default: bagisto)
- **Username**: Set in `.env` file (default: bagisto)
- **Password**: Set in `.env` file (default: bagisto_password)

### Root Database Access
- **Username**: root
- **Password**: Set in `.env` file (default: root_password)

## Docker Services

- **nginx**: Web server (port 8888)
- **php**: PHP 8.3 with FPM and all required extensions
- **mysql**: MySQL 8.0 database (port 3309)
- **redis**: Redis cache (port 6381)

## Useful Commands

```bash
# View logs
docker-compose logs -f

# Stop containers
docker-compose down

# Start containers
docker-compose up -d

# Restart containers
docker-compose restart

# Access PHP container
docker-compose exec php bash

# Run Artisan commands
docker-compose exec -u www-data php php artisan [command]

# Clear cache
docker-compose exec -u www-data php php artisan cache:clear
docker-compose exec -u www-data php php artisan config:clear
docker-compose exec -u www-data php php artisan view:clear

# Run migrations
docker-compose exec -u www-data php php artisan migrate

# Create admin user
docker-compose exec -u www-data php php artisan bagisto:user:create
```

## Troubleshooting

### Permission Issues
```bash
docker-compose exec php chown -R www-data:www-data /var/www/html
docker-compose exec php chmod -R 755 /var/www/html/storage
docker-compose exec php chmod -R 755 /var/www/html/bootstrap/cache
```

### Database Connection Issues
- Make sure MySQL container is running: `docker-compose ps`
- Check MySQL logs: `docker-compose logs mysql`
- Verify credentials in `.env` file inside the container

### Clear Everything and Start Fresh
```bash
docker-compose down -v
rm -rf src
./install.sh
```

## Project Structure

```
.
├── docker/
│   ├── nginx/
│   │   ├── default.conf           # Development Nginx config
│   │   └── default.prod.conf      # Production Nginx config (SSL, security headers)
│   ├── php/
│   │   ├── Dockerfile             # Development PHP container
│   │   ├── Dockerfile.prod        # Production PHP container (OPcache)
│   │   ├── php.prod.ini           # Production PHP settings
│   │   └── opcache.ini            # OPcache configuration
│   └── mysql/
│       └── my.cnf                 # Production MySQL optimization
├── src/                           # Bagisto application (created during installation)
├── docker-compose.yml             # Development configuration
├── docker-compose.prod.yml        # Production configuration
├── install.sh                     # Development installation script
├── install.prod.sh                # Production installation script
├── .env.production                # Production environment template
└── README.md
```

## File Comparison: Development vs Production

| Component | Development | Production |
|-----------|-------------|------------|
| **Docker Compose** | `docker-compose.yml` | `docker-compose.prod.yml` |
| **Install Script** | `install.sh` | `install.prod.sh` |
| **Nginx Config** | `default.conf` | `default.prod.conf` |
| **PHP Container** | `Dockerfile` | `Dockerfile.prod` |
| **Environment** | `.env` | `.env` (from `.env.production`) |
| **Ports** | 8888, 3309, 6381 | 80, 443 (SSL) |
| **Debug** | Enabled | Disabled |
| **OPcache** | Disabled | Enabled |
| **SSL** | No | Yes (Let's Encrypt) |
| **Security** | Basic | Hardened |

## Features

- Latest Bagisto e-commerce platform (v2.4.1)
- Laravel framework
- MySQL 8.0 database
- Redis caching
- Nginx web server
- PHP 8.3 with all required extensions (including calendar, intl, GD, etc.)
- Persistent data volumes
- Easy development setup
- Production-ready with SSL support

## Production Deployment on VPS

This project includes separate Docker configurations for development and production environments:

- **Development**: `docker-compose.yml` - Exposed ports, no SSL, debug enabled
- **Production**: `docker-compose.prod.yml` - Optimized, SSL support, security hardened

### Production Features

- ✅ **Separate production Docker configuration** (`docker-compose.prod.yml`)
- ✅ **Optimized PHP settings** with OPcache enabled
- ✅ **Production-ready Nginx** with SSL/TLS and security headers
- ✅ **MySQL optimization** with custom configuration
- ✅ **Redis password protection** for cache security
- ✅ **No exposed database ports** (internal network only)
- ✅ **Automatic restart policy** for all containers
- ✅ **Persistent volumes** for data and Redis cache
- ✅ **GZIP compression** enabled
- ✅ **Static asset caching** configured

### Prerequisites

- Ubuntu 20.04+ or Debian 11+ VPS
- Root or sudo access
- Domain name pointing to your VPS IP
- At least 2GB RAM and 20GB storage
- SSH access to the server

### Step 1: Initial Server Setup

```bash
# Update system packages
sudo apt update && sudo apt upgrade -y

# Install required packages
sudo apt install -y curl git ufw

# Configure firewall
sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
```

### Step 2: Install Docker and Docker Compose

```bash
# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Add your user to docker group
sudo usermod -aG docker $USER

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Verify installation
docker --version
docker-compose --version

# Log out and back in for group changes to take effect
exit
```

### Step 3: Clone and Configure the Project

```bash
# SSH back into your server
ssh your_user@your_server_ip

# Clone your repository or upload files
git clone <your-repo-url> /opt/bagisto
# OR
# Upload files via SCP: scp -r ./krile_shop your_user@your_server_ip:/opt/bagisto

cd /opt/bagisto
```

### Step 4: Configure Production Environment

```bash
# Copy production environment template
cp .env.production .env

# Edit .env file with your production settings
nano .env
```

**Important**: Update the `.env` file with **strong passwords** and your actual domain:

```env
# Database Configuration - USE STRONG PASSWORDS
DB_DATABASE=bagisto_prod
DB_USERNAME=bagisto_user
DB_PASSWORD=YOUR_STRONG_DB_PASSWORD_HERE
DB_ROOT_PASSWORD=YOUR_STRONG_ROOT_PASSWORD_HERE

# Redis Configuration - USE STRONG PASSWORD
REDIS_PASSWORD=YOUR_STRONG_REDIS_PASSWORD_HERE

# App Configuration - USE YOUR ACTUAL DOMAIN
APP_URL=https://yourdomain.com
```

**Generate strong passwords**:
```bash
# Generate random passwords
openssl rand -base64 32
```

### Step 5: Install SSL Certificate (Let's Encrypt)

```bash
# Install Certbot
sudo apt install -y certbot

# Stop nginx if running
docker-compose down

# Obtain SSL certificate (replace with your domain)
sudo certbot certonly --standalone -d yourdomain.com -d www.yourdomain.com

# Certificates will be saved to:
# /etc/letsencrypt/live/yourdomain.com/fullchain.pem
# /etc/letsencrypt/live/yourdomain.com/privkey.pem
```

### Step 6: Run Production Installation

The production installation script (`install.prod.sh`) will automatically:
- Configure Nginx with your domain and SSL
- Build production-optimized Docker containers
- Install and configure Bagisto
- Set up security and optimizations

```bash
# Make production install script executable
chmod +x install.prod.sh

# Run production installation
./install.prod.sh
```

The script will:
1. ✅ Check for `.env` file
2. ✅ Prompt for your domain name
3. ✅ Configure Nginx with SSL
4. ✅ Build production-optimized containers
5. ✅ Install Bagisto
6. ✅ Configure all production settings
7. ✅ Optimize for production (cache, OPcache, etc.)
8. ✅ Set proper permissions

### Step 7: Verify Production Configuration

```bash
# Check all containers are running
docker-compose -f docker-compose.prod.yml ps

# Check Nginx configuration
docker-compose -f docker-compose.prod.yml exec nginx nginx -t

# Check PHP configuration
docker-compose -f docker-compose.prod.yml exec php php -i | grep -E "opcache|memory_limit"

# View logs
docker-compose -f docker-compose.prod.yml logs -f
```

### Step 8: Set Up Auto-Start on Reboot

```bash
# Create systemd service
sudo nano /etc/systemd/system/bagisto.service
```

Add this content:

```ini
[Unit]
Description=Bagisto E-commerce Docker Compose
Requires=docker.service
After=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/opt/bagisto
ExecStart=/usr/local/bin/docker-compose -f docker-compose.prod.yml up -d
ExecStop=/usr/local/bin/docker-compose -f docker-compose.prod.yml down
TimeoutStartSec=0

[Install]
WantedBy=multi-user.target
```

Enable the service:

```bash
sudo systemctl daemon-reload
sudo systemctl enable bagisto.service
sudo systemctl start bagisto.service
```

### Step 9: Set Up Automated Backups

```bash
# Create backup script
sudo nano /opt/bagisto/backup.sh
```

Add this content:

```bash
#!/bin/bash
BACKUP_DIR="/opt/bagisto/backups"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p $BACKUP_DIR

# Load environment variables
cd /opt/bagisto
export $(grep -v '^#' .env | xargs)

# Backup database
docker-compose -f docker-compose.prod.yml exec -T mysql mysqldump -u ${DB_USERNAME} -p${DB_PASSWORD} ${DB_DATABASE} > $BACKUP_DIR/db_backup_$DATE.sql

# Backup uploaded files
tar -czf $BACKUP_DIR/files_backup_$DATE.tar.gz -C /opt/bagisto/src/storage/app public

# Keep only last 7 days of backups
find $BACKUP_DIR -name "*.sql" -mtime +7 -delete
find $BACKUP_DIR -name "*.tar.gz" -mtime +7 -delete

echo "Backup completed: $DATE"
```

Make it executable and schedule:

```bash
chmod +x /opt/bagisto/backup.sh

# Add to crontab (daily at 2 AM)
(crontab -l 2>/dev/null; echo "0 2 * * * /opt/bagisto/backup.sh >> /var/log/bagisto_backup.log 2>&1") | crontab -
```

### Step 10: Set Up SSL Auto-Renewal

```bash
# Test certificate renewal
sudo certbot renew --dry-run

# Add cron job for auto-renewal
(crontab -l 2>/dev/null; echo "0 3 * * * certbot renew --quiet --post-hook 'docker-compose -f /opt/bagisto/docker-compose.prod.yml restart nginx'") | crontab -
```

### Step 11: Configure Email (Production)

Update Bagisto's `.env` file inside the container:

```bash
docker-compose -f docker-compose.prod.yml exec php nano .env
```

Add your SMTP settings:

```env
MAIL_MAILER=smtp
MAIL_HOST=smtp.gmail.com
MAIL_PORT=587
MAIL_USERNAME=your-email@gmail.com
MAIL_PASSWORD=your-app-password
MAIL_ENCRYPTION=tls
MAIL_FROM_ADDRESS="noreply@yourdomain.com"
MAIL_FROM_NAME="${APP_NAME}"
```

### Step 12: Monitoring and Logs

```bash
# View all logs
docker-compose -f docker-compose.prod.yml logs -f

# View specific service logs
docker-compose -f docker-compose.prod.yml logs -f nginx
docker-compose -f docker-compose.prod.yml logs -f php
docker-compose -f docker-compose.prod.yml logs -f mysql

# Check container status
docker-compose -f docker-compose.prod.yml ps

# Monitor resource usage
docker stats
```

### Production Optimization (Already Included)

The production setup includes these optimizations by default:

- ✅ **OPcache enabled** - Pre-configured in `docker/php/opcache.ini`
- ✅ **PHP optimized** - Production settings in `docker/php/php.prod.ini`
- ✅ **MySQL tuned** - Performance settings in `docker/mysql/my.cnf`
- ✅ **Nginx compression** - GZIP enabled in Nginx config
- ✅ **Static caching** - 1-year cache for assets
- ✅ **Security headers** - HSTS, X-Frame-Options, etc.

### Maintenance Commands

```bash
# Update Bagisto
cd /opt/bagisto
docker-compose -f docker-compose.prod.yml exec -u www-data php composer update
docker-compose -f docker-compose.prod.yml exec -u www-data php php artisan migrate
docker-compose -f docker-compose.prod.yml exec -u www-data php php artisan optimize

# Restart all containers
docker-compose -f docker-compose.prod.yml restart

# View disk usage
docker system df

# Clean up unused Docker resources
docker system prune -a
```

### Troubleshooting Production Issues

```bash
# Check if all containers are running
docker-compose -f docker-compose.prod.yml ps

# Restart specific service
docker-compose -f docker-compose.prod.yml restart nginx

# Check nginx configuration
docker-compose -f docker-compose.prod.yml exec nginx nginx -t

# Check Laravel logs
docker-compose -f docker-compose.prod.yml exec php tail -f storage/logs/laravel.log

# Clear all caches
docker-compose -f docker-compose.prod.yml exec -u www-data php php artisan cache:clear
docker-compose -f docker-compose.prod.yml exec -u www-data php php artisan config:clear
docker-compose -f docker-compose.prod.yml exec -u www-data php php artisan view:clear
```

### Security Checklist

- ✅ Change all default passwords
- ✅ Enable firewall (UFW)
- ✅ Install SSL certificate
- ✅ Set `APP_DEBUG=false`
- ✅ Set `APP_ENV=production`
- ✅ Configure proper file permissions
- ✅ Set up automated backups
- ✅ Enable auto-SSL renewal
- ✅ Use strong database passwords
- ✅ Keep Docker and packages updated
- ✅ Monitor logs regularly
- ✅ Set up Redis password (if exposed)

### Production Access URLs

- **Storefront**: https://yourdomain.com
- **Admin Panel**: https://yourdomain.com/admin
- **Database**: localhost:3309 (accessible only from server)

### Additional Resources

- [Bagisto Documentation](https://devdocs.bagisto.com/)
- [Docker Documentation](https://docs.docker.com/)
- [Let's Encrypt Documentation](https://letsencrypt.org/docs/)
- [Laravel Deployment Guide](https://laravel.com/docs/deployment)

## Automated Deployment with GitHub Actions

This project includes automated deployment using GitHub Actions. See [DEPLOYMENT.md](DEPLOYMENT.md) for detailed setup instructions.

### Quick Setup

1. **Generate SSH key pair** for GitHub Actions
2. **Add SSH public key** to your VPS
3. **Configure GitHub Secrets**:
   - `SSH_PRIVATE_KEY` - Private SSH key
   - `SERVER_HOST` - VPS IP address
   - `SERVER_USER` - SSH username
   - `PROJECT_DIR` - Project path (`/opt/bagisto`)
   - `APP_URL` - Your domain URL
4. **Push to main branch** - Automatic deployment!

### Workflows Included

- **Test Workflow** - Runs tests on feature branches
- **Deploy Workflow** - Deploys to production on main branch
- **Manual Deploy** - Trigger deployment manually from GitHub

### Deployment Process

```bash
# Automatic on git push to main
git push origin main

# Or trigger manually from GitHub Actions tab
```

The `deploy.sh` script automatically:
- ✅ Creates database backup
- ✅ Pulls latest code
- ✅ Updates dependencies
- ✅ Runs migrations
- ✅ Clears caches
- ✅ Restarts services
- ✅ Verifies deployment

For complete setup instructions, see [DEPLOYMENT.md](DEPLOYMENT.md).

## License

This Docker setup is open source. Bagisto is licensed under the Open Software License (OSL 3.0).
=======
<p align="center"><a href="https://laravel.com" target="_blank"><img src="https://raw.githubusercontent.com/laravel/art/master/logo-lockup/5%20SVG/2%20CMYK/1%20Full%20Color/laravel-logolockup-cmyk-red.svg" width="400" alt="Laravel Logo"></a></p>

<p align="center">
<a href="https://github.com/laravel/framework/actions"><img src="https://github.com/laravel/framework/workflows/tests/badge.svg" alt="Build Status"></a>
<a href="https://packagist.org/packages/laravel/framework"><img src="https://img.shields.io/packagist/dt/laravel/framework" alt="Total Downloads"></a>
<a href="https://packagist.org/packages/laravel/framework"><img src="https://img.shields.io/packagist/v/laravel/framework" alt="Latest Stable Version"></a>
<a href="https://packagist.org/packages/laravel/framework"><img src="https://img.shields.io/packagist/l/laravel/framework" alt="License"></a>
</p>

## About Laravel

Laravel is a web application framework with expressive, elegant syntax. We believe development must be an enjoyable and creative experience to be truly fulfilling. Laravel takes the pain out of development by easing common tasks used in many web projects, such as:

- [Simple, fast routing engine](https://laravel.com/docs/routing).
- [Powerful dependency injection container](https://laravel.com/docs/container).
- Multiple back-ends for [session](https://laravel.com/docs/session) and [cache](https://laravel.com/docs/cache) storage.
- Expressive, intuitive [database ORM](https://laravel.com/docs/eloquent).
- Database agnostic [schema migrations](https://laravel.com/docs/migrations).
- [Robust background job processing](https://laravel.com/docs/queues).
- [Real-time event broadcasting](https://laravel.com/docs/broadcasting).

Laravel is accessible, powerful, and provides tools required for large, robust applications.

## Learning Laravel

Laravel has the most extensive and thorough [documentation](https://laravel.com/docs) and video tutorial library of all modern web application frameworks, making it a breeze to get started with the framework.

In addition, [Laracasts](https://laracasts.com) contains thousands of video tutorials on a range of topics including Laravel, modern PHP, unit testing, and JavaScript. Boost your skills by digging into our comprehensive video library.

You can also watch bite-sized lessons with real-world projects on [Laravel Learn](https://laravel.com/learn), where you will be guided through building a Laravel application from scratch while learning PHP fundamentals.

## Agentic Development

Laravel's predictable structure and conventions make it ideal for AI coding agents like Claude Code, Cursor, and GitHub Copilot. Install [Laravel Boost](https://laravel.com/docs/ai) to supercharge your AI workflow:

```bash
composer require laravel/boost --dev

php artisan boost:install
```

Boost provides your agent 15+ tools and skills that help agents build Laravel applications while following best practices.

## Contributing

Thank you for considering contributing to the Laravel framework! The contribution guide can be found in the [Laravel documentation](https://laravel.com/docs/contributions).

## Code of Conduct

In order to ensure that the Laravel community is welcoming to all, please review and abide by the [Code of Conduct](https://laravel.com/docs/contributions#code-of-conduct).

## Security Vulnerabilities

If you discover a security vulnerability within Laravel, please send an e-mail to Taylor Otwell via [taylor@laravel.com](mailto:taylor@laravel.com). All security vulnerabilities will be promptly addressed.

## License

The Laravel framework is open-sourced software licensed under the [MIT license](https://opensource.org/licenses/MIT).
>>>>>>> 337b89af3dde2f61e70f95149e28ed1b16a93842
