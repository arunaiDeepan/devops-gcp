#!/bin/sh
set -eu

BASE_URL="http://sync-service:8080"

echo "✅ Running API tests against ${BASE_URL}"

ROOT_CODE=$(curl -s -o /tmp/root.json -w "%{http_code}" "${BASE_URL}/")
HEALTH_CODE=$(curl -s -o /tmp/health.json -w "%{http_code}" "${BASE_URL}/health")
DB_HEALTH_CODE=$(curl -s -o /tmp/db-health.json -w "%{http_code}" "${BASE_URL}/health/db")

if [ "${ROOT_CODE}" != "200" ]; then
  echo "❌ / failed with HTTP ${ROOT_CODE}"
  cat /tmp/root.json
  exit 1
fi

if [ "${HEALTH_CODE}" != "200" ]; then
  echo "❌ /health failed with HTTP ${HEALTH_CODE}"
  cat /tmp/health.json
  exit 1
fi

if [ "${DB_HEALTH_CODE}" != "200" ]; then
  echo "❌ /health/db failed with HTTP ${DB_HEALTH_CODE}"
  cat /tmp/db-health.json
  exit 1
fi

echo "✅ API tests passed"
