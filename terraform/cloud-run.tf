resource "google_artifact_registry_repository" "sync_repo" {
  location      = var.region
  repository_id = "sync-service-repo"
  description   = "sync-service Docker repository"
  format        = "DOCKER"
}

resource "google_cloud_run_v2_service" "sync_service" {
  name     = local.service_name
  location = var.region

  labels = local.common_labels

  template {
    service_account = google_service_account.app_sa.email

    scaling {
      min_instance_count = var.min_instances
      max_instance_count = var.max_instances
    }

    vpc_access {
      connector = google_vpc_access_connector.connector.id
      egress    = "ALL_TRAFFIC"
    }

    containers {
      # Placeholder image for initial creation. Jenkins will overwrite this later.
      image = "us-docker.pkg.dev/cloudrun/container/hello"

      env {
        name  = "SPRING_PROFILES_ACTIVE"
        value = var.environment
      }

      env {
        name = "MONGO_URI"
        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.mongo_secret[var.environment].secret_id
            version = "latest"
          }
        }
      }

      resources {
        limits = {
          cpu    = "1"
          memory = "512Mi"
        }
      }
    }
  }

  lifecycle {
    ignore_changes = [
      template[0].containers[0].image,
      client,
      client_version,
      template[0].labels,
      template[0].annotations
    ]
  }
}

data "google_project" "current" {
  project_id = var.project_id
}

resource "google_cloud_run_v2_service_iam_member" "lb_invoker" {
  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.sync_service.name
  role     = "roles/run.invoker"
  member   = "serviceAccount:service-${data.google_project.current.number}@serverless-robot-prod.iam.gserviceaccount.com"
}
