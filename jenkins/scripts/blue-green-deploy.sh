#!/bin/bash
set -euo pipefail

ENVIRONMENT="$1"
IMAGE="$2"
PROJECT_ID="$3"
REGION="$4"
SERVICE_NAME="${ENVIRONMENT}-sync-service"

echo "✅ Starting blue/green deploy for ${SERVICE_NAME}"

if ! gcloud run services describe "${SERVICE_NAME}" --project="${PROJECT_ID}" --region="${REGION}" >/dev/null 2>&1; then
  echo "✅ First deploy detected, deploying with 100% traffic"
  gcloud run deploy "${SERVICE_NAME}" \
    --project="${PROJECT_ID}" \
    --region="${REGION}" \
    --platform=managed \
    --image="${IMAGE}" \
    --no-allow-unauthenticated \
    --set-env-vars="SPRING_PROFILES_ACTIVE=${ENVIRONMENT}" \
    --set-secrets="MONGO_URI=mongo-uri-${ENVIRONMENT}:latest" \
    --min-instances=0 \
    --max-instances=5
  echo "blue" > .active-color
  echo "✅ First deployment completed"
  exit 0
fi

gcloud run deploy "${SERVICE_NAME}" \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --platform=managed \
  --image="${IMAGE}" \
  --set-env-vars="SPRING_PROFILES_ACTIVE=${ENVIRONMENT}" \
  --set-secrets="MONGO_URI=mongo-uri-${ENVIRONMENT}:latest" \
  --no-traffic \
  --tag=new-version

NEW_REVISION_URL="$(gcloud run services describe "${SERVICE_NAME}" --project="${PROJECT_ID}" --region="${REGION}" --format='value(status.traffic[0].url)')"
export NEW_REVISION_URL

echo "${NEW_REVISION_URL}" > .new-revision-url
echo "green" > .active-color

echo "✅ New revision deployed with 0% traffic. Run smoke test before shifting traffic."
