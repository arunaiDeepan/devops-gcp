variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
}

variable "environment" {
  description = "Deployment environment: qa | staging | prod"
  type        = string
}

variable "min_instances" {
  description = "Minimum Cloud Run instances"
  type        = number
  default     = 0
}

variable "max_instances" {
  description = "Maximum Cloud Run instances"
  type        = number
  default     = 5
}

variable "domain_name" {
  description = "Custom domain for HTTPS load balancer"
  type        = string
}

variable "mongo_uri" {
  description = "MongoDB connection string"
  type        = string
  sensitive   = true
}

variable "mongo_uris" {
  description = "MongoDB URIs keyed by environment (qa, staging, prod)"
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "alert_email" {
  description = "Email address for alerts"
  type        = string
}

variable "zone" {
  description = "GCP zone for Jenkins VM"
  type        = string
  default     = "us-central1-a"
}

variable "jenkins_machine_type" {
  description = "Machine type for Jenkins VM"
  type        = string
  default     = "e2-medium"
}

variable "jenkins_boot_disk_size_gb" {
  description = "Boot disk size (GB) for Jenkins VM"
  type        = number
  default     = 30
}

variable "ssh_source_ranges" {
  description = "CIDR ranges allowed to SSH Jenkins VM"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

locals {
  name_prefix  = "${var.environment}-sync"
  service_name = "${local.name_prefix}-service"
  sa_email     = "${local.name_prefix}-sa@${var.project_id}.iam.gserviceaccount.com"
  common_labels = {
    environment = var.environment
    managed-by  = "terraform"
    service     = "sync-service"
  }
}
