# Infrastructure Explanation

## Compute: Cloud Run

Cloud Run is selected over GKE and Compute Engine due to lower operational overhead and cost for bursty workloads.

- GKE baseline cost can be around ~$70/month for a minimal always-on 3-node cluster.
- Compute Engine requires autoscaling groups, instance templates, patching, and capacity management.
- Cloud Run scales per request and supports scale-to-zero for QA/staging.
- For production cold-start mitigation, set `min_instances = 1` or higher.
- Spring Boot on Cloud Run is a good fit with container startup around 3-4s for a JRE Alpine image.

## MongoDB: Atlas on GCP

- Atlas removes day-2 replica set operations and backup management.
- Native monitoring and backup policies are built-in.
- Use private networking (VPC peering/private endpoint) instead of exposing Mongo publicly.
- Suggested tiers: M0 for QA, M10 for staging, M30+ for production.

## Networking

- A custom VPC and private subnet isolate service connectivity.
- Serverless VPC Access connector allows Cloud Run to reach private network resources.
- Cloud Armor policy provides basic rate-limiting and edge protection.

## Secrets and IAM

- Secret Manager keeps secrets versioned and auditable.
- Runtime service account has least-privilege role grants only.
- Jenkins service account is separate, so CI deploy rights are isolated from app runtime rights.

## Logging and Monitoring

- Structured JSON logs are recommended for consistent querying and alerting.
- Cloud Logging automatically ingests Cloud Run logs.
- Uptime checks drive availability alerts to email/Slack.
- A custom 5xx metric supports fast detection of elevated server error rates.
