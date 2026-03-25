#!/bin/bash

<<<<<<< HEAD
# Bagisto Production Deployment Script
# This script deploys updates to a running production instance

set -e  # Exit on any error

echo "🚀 Starting Bagisto Deployment..."

# Configuration
PROJECT_DIR="/opt/bagisto"
BACKUP_DIR="$PROJECT_DIR/backups"
COMPOSE_FILE="docker-compose.prod.yml"
DATE=$(date +%Y%m%d_%H%M%S)

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as correct user
if [ "$EUID" -eq 0 ]; then
    log_error "Do not run this script as root"
    exit 1
fi

# Navigate to project directory
cd $PROJECT_DIR || { log_error "Project directory not found: $PROJECT_DIR"; exit 1; }

# Load environment variables
if [ -f .env ]; then
    log_info "Loading environment variables..."
    export $(grep -v '^#' .env | xargs)
else
    log_error ".env file not found!"
    exit 1
fi

# Step 1: Create backup
log_info "Creating backup..."
mkdir -p $BACKUP_DIR

# Backup database
log_info "Backing up database..."
docker-compose -f $COMPOSE_FILE exec -T mysql mysqldump \
    -u ${DB_USERNAME} \
    -p${DB_PASSWORD} \
    ${DB_DATABASE} > $BACKUP_DIR/db_backup_$DATE.sql

if [ $? -eq 0 ]; then
    log_info "Database backup created: db_backup_$DATE.sql"
else
    log_error "Database backup failed!"
    exit 1
fi

# Backup files
log_info "Backing up uploaded files..."
tar -czf $BACKUP_DIR/files_backup_$DATE.tar.gz -C src/storage/app public 2>/dev/null || true

# Step 2: Pull latest code
log_info "Pulling latest code from repository..."
git fetch origin
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
log_info "Current branch: $CURRENT_BRANCH"

# Check if there are changes
if git diff --quiet origin/$CURRENT_BRANCH; then
    log_warn "No changes detected. Skipping deployment."
    exit 0
fi

git pull origin $CURRENT_BRANCH

# Step 3: Update dependencies
log_info "Updating dependencies..."
docker-compose -f $COMPOSE_FILE exec -u www-data php composer install --no-dev --optimize-autoloader --no-interaction

# Step 4: Run migrations
log_info "Running database migrations..."
docker-compose -f $COMPOSE_FILE exec -u www-data php php artisan migrate --force

if [ $? -ne 0 ]; then
    log_error "Migration failed! Rolling back..."
    # Restore database from backup
    docker-compose -f $COMPOSE_FILE exec -T mysql mysql \
        -u ${DB_USERNAME} \
        -p${DB_PASSWORD} \
        ${DB_DATABASE} < $BACKUP_DIR/db_backup_$DATE.sql
    log_error "Database restored from backup"
    exit 1
fi

# Step 5: Clear and rebuild caches
log_info "Clearing caches..."
docker-compose -f $COMPOSE_FILE exec -u www-data php php artisan cache:clear
docker-compose -f $COMPOSE_FILE exec -u www-data php php artisan config:clear
docker-compose -f $COMPOSE_FILE exec -u www-data php php artisan view:clear
docker-compose -f $COMPOSE_FILE exec -u www-data php php artisan route:clear

log_info "Rebuilding caches..."
docker-compose -f $COMPOSE_FILE exec -u www-data php php artisan config:cache
docker-compose -f $COMPOSE_FILE exec -u www-data php php artisan route:cache
docker-compose -f $COMPOSE_FILE exec -u www-data php php artisan view:cache

# Step 6: Optimize autoloader
log_info "Optimizing autoloader..."
docker-compose -f $COMPOSE_FILE exec -u www-data php composer dump-autoload --optimize

# Step 7: Set permissions
log_info "Setting correct permissions..."
docker-compose -f $COMPOSE_FILE exec php chown -R www-data:www-data /var/www/html
docker-compose -f $COMPOSE_FILE exec php chmod -R 755 /var/www/html/storage
docker-compose -f $COMPOSE_FILE exec php chmod -R 755 /var/www/html/bootstrap/cache

# Step 8: Rebuild containers if Dockerfile changed
if git diff --name-only HEAD@{1} HEAD | grep -q "docker/"; then
    log_info "Docker configuration changed. Rebuilding containers..."
    docker-compose -f $COMPOSE_FILE up -d --build
else
    log_info "Restarting services..."
    docker-compose -f $COMPOSE_FILE restart php nginx
fi

# Step 9: Health check
log_info "Performing health check..."
sleep 5

# Check if containers are running
if ! docker-compose -f $COMPOSE_FILE ps | grep -q "Up"; then
    log_error "Containers failed to start!"
    exit 1
fi

# Check HTTP response
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" https://localhost/ -k)
if [ "$HTTP_CODE" == "200" ] || [ "$HTTP_CODE" == "302" ]; then
    log_info "Health check passed (HTTP $HTTP_CODE)"
else
    log_warn "Health check returned HTTP $HTTP_CODE"
fi

# Step 10: Clean up old backups (keep last 7 days)
log_info "Cleaning up old backups..."
find $BACKUP_DIR -name "db_backup_*.sql" -mtime +7 -delete 2>/dev/null || true
find $BACKUP_DIR -name "files_backup_*.tar.gz" -mtime +7 -delete 2>/dev/null || true

# Step 11: Log deployment
echo "Deployment completed at $(date)" >> $PROJECT_DIR/deployment.log
echo "Branch: $CURRENT_BRANCH" >> $PROJECT_DIR/deployment.log
echo "Commit: $(git rev-parse HEAD)" >> $PROJECT_DIR/deployment.log
echo "---" >> $PROJECT_DIR/deployment.log

log_info "✅ Deployment completed successfully!"
log_info "Backup location: $BACKUP_DIR/db_backup_$DATE.sql"
log_info "Check logs: docker-compose -f $COMPOSE_FILE logs -f"

exit 0
=======
set -e

echo "Starting production deployment..."

# Load environment variables
if [ -f .env.production ]; then
    export $(cat .env.production | grep -v '^#' | xargs)
fi

# Build the production image
echo "Building production Docker image..."
docker-compose -f docker-compose.prod.yml build --no-cache

# Stop existing containers
echo "Stopping existing containers..."
docker-compose -f docker-compose.prod.yml down

# Start new containers
echo "Starting containers..."
docker-compose -f docker-compose.prod.yml up -d

# Wait for database to be ready
echo "Waiting for database..."
sleep 10

# Run migrations
echo "Running database migrations..."
docker-compose -f docker-compose.prod.yml exec -T app php artisan migrate --force

# Clear and cache config
echo "Optimizing application..."
docker-compose -f docker-compose.prod.yml exec -T app php artisan config:cache
docker-compose -f docker-compose.prod.yml exec -T app php artisan route:cache
docker-compose -f docker-compose.prod.yml exec -T app php artisan view:cache

# Set proper permissions
echo "Setting permissions..."
docker-compose -f docker-compose.prod.yml exec -T app chown -R www-data:www-data /var/www/storage
docker-compose -f docker-compose.prod.yml exec -T app chmod -R 755 /var/www/storage

echo "Deployment completed successfully!"
echo "Application is running on port ${APP_PORT:-80}"
>>>>>>> 337b89af3dde2f61e70f95149e28ed1b16a93842
