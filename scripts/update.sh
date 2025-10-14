#!/bin/bash

# ==============================================================================
# UPDATE SCRIPT
# ==============================================================================
# Updates your application from git and redeploys
# Usage: ./scripts/update.sh

set -e

COMPOSE_FILE="docker-compose.prod.yml"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}Updating application...${NC}"

# Create backup first
echo -e "${YELLOW}Creating backup before update...${NC}"
./scripts/backup.sh

# Pull latest code
echo -e "${BLUE}Pulling latest code from git...${NC}"
git pull

# Rebuild and restart
echo -e "${BLUE}Rebuilding Docker images...${NC}"
docker compose -f $COMPOSE_FILE build

echo -e "${BLUE}Restarting services...${NC}"
docker compose -f $COMPOSE_FILE up -d

# Run migrations
echo -e "${BLUE}Running database migrations...${NC}"
docker compose -f $COMPOSE_FILE exec web bin/rails db:migrate

echo -e "${GREEN}✓ Update completed successfully!${NC}"
echo ""
echo "Your application has been updated and redeployed."

