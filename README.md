[![Jenkins Pipeline](https://img.shields.io/badge/Jenkins-Pipeline-blue)](#jenkins-pipeline)
[![Terraform](https://img.shields.io/badge/Terraform-IaC-5C4EE5)](#terraform)
[![GCP Cloud Run](https://img.shields.io/badge/GCP-Cloud%20Run-4285F4)](#cloud-run)

# devopslab DevOps Assignment

This repository delivers a complete DevOps implementation for `sync-service` using Spring Boot, Jenkins, Terraform, and Google Cloud Platform. The stack is designed for environment-based deployments, secure secret handling, and automated quality checks. It includes CI/CD automation, infrastructure-as-code, blue/green deployment scripts, and supporting architecture/design documentation.

![Architecture](diagrams/architecture.png)

## Prerequisites

- GCP account and project access
- `gcloud` CLI installed and authenticated
- Terraform >= 1.5
- Java 17
- Maven
- Docker
- Python 3 with `diagrams` library

## Repository Structure

```text
devopslab-devops/
├── README.md
├── sync-service/
├── jenkins/
├── terraform/
├── diagrams/
└── docs/
```

## Quick Start

```bash
# 1. Deploy infrastructure (+ Jenkins VM in QA)
cd terraform
terraform init
terraform plan -var-file=environments/qa.tfvars \
  -var="project_id=YOUR_PROJECT_ID" \
  -var='mongo_uris={qa="YOUR_QA_URI",staging="YOUR_STAGING_URI",prod="YOUR_PROD_URI"}'
terraform apply -var-file=environments/qa.tfvars \
  -var="project_id=YOUR_PROJECT_ID" \
  -var='mongo_uris={qa="YOUR_QA_URI",staging="YOUR_STAGING_URI",prod="YOUR_PROD_URI"}'

# 2. Build the app locally
cd ../sync-service && mvn clean package

# 3. Test app + Mongo + APIs with Docker Compose
cd ..
docker compose up --build --abort-on-container-exit api-test

# 4. Generate architecture diagram
pip install diagrams && python diagrams/architecture.py
```

## Environment URLs

| Environment | Cloud Run Service | Custom Domain |
|-------------|-------------------|---------------|
| QA | `https://qa-sync-service-<hash>-uc.a.run.app` | `https://qa.sync.yourdomain.com` |
| Staging | `https://staging-sync-service-<hash>-uc.a.run.app` | `https://staging.sync.yourdomain.com` |
| Prod | `https://prod-sync-service-<hash>-uc.a.run.app` | `https://sync.yourdomain.com` |

## Jenkins Credentials Setup

| ID | Type | Description |
|----|------|-------------|
| `gcp-sa-key` | Secret file | Jenkins deployment service account key JSON |
| `mongo-uri-qa` | Secret text | QA Mongo connection string |
| `mongo-uri-staging` | Secret text | Staging Mongo connection string |
| `mongo-uri-prod` | Secret text | Prod Mongo connection string |
| `slack-token` | Secret text | Slack bot token for notifications |
| `sonar-token` | Secret text | SonarQube token for quality scan |

## Key Design Decisions

- Use Cloud Run for low operational overhead and autoscaling.
- Blue/green rollout with smoke tests to reduce deployment risk.
- Keep secrets in GCP Secret Manager and Jenkins Credentials Manager.
- Enforce branch- and environment-aware CI/CD gates in Jenkins.
