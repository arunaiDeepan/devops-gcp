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
  description = "Custom domain for HTTPS load balancer (optional, leave empty to use LB IP)"
  type        = string
  default     = ""
}

variable "mongo_password" {
  description = "MongoDB admin and app user password. Leave empty to auto-generate."
  type        = string
  default     = ""
  sensitive   = true
}

variable "mongo_vm_machine_type" {
  description = "Machine type for MongoDB VM"
  type        = string
  default     = "e2-small"
}

variable "alert_email" {
  description = "Email address for alerts"
  type        = string
}

variable "zone" {
  description = "GCP zone for VMs (Jenkins, MongoDB)"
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
