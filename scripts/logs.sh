#!/bin/bash

# ==============================================================================
# LOGS SCRIPT
# ==============================================================================
# Quickly view logs for different services
# Usage: ./scripts/logs.sh [web|nginx|certbot|all]

COMPOSE_FILE="docker-compose.prod.yml"
SERVICE="${1:-all}"

case "$SERVICE" in
    web)
        docker compose -f $COMPOSE_FILE logs -f web
        ;;
    nginx)
        docker compose -f $COMPOSE_FILE logs -f nginx
        ;;
    certbot)
        docker compose -f $COMPOSE_FILE logs -f certbot
        ;;
    all|*)
        docker compose -f $COMPOSE_FILE logs -f
        ;;
esac

