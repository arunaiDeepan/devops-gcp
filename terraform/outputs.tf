output "service_url" {
  description = "Cloud Run service URL"
  value       = google_cloud_run_v2_service.sync_service.uri
}

output "load_balancer_ip" {
  description = "Static IP for HTTPS load balancer"
  value       = google_compute_global_address.lb_ip.address
}

output "artifact_registry_url" {
  description = "Artifact Registry URL for Docker pushes"
  value       = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.sync_repo.repository_id}"
}

output "jenkins_sa_email" {
  description = "Jenkins service account email"
  value       = google_service_account.jenkins_sa.email
}

output "jenkins_vm_external_ip" {
  description = "External IP for Jenkins VM (QA only)"
  value       = var.environment == "qa" ? google_compute_instance.jenkins_vm[0].network_interface[0].access_config[0].nat_ip : null
}

output "cloud_nat_static_ip" {
  description = "Static egress IP used by Cloud Run via Cloud NAT"
  value       = google_compute_address.cloud_nat_ip.address
}

output "mongodb_internal_ip" {
  description = "MongoDB VM internal IP (reachable from VPC only)"
  value       = google_compute_instance.mongo_vm.network_interface[0].network_ip
}

output "mongodb_connection_hint" {
  description = "MongoDB connection string pattern (credentials in Secret Manager)"
  value       = "mongodb://${local.mongo_user}:<password>@${google_compute_instance.mongo_vm.network_interface[0].network_ip}:27017/<dbname>"
}
