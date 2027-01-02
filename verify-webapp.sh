#!/usr/bin/env bash

set -euo pipefail

RESOURCE_GROUP="rg-codealpha-cicd"
WEBAPP_NAME="daracodealpha-web"
APP_URL="https://daracodealpha-web.azurewebsites.net/health"

echo "Step 1: Checking Azure Web App state..."

az webapp show \
  --resource-group "$RESOURCE_GROUP" \
  --name "$WEBAPP_NAME" \
  --query state \
  --output tsv

echo "Step 2: Waiting for application health endpoint..."

for attempt in $(seq 1 30); do
    if curl --fail --silent --show-error "$APP_URL"; then
        echo ""
        echo "SUCCESS: Application health check passed."
        exit 0
    fi

    echo "Attempt $attempt/30: Application not ready yet."
    sleep 10
done

echo "ERROR: Application did not become healthy."

echo "Checking recent container logs..."

az webapp log config \
  --resource-group "$RESOURCE_GROUP" \
  --name "$WEBAPP_NAME" \
  --docker-container-logging filesystem

echo "Use the following command to inspect live logs:"
echo "az webapp log tail --resource-group $RESOURCE_GROUP --name $WEBAPP_NAME"

exit 1
