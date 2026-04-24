terraform {
  required_version = ">= 1.5"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }

  backend "gcs" {
    bucket = "YOUR_PROJECT_ID-tfstate"
    prefix = "sync-service"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}
