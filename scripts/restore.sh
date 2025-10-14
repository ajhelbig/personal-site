#!/bin/bash

# ==============================================================================
# RESTORE SCRIPT
# ==============================================================================
# Restores a backup of your Rails database and uploaded files
# Usage: ./scripts/restore.sh backup_20240101_120000.tar.gz

set -e

COMPOSE_FILE="docker-compose.prod.yml"
BACKUP_DIR="./backups"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

if [ -z "$1" ]; then
    echo -e "${RED}Error: No backup file specified${NC}"
    echo "Usage: ./scripts/restore.sh backup_20240101_120000.tar.gz"
    echo ""
    echo "Available backups:"
    ls -lh "$BACKUP_DIR" 2>/dev/null || echo "  No backups found"
    exit 1
fi

BACKUP_FILE="$1"

# Check if backup exists
if [ ! -f "${BACKUP_DIR}/${BACKUP_FILE}" ]; then
    echo -e "${RED}Error: Backup file not found: ${BACKUP_DIR}/${BACKUP_FILE}${NC}"
    exit 1
fi

echo -e "${YELLOW}⚠ WARNING: This will replace your current database and files!${NC}"
read -p "Are you sure you want to restore from ${BACKUP_FILE}? (yes/NO) " -r
if [[ ! $REPLY =~ ^yes$ ]]; then
    echo "Restore cancelled."
    exit 0
fi

echo -e "${BLUE}Restoring from backup...${NC}"

# Copy backup to container
CONTAINER_ID=$(docker compose -f $COMPOSE_FILE ps -q web)
docker cp "${BACKUP_DIR}/${BACKUP_FILE}" "${CONTAINER_ID}:/tmp/restore.tar.gz"

# Extract backup
echo "Extracting backup..."
docker compose -f $COMPOSE_FILE exec -T web tar -xzf /tmp/restore.tar.gz -C /rails

# Cleanup
docker compose -f $COMPOSE_FILE exec -T web rm -f /tmp/restore.tar.gz

# Restart services
echo "Restarting services..."
docker compose -f $COMPOSE_FILE restart web

echo -e "${GREEN}✓ Restore completed successfully!${NC}"

