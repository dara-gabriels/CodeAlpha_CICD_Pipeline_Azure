# Automated CI/CD Pipeline on Microsoft Azure (CodeAlpha Task 1)

An end-to-end Continuous Integration and Continuous Deployment (CI/CD) pipeline built with **GitHub**, **Azure Pipelines**, **Docker**, **Azure Container Registry (ACR)**, and **Azure App Service for Containers**.

- **Live Application:** [https://daracodealpha-web.azurewebsites.net](https://daracodealpha-web.azurewebsites.net)
- **Health Check Endpoint:** [https://daracodealpha-web.azurewebsites.net/health](https://daracodealpha-web.azurewebsites.net/health)
- **GitHub Repository:** [dara-gabriels/CodeAlpha_CICD_Pipeline_Azure](https://github.com/dara-gabriels/CodeAlpha_CICD_Pipeline_Azure)

---

## Architecture Overview

```text
GitHub (main branch push)
        │
        ▼
Azure Pipelines (Self-Hosted WSL2 Linux Agent)
  ├── 1. Checkout & Docker Environment Verification
  ├── 2. Multi-Tag Docker Build (:<BuildId> and :latest)
  ├── 3. Isolated Container Smoke & Health Check (/health)
  ├── 4. Push Verified Image to Azure Container Registry (daracodealphaacr.azurecr.io)
  └── 5. Deploy Versioned Container to Azure App Service (daracodealpha-web)
```

---

## Repository Structure

```text
├── azure-pipelines.yml            # CI/CD pipeline definition (build, test, push, deploy)
├── Dockerfile                     # Hardened, non-root Nginx Alpine container definition
├── compose.yaml                   # Local Docker Compose setup for development & testing
├── nginx/
│   └── default.conf               # Custom Nginx server config listening on unprivileged port 8080
├── website/
│   └── index.html                 # Responsive static web application
├── configure-acr-permissions.sh   # Assigns AcrPull RBAC role to Web App Managed Identity
├── configure-webapp.sh            # Configures Managed Identity image pulls & port 8080
└── verify-webapp.sh               # Automated post-deployment health verification script
```

---

## Key Engineering & Security Highlights

- **Non-Root Container Hardening:** The custom Nginx image runs as an unprivileged user (`nginx`) on port `8080` rather than root port `80`.
- **Automated Quality Gate:** Before pushing any artifact to ACR, the pipeline starts the built container locally and polls `http://localhost:18080/health` until it returns `200 OK`, failing fast and cleaning up test containers (`condition: always()`) on error.
- **Secretless Registry Authentication:** Azure App Service authenticates to Azure Container Registry using a **System-Assigned Managed Identity** granted the least-privilege `AcrPull` RBAC role—eliminating stored registry passwords in App Settings.
- **Immutable Deployments:** Every build tags images with `$(Build.BuildId)` and deploys that exact version to App Service via `AzureWebAppContainer@1`.

---

## Local Development

Run the containerized application locally on port `8080`:

```bash
docker compose up --build -d
curl -i http://localhost:8080/health
```

Stop and clean up local containers:

```bash
docker compose down
```

---

## Azure Provisioning & Verification Scripts

1. **Assign `AcrPull` RBAC role to App Service Managed Identity:**
   ```bash
   ./configure-acr-permissions.sh
   ```
2. **Configure App Service container settings & port `8080`:**
   ```bash
   ./configure-webapp.sh
   ```
3. **Verify live App Service state & `/health` endpoint:**
   ```bash
   ./verify-webapp.sh
   ```
