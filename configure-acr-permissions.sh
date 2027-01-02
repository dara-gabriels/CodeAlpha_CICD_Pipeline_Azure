#!/usr/bin/env bash

set -e

echo "Step 1: Assigning AcrPull permission..."

az role assignment create \
  --assignee 46169caa-500f-4caf-a534-c4238611273e \
  --scope "/subscriptions/c6819a29-14ba-4963-a532-b03a63b2bcf5/resourceGroups/rg-codealpha-cicd/providers/Microsoft.ContainerRegistry/registries/daracodealphaacr" \
  --role AcrPull

echo "Step 2: Verifying AcrPull permission..."

az role assignment list \
  --assignee 46169caa-500f-4caf-a534-c4238611273e \
  --scope "/subscriptions/c6819a29-14ba-4963-a532-b03a63b2bcf5/resourceGroups/rg-codealpha-cicd/providers/Microsoft.ContainerRegistry/registries/daracodealphaacr" \
  --query "[?roleDefinitionName=='AcrPull'].roleDefinitionName" \
  --output tsv

echo "Step 3: Completed."
