#!/bin/bash

# ==============================================================================
# BACKUP SCRIPT
# ==============================================================================
# Creates a backup of your Rails database and uploaded files
# Usage: ./scripts/backup.sh

set -e

COMPOSE_FILE="docker-compose.prod.yml"
BACKUP_DIR="./backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="backup_${TIMESTAMP}.tar.gz"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}Creating backup...${NC}"

# Create backup directory
mkdir -p "$BACKUP_DIR"

# Create temporary backup inside container
echo "Creating backup archive..."
docker compose -f $COMPOSE_FILE exec -T web tar -czf /tmp/backup.tar.gz \
    -C /rails db storage 2>/dev/null || true

# Copy backup to host
echo "Copying backup to host..."
CONTAINER_ID=$(docker compose -f $COMPOSE_FILE ps -q web)
docker cp "${CONTAINER_ID}:/tmp/backup.tar.gz" "${BACKUP_DIR}/${BACKUP_FILE}"

# Cleanup
docker compose -f $COMPOSE_FILE exec -T web rm -f /tmp/backup.tar.gz

# Show result
SIZE=$(du -h "${BACKUP_DIR}/${BACKUP_FILE}" | cut -f1)
echo -e "${GREEN}✓ Backup created successfully!${NC}"
echo -e "  File: ${BACKUP_DIR}/${BACKUP_FILE}"
echo -e "  Size: ${SIZE}"
echo ""
echo "To restore this backup, use: ./scripts/restore.sh ${BACKUP_FILE}"

