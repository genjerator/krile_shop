#!/bin/bash

echo "🚀 Starting Bagisto E-commerce Installation..."

# Load environment variables from .env file
if [ -f .env ]; then
    echo "📋 Loading credentials from .env file..."
    export $(grep -v '^#' .env | xargs)
else
    echo "❌ Error: .env file not found!"
    exit 1
fi

# Create src directory if it doesn't exist
mkdir -p src

# Build and start Docker containers
echo "📦 Building Docker containers..."
docker compose up -d --build

# Wait for MySQL to be ready
echo "⏳ Waiting for MySQL to be ready..."
sleep 15

# Install Bagisto via Composer
echo "📥 Installing Bagisto..."
docker compose exec -u www-data php composer create-project bagisto/bagisto .

# Copy environment file
echo "⚙️  Setting up environment..."
docker compose exec -u www-data php cp .env.example .env

# Update .env file with correct database credentials from our .env file
docker compose exec php sed -i 's/DB_HOST=127.0.0.1/DB_HOST=mysql/' .env
docker compose exec php sed -i "s/DB_DATABASE=bagisto/DB_DATABASE=${DB_DATABASE}/" .env
docker compose exec php sed -i "s/DB_USERNAME=root/DB_USERNAME=${DB_USERNAME}/" .env
docker compose exec php sed -i "s/DB_PASSWORD=/DB_PASSWORD=${DB_PASSWORD}/" .env
docker compose exec php sed -i 's/REDIS_HOST=127.0.0.1/REDIS_HOST=redis/' .env
docker compose exec php sed -i "s|APP_URL=http://localhost|APP_URL=${APP_URL}|" .env

# Generate application key
echo "🔑 Generating application key..."
docker compose exec -u www-data php php artisan key:generate

# Run Bagisto installer
echo "🎨 Running Bagisto installation..."
docker compose exec -u www-data php php artisan bagisto:install

# Set proper permissions
echo "🔒 Setting permissions..."
docker compose exec php chown -R www-data:www-data /var/www/html
docker compose exec php chmod -R 755 /var/www/html/storage
docker compose exec php chmod -R 755 /var/www/html/bootstrap/cache
docker compose exec php chmod -R 755 /var/www/html/public

echo ""
echo "✅ Installation complete!"
echo ""
echo "🌐 Access your Bagisto shop at: http://localhost"
echo "👤 Admin Panel: http://localhost/admin"
echo "📊 phpMyAdmin: http://localhost:8080"
echo ""
echo "Default Admin Credentials:"
echo "Email: admin@example.com"
echo "Password: admin123"
echo ""
echo "🎉 Happy selling!"
