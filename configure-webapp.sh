#!/usr/bin/env bash

set -euo pipefail

RESOURCE_GROUP="rg-codealpha-cicd"
WEBAPP_NAME="daracodealpha-web"
ACR_LOGIN_SERVER="daracodealphaacr.azurecr.io"
IMAGE_NAME="codealpha-cicd-webserver"
IMAGE_TAG="latest"

echo "Step 1: Enabling managed identity for ACR..."

az webapp config set \
  --resource-group "$RESOURCE_GROUP" \
  --name "$WEBAPP_NAME" \
  --generic-configurations '{"acrUseManagedIdentityCreds": true}' \
  --output none

echo "Step 2: Configuring the container image..."

az webapp config container set \
  --resource-group "$RESOURCE_GROUP" \
  --name "$WEBAPP_NAME" \
  --container-image-name "$ACR_LOGIN_SERVER/$IMAGE_NAME:$IMAGE_TAG" \
  --container-registry-url "https://$ACR_LOGIN_SERVER" \
  --output none

echo "Step 3: Configuring application port..."

az webapp config appsettings set \
  --resource-group "$RESOURCE_GROUP" \
  --name "$WEBAPP_NAME" \
  --settings WEBSITES_PORT=8080 \
  --output none

echo "Step 4: Verifying managed identity..."

IDENTITY_SETTING=$(az webapp show \
  --resource-group "$RESOURCE_GROUP" \
  --name "$WEBAPP_NAME" \
  --query "siteConfig.acrUseManagedIdentityCreds" \
  --output tsv)

echo "Managed identity: $IDENTITY_SETTING"

echo "Step 5: Verifying container image..."

az webapp config show \
  --resource-group "$RESOURCE_GROUP" \
  --name "$WEBAPP_NAME" \
  --query "linuxFxVersion" \
  --output tsv

echo "Step 6: Verifying application port..."

az webapp config appsettings list \
  --resource-group "$RESOURCE_GROUP" \
  --name "$WEBAPP_NAME" \
  --query "[?name=='WEBSITES_PORT'].value | [0]" \
  --output tsv

if [[ "$IDENTITY_SETTING" != "true" ]]; then
  echo "ERROR: Managed identity configuration was not confirmed."
  exit 1
fi

echo "Web App configuration completed."
