#!/bin/bash
set -euo pipefail

ENVIRONMENT="$1"
ACTIVE_COLOR="$2"
PROJECT_ID="$3"
REGION="$4"
SERVICE_NAME="${ENVIRONMENT}-sync-service"

echo "🔄 Requested rollback from active color: ${ACTIVE_COLOR}"

PREV_REVISION=$(gcloud run revisions list \
  --project="${PROJECT_ID}" \
  --service="${SERVICE_NAME}" \
  --region="${REGION}" \
  --format="value(name)" \
  --sort-by="~creationTimestamp" \
  --limit=2 | tail -1)

if [ -z "${PREV_REVISION}" ]; then
  echo "❌ No previous revision found for rollback"
  exit 1
fi

gcloud run services update-traffic "${SERVICE_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --to-revisions="${PREV_REVISION}=100"

echo "🔄 Rolled back to ${PREV_REVISION}"
exit 1
