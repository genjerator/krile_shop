#!/bin/bash
set -e

PROJECT_DIR="${PROJECT_DIR:-/opt/krile_shop}"
COMPOSE="docker compose -f docker-compose.prod.yml"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="$PROJECT_DIR/backups"

cd "$PROJECT_DIR"

export $(grep -v '^#' .env | xargs)

echo "── Pulling latest code ──"
git pull origin main

echo "── Backing up database ──"
mkdir -p "$BACKUP_DIR"
$COMPOSE exec -T mysql mysqldump \
    -u "$DB_USERNAME" -p"$DB_PASSWORD" "$DB_DATABASE" \
    > "$BACKUP_DIR/db_$DATE.sql"

echo "── Building images ──"
$COMPOSE build

echo "── Running migrations ──"
$COMPOSE run --rm app php artisan migrate --force

echo "── Restarting services ──"
$COMPOSE up -d --remove-orphans

echo "── Fixing storage permissions ──"
$COMPOSE exec app bash -c "
  mkdir -p storage/framework/cache/data \
           storage/framework/sessions \
           storage/framework/views \
           storage/logs \
           storage/app/public && \
  chmod -R 775 storage bootstrap/cache && \
  chown -R www-data:www-data storage bootstrap/cache
"

echo "── Clearing caches ──"
$COMPOSE exec app php artisan optimize:clear

echo "── Rebuilding caches ──"
$COMPOSE exec app php artisan config:cache
$COMPOSE exec app php artisan route:cache
$COMPOSE exec app php artisan view:cache

echo "── Cleaning up ──"
docker image prune -f
find "$BACKUP_DIR" -name "db_*.sql" -mtime +7 -delete 2>/dev/null || true

echo "✓ Deploy complete"