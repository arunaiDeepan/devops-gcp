#!/bin/bash
set -euo pipefail

ENVIRONMENT="$1"
PROJECT_ID="$2"
REGION="${REGION:-us-central1}"
SERVICE_NAME="${ENVIRONMENT}-sync-service"

if [ -f .new-revision-url ]; then
  SERVICE_URL="$(cat .new-revision-url)"
else
  SERVICE_URL="$(gcloud run services describe "${SERVICE_NAME}" --project="${PROJECT_ID}" --region="${REGION}" --format='value(status.url)')"
fi

TOKEN="$(gcloud auth print-identity-token)"

for i in 1 2 3; do
  HTTP_CODE=$(curl -s -o /tmp/health-response.json -w "%{http_code}" \
    -H "Authorization: Bearer ${TOKEN}" \
    "${SERVICE_URL}/health")

  if [ "${HTTP_CODE}" = "200" ]; then
    echo "✅ Smoke test passed (attempt ${i})"
    gcloud run services update-traffic "${SERVICE_NAME}" \
      --project="${PROJECT_ID}" \
      --region="${REGION}" \
      --to-tags=new-version=100
    exit 0
  fi

  echo "❌ Attempt ${i} failed (HTTP ${HTTP_CODE}), retrying in 15s..."
  sleep 15
done

echo "❌ Smoke test failed after 3 attempts"
exit 1
