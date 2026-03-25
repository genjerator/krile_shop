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

# Load environment variables from .env file
echo "📋 Loading credentials from .env file..."
export $(grep -v '^#' .env | xargs)

# Prompt for domain name
read -p "Enter your domain name (e.g., example.com): " DOMAIN_NAME
if [ -z "$DOMAIN_NAME" ]; then
    echo "❌ Error: Domain name is required!"
    exit 1
fi

# Update nginx config with domain name
echo "🔧 Configuring Nginx with domain: $DOMAIN_NAME"
sed -i.bak "s/DOMAIN_NAME/$DOMAIN_NAME/g" docker/nginx/default.prod.conf
rm -f docker/nginx/default.prod.conf.bak

# Check if SSL certificates exist
if [ ! -d "/etc/letsencrypt/live/$DOMAIN_NAME" ]; then
    echo "⚠️  Warning: SSL certificates not found for $DOMAIN_NAME"
    echo "Please run certbot to obtain SSL certificates first:"
    echo "  sudo certbot certonly --standalone -d $DOMAIN_NAME -d www.$DOMAIN_NAME"
    exit 1
fi

# Create src directory if it doesn't exist
mkdir -p src

# Build and start Docker containers
echo "📦 Building Docker containers for production..."
docker-compose -f docker-compose.prod.yml up -d --build

# Wait for MySQL to be ready
echo "⏳ Waiting for MySQL to be ready..."
sleep 20

# Check if Bagisto is already installed
if [ -f "src/artisan" ]; then
    echo "✅ Bagisto already installed, skipping composer installation"
else
    # Install Bagisto via Composer
    echo "📥 Installing Bagisto..."
    docker-compose -f docker-compose.prod.yml exec -u www-data php composer create-project bagisto/bagisto .

    # Copy environment file
    echo "⚙️  Setting up environment..."
    docker-compose -f docker-compose.prod.yml exec -u www-data php cp .env.example .env
fi

# Update .env file with correct database credentials from our .env file
echo "🔧 Configuring Bagisto environment..."
docker-compose -f docker-compose.prod.yml exec php sed -i 's/DB_HOST=127.0.0.1/DB_HOST=mysql/' .env
docker-compose -f docker-compose.prod.yml exec php sed -i "s/DB_DATABASE=bagisto/DB_DATABASE=${DB_DATABASE}/" .env
docker-compose -f docker-compose.prod.yml exec php sed -i "s/DB_USERNAME=root/DB_USERNAME=${DB_USERNAME}/" .env
docker-compose -f docker-compose.prod.yml exec php sed -i "s/DB_PASSWORD=/DB_PASSWORD=${DB_PASSWORD}/" .env
docker-compose -f docker-compose.prod.yml exec php sed -i 's/REDIS_HOST=127.0.0.1/REDIS_HOST=redis/' .env
docker-compose -f docker-compose.prod.yml exec php sed -i "s/REDIS_PASSWORD=null/REDIS_PASSWORD=${REDIS_PASSWORD}/" .env
docker-compose -f docker-compose.prod.yml exec php sed -i "s|APP_URL=http://localhost|APP_URL=https://${DOMAIN_NAME}|" .env
docker-compose -f docker-compose.prod.yml exec php sed -i 's/APP_ENV=local/APP_ENV=production/' .env
docker-compose -f docker-compose.prod.yml exec php sed -i 's/APP_DEBUG=true/APP_DEBUG=false/' .env

# Generate application key
echo "🔑 Generating application key..."
docker-compose -f docker-compose.prod.yml exec -u www-data php php artisan key:generate

# Run Bagisto installer
echo "🎨 Running Bagisto installation..."
docker-compose -f docker-compose.prod.yml exec -u www-data php php artisan bagisto:install

# Set proper permissions
echo "🔒 Setting permissions..."
docker-compose -f docker-compose.prod.yml exec php chown -R www-data:www-data /var/www/html
docker-compose -f docker-compose.prod.yml exec php chmod -R 755 /var/www/html/storage
docker-compose -f docker-compose.prod.yml exec php chmod -R 755 /var/www/html/bootstrap/cache
docker-compose -f docker-compose.prod.yml exec php chmod -R 755 /var/www/html/public

# Optimize for production
echo "⚡ Optimizing for production..."
docker-compose -f docker-compose.prod.yml exec -u www-data php php artisan config:cache
docker-compose -f docker-compose.prod.yml exec -u www-data php php artisan route:cache
docker-compose -f docker-compose.prod.yml exec -u www-data php php artisan view:cache
docker-compose -f docker-compose.prod.yml exec -u www-data php composer dump-autoload --optimize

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
