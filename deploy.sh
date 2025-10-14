#!/bin/bash

# ==============================================================================
# PRODUCTION DEPLOYMENT SCRIPT
# ==============================================================================
# This script handles complete deployment with SSL certificate setup
# Usage: ./deploy.sh

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
COMPOSE_FILE="docker-compose.prod.yml"
ENV_FILE=".env"
ENV_TEMPLATE="env.template"
CERTBOT_PATH="./certbot"

# ==============================================================================
# Helper Functions
# ==============================================================================

print_header() {
    echo -e "\n${BLUE}==>${NC} ${1}"
}

print_success() {
    echo -e "${GREEN}✓${NC} ${1}"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} ${1}"
}

print_error() {
    echo -e "${RED}✗${NC} ${1}"
}

# ==============================================================================
# Pre-flight Checks
# ==============================================================================

print_header "Running pre-flight checks..."

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    print_error "Docker is not installed. Please install Docker first."
    exit 1
fi
print_success "Docker is installed"

# Check if Docker Compose is available
if ! docker compose version &> /dev/null; then
    print_error "Docker Compose is not available. Please install Docker Compose."
    exit 1
fi
print_success "Docker Compose is available"

# Check for .env file
if [ ! -f "$ENV_FILE" ]; then
    print_error ".env file not found!"
    echo ""
    echo "Please create a .env file from the template:"
    echo "  cp $ENV_TEMPLATE .env"
    echo "  nano .env  # Edit with your values"
    echo ""
    exit 1
fi
print_success ".env file found"

# Load environment variables
set -a
source "$ENV_FILE"
set +a

# Validate required environment variables
REQUIRED_VARS=("DOMAIN" "LETSENCRYPT_EMAIL" "RAILS_MASTER_KEY")
MISSING_VARS=()

for var in "${REQUIRED_VARS[@]}"; do
    if [ -z "${!var}" ]; then
        MISSING_VARS+=("$var")
    fi
done

if [ ${#MISSING_VARS[@]} -gt 0 ]; then
    print_error "Missing required environment variables:"
    for var in "${MISSING_VARS[@]}"; do
        echo "  - $var"
    done
    echo ""
    echo "Please edit your .env file and add these variables."
    exit 1
fi
print_success "All required environment variables are set"

# ==============================================================================
# SSL Certificate Setup
# ==============================================================================

setup_ssl() {
    print_header "Setting up SSL certificates..."

    # Create directories
    mkdir -p "$CERTBOT_PATH/conf/live/$DOMAIN"
    mkdir -p "$CERTBOT_PATH/www"

    # Check if certificates already exist
    if [ -f "$CERTBOT_PATH/conf/live/$DOMAIN/fullchain.pem" ]; then
        print_warning "SSL certificates already exist for $DOMAIN"
        read -p "Do you want to renew them? (y/N) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_success "Skipping SSL setup"
            return 0
        fi
    fi

    # Download recommended TLS parameters
    if [ ! -f "$CERTBOT_PATH/conf/options-ssl-nginx.conf" ]; then
        print_header "Downloading TLS parameters..."
        curl -s https://raw.githubusercontent.com/certbot/certbot/master/certbot-nginx/certbot_nginx/_internal/tls_configs/options-ssl-nginx.conf > "$CERTBOT_PATH/conf/options-ssl-nginx.conf"
        curl -s https://raw.githubusercontent.com/certbot/certbot/master/certbot/certbot/ssl-dhparams.pem > "$CERTBOT_PATH/conf/ssl-dhparams.pem"
        print_success "TLS parameters downloaded"
    fi

    # Create dummy certificate
    print_header "Creating dummy certificate..."
    docker compose -f $COMPOSE_FILE run --rm --entrypoint "\
        openssl req -x509 -nodes -newkey rsa:4096 -days 1 \
        -keyout '/etc/letsencrypt/live/$DOMAIN/privkey.pem' \
        -out '/etc/letsencrypt/live/$DOMAIN/fullchain.pem' \
        -subj '/CN=localhost'" certbot
    print_success "Dummy certificate created"

    # Start nginx with dummy certificate
    print_header "Starting nginx..."
    docker compose -f $COMPOSE_FILE up -d nginx
    sleep 5
    print_success "Nginx started"

    # Delete dummy certificate
    print_header "Removing dummy certificate..."
    docker compose -f $COMPOSE_FILE run --rm --entrypoint "\
        rm -rf /etc/letsencrypt/live/$DOMAIN && \
        rm -rf /etc/letsencrypt/archive/$DOMAIN && \
        rm -rf /etc/letsencrypt/renewal/$DOMAIN.conf" certbot
    print_success "Dummy certificate removed"

    # Build domain arguments
    DOMAIN_ARGS="-d $DOMAIN"
    if [ ! -z "$ADDITIONAL_DOMAINS" ]; then
        for domain in $ADDITIONAL_DOMAINS; do
            DOMAIN_ARGS="$DOMAIN_ARGS -d $domain"
        done
    fi

    # Set staging flag
    STAGING_ARG=""
    if [ "$LETSENCRYPT_STAGING" = "1" ]; then
        STAGING_ARG="--staging"
        print_warning "Using Let's Encrypt STAGING environment (test certificates)"
    fi

    # Request real certificate
    print_header "Requesting Let's Encrypt certificate for: $DOMAIN $ADDITIONAL_DOMAINS"
    docker compose -f $COMPOSE_FILE run --rm --entrypoint "\
        certbot certonly --webroot -w /var/www/certbot \
        $STAGING_ARG \
        --email $LETSENCRYPT_EMAIL \
        $DOMAIN_ARGS \
        --rsa-key-size 4096 \
        --agree-tos \
        --non-interactive \
        --force-renewal" certbot

    if [ $? -eq 0 ]; then
        print_success "SSL certificate obtained successfully!"
    else
        print_error "Failed to obtain SSL certificate"
        exit 1
    fi

    # Reload nginx
    print_header "Reloading nginx..."
    docker compose -f $COMPOSE_FILE exec nginx nginx -s reload
    print_success "Nginx reloaded"
}

# ==============================================================================
# Deployment
# ==============================================================================

print_header "Starting deployment for $DOMAIN..."

# Build and start services
print_header "Building Docker images..."
docker compose -f $COMPOSE_FILE build --no-cache
print_success "Images built successfully"

# Setup SSL if needed
if [ ! -f "$CERTBOT_PATH/conf/live/$DOMAIN/fullchain.pem" ]; then
    setup_ssl
else
    print_success "SSL certificates already exist, skipping setup"
fi

# Start all services
print_header "Starting all services..."
docker compose -f $COMPOSE_FILE up -d
print_success "All services started"

# Wait for health check
print_header "Waiting for application to be ready..."
sleep 10

# Show status
print_header "Deployment Status:"
docker compose -f $COMPOSE_FILE ps

# ==============================================================================
# Final Output
# ==============================================================================

echo ""
echo -e "${GREEN}╔════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║                                                        ║${NC}"
echo -e "${GREEN}║  🎉  Deployment Complete!                             ║${NC}"
echo -e "${GREEN}║                                                        ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "Your site is now available at:"
echo -e "  ${BLUE}https://$DOMAIN${NC}"
if [ ! -z "$ADDITIONAL_DOMAINS" ]; then
    for domain in $ADDITIONAL_DOMAINS; do
        echo -e "  ${BLUE}https://$domain${NC}"
    done
fi
echo ""
echo -e "Useful commands:"
echo -e "  View logs:        ${YELLOW}docker compose -f $COMPOSE_FILE logs -f${NC}"
echo -e "  Stop services:    ${YELLOW}docker compose -f $COMPOSE_FILE down${NC}"
echo -e "  Restart services: ${YELLOW}docker compose -f $COMPOSE_FILE restart${NC}"
echo -e "  Check status:     ${YELLOW}docker compose -f $COMPOSE_FILE ps${NC}"
echo ""

