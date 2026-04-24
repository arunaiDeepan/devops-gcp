# -----------------------------------------------------------------------------
# Secret Manager: MongoDB connection URIs (auto-generated from VM internal IP)
# One secret per environment, each pointing to a separate database on the VM.
# -----------------------------------------------------------------------------

resource "google_secret_manager_secret" "mongo_secret" {
  for_each  = local.mongo_dbs
  secret_id = "mongo-uri-${each.key}"

  replication {
    auto {}
  }

  depends_on = [time_sleep.wait_for_apis]
}

resource "google_secret_manager_secret_version" "mongo_secret_version" {
  for_each = local.mongo_dbs
  secret   = google_secret_manager_secret.mongo_secret[each.key].id

  # Auto-constructed URI pointing to the MongoDB VM's internal IP
  secret_data = "mongodb://${local.mongo_user}:${local.mongo_password}@${google_compute_instance.mongo_vm.network_interface[0].network_ip}:27017/${each.value}?authSource=${each.value}"
}

resource "google_secret_manager_secret_iam_member" "mongo_access" {
  for_each  = local.mongo_dbs
  secret_id = google_secret_manager_secret.mongo_secret[each.key].id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.app_sa.email}"
}
