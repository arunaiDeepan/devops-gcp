resource "google_secret_manager_secret" "mongo_secret" {
  secret_id = "mongo-uri-${var.environment}"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "mongo_secret_version" {
  secret      = google_secret_manager_secret.mongo_secret.id
  secret_data = var.mongo_uri
}

resource "google_secret_manager_secret_iam_member" "mongo_access" {
  secret_id = google_secret_manager_secret.mongo_secret.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.app_sa.email}"
}
