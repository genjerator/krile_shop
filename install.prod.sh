#!/bin/bash

echo "🚀 Starting Bagisto Production Installation..."

# Check if .env exists
if [ ! -f .env ]; then
    echo "❌ Error: .env file not found!"
    echo "Please copy .env.production to .env and configure your settings:"
    echo "  cp .env.production .env"
    echo "  nano .env"
    exit 1
fi

# Create src directory if it doesn't exist
mkdir -p src

# Build and start Docker containers
echo "📦 Building Docker containers for production..."
docker compose -f docker-compose.prod.yml up -d --build

# Wait for MySQL to be ready
echo "⏳ Waiting for MySQL to be ready..."
sleep 20

# Generate application key
echo "🔑 Generating application key..."
docker compose -f docker-compose.prod.yml exec -u www-data app php artisan key:generate

# Run Bagisto installer
echo "🎨 Running Bagisto installation..."
docker compose -f docker-compose.prod.yml exec -u www-data app php artisan bagisto:install

# Optimize for production
echo "⚡ Optimizing for production..."
docker compose -f docker-compose.prod.yml exec -u www-data app php artisan config:cache
docker compose -f docker-compose.prod.yml exec -u www-data app php artisan route:cache
docker compose -f docker-compose.prod.yml exec -u www-data app php artisan view:cache

echo ""
echo "✅ Production installation complete!"
echo ""
echo "🌐 Access your Bagisto shop at: https://${DOMAIN_NAME}"
echo "👤 Admin Panel: https://${DOMAIN_NAME}/admin"
echo ""
echo "Default Admin Credentials:"
echo "Email: admin@example.com"
echo "Password: admin123"
echo ""
echo "⚠️  IMPORTANT: Change the admin password immediately!"
echo ""
echo "🎉 Happy selling!"
