locals {
  managed_envs = toset(["qa", "staging", "prod"])
}

resource "google_secret_manager_secret" "mongo_secret" {
  for_each  = local.managed_envs
  secret_id = "mongo-uri-${each.key}"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "mongo_secret_version" {
  for_each = local.managed_envs
  secret   = google_secret_manager_secret.mongo_secret[each.key].id
  # If mongo_uris map is provided, it takes precedence; otherwise fallback to mongo_uri.
  secret_data = lookup(var.mongo_uris, each.key, var.mongo_uri)
}

resource "google_secret_manager_secret_iam_member" "mongo_access" {
  for_each  = local.managed_envs
  secret_id = google_secret_manager_secret.mongo_secret[each.key].id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.app_sa.email}"
}
