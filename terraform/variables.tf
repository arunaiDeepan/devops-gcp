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

variable "alert_email" {
  description = "Email address for alerts"
  type        = string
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
