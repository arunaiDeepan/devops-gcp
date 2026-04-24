# sync-service Design Document

## 1. Branching Strategy

| Branch | Environment | Trigger | Who can merge |
|--------|-------------|---------|---------------|
| feature/* | none | PR build only | Developer |
| develop | qa | auto on merge | Lead / Senior |
| release/* | staging | auto on merge | Tech Lead |
| main | prod | manual approval | Tech Lead + Manager |

Branch protections:

- No direct pushes to `develop`, `release/*`, `main`.
- Required status checks must pass before merge.
- Require minimum 2 reviewers for `main`.
- Enforce branch up-to-date before merge.

## 2. Jenkins Pipeline

```mermaid
flowchart TD
    A[Code Push / PR] --> B{PR or Merge?}
    B -->|PR| C[Build + Test only]
    B -->|Merge to develop| D[Full Pipeline]
    D --> E[Build]
    E --> F[Unit Tests]
    F --> G[SonarQube]
    G --> H[Docker Build + Push]
    H --> I[Deploy to QA]
    I --> J[Smoke Test]
    J -->|Pass| K[✅ Success — Notify Slack]
    J -->|Fail| L[Rollback — Revert LB]
    L --> M[❌ Failure — Notify Slack]
```

## 3. Configuration Management

- Non-sensitive configuration stays in repo under `application-{env}.yml` and is selected by `SPRING_PROFILES_ACTIVE`.
- MongoDB runs on a dedicated GCE VM inside the VPC. Terraform auto-generates the connection URI per environment and stores it in GCP Secret Manager (e.g., `mongo-uri-qa`, `mongo-uri-staging`, `mongo-uri-prod`).
- Cloud Run injects secret values at runtime as environment variables; secrets are never baked into the image.
- Jenkins runtime secrets are stored in Jenkins Credentials Manager and referenced only by credential IDs in `Jenkinsfile`.

## 4. Deployment Strategy - Blue/Green

| Strategy | Downtime | Rollback Speed | Complexity | Cost | Our Choice |
|----------|----------|----------------|------------|------|------------|
| Recreate | Yes | Slow (redeploy) | Low | Low | ❌ |
| Rolling | No | Medium | High (on VMs) | Low | ❌ |
| Blue/Green | No | Instant (LB flip) | Medium | Medium | ✅ |

Why Blue/Green for `sync-service`:

- MongoDB connection behavior benefits from a clean traffic cutover instead of mixed-version pools.
- Cloud Run traffic splitting gives blue/green behavior without running extra VM groups.
- Rollback is a single `gcloud run services update-traffic` operation and usually completes in about 10 seconds.
