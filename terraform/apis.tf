# -----------------------------------------------------------------------------
# Enable required GCP APIs
# Terraform cannot create resources for APIs that are not enabled.
# -----------------------------------------------------------------------------

locals {
  required_apis = [
    "compute.googleapis.com",
    "run.googleapis.com",
    "artifactregistry.googleapis.com",
    "secretmanager.googleapis.com",
    "vpcaccess.googleapis.com",
    "monitoring.googleapis.com",
    "logging.googleapis.com",
    "iam.googleapis.com",
  ]
}

resource "google_project_service" "apis" {
  for_each = toset(local.required_apis)
  project  = var.project_id
  service  = each.value

  disable_on_destroy = false
}

# GCP APIs take up to 60s to propagate after enabling.
# All downstream resources should depend on this sleep.
resource "time_sleep" "wait_for_apis" {
  depends_on      = [google_project_service.apis]
  create_duration = "120s"
}
