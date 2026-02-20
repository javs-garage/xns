#!/bin/bash
# XNS Relayer Health Check
# Usage: ./scripts/health-check.sh

set -euo pipefail

RELAYER_URL="${XNS_RELAYER_URL:-http://localhost:9000}"
HEALTH_PORT="${HEALTH_CHECK_PORT:-8080}"

echo "=== XNS Relayer Health Check ==="
echo "Time: $(date)"
echo ""

# Check Relayer S3 API
echo -n "Relayer S3 API ($RELAYER_URL): "
if curl -sf "$RELAYER_URL" > /dev/null 2>&1; then
    echo "✅ UP"
else
    echo "❌ DOWN"
fi

# Check health endpoint
echo -n "Health endpoint (port $HEALTH_PORT): "
if curl -sf "http://localhost:$HEALTH_PORT/health" > /dev/null 2>&1; then
    echo "✅ UP"
else
    echo "❌ DOWN"
fi

# Check PostgreSQL
echo -n "PostgreSQL: "
if docker-compose exec -T postgres pg_isready -U "${POSTGRES_USER:-relayer}" > /dev/null 2>&1; then
    echo "✅ UP"
else
    echo "❌ DOWN"
fi

# Check disk space on cache
if [ -d "${CACHE_PATH:-./cache}" ]; then
    CACHE_USAGE=$(df -h "${CACHE_PATH:-./cache}" | tail -1 | awk '{print $5}')
    echo "Cache disk usage: $CACHE_USAGE"
fi

echo ""
echo "=== Done ==="
