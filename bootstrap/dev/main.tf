
terraform {
  required_version = ">= 1.10.0, < 2.0.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0, < 8.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# Enable Cloud Storage API
resource "google_project_service" "storage_api" {
  project = var.project_id
  service = "storage.googleapis.com"

  disable_on_destroy = false
}

# Create Terraform remote state bucket
resource "google_storage_bucket" "terraform_state" {

  name     = "${var.project_id}-tfstate"
  project  = var.project_id
  location = var.region

  storage_class = "STANDARD"

  # Prevent public access
  public_access_prevention = "enforced"

  # Use IAM-based bucket access
  uniform_bucket_level_access = true

  # Enable object versioning
  versioning {
    enabled = true
  }

  # Prevent accidental bucket deletion
  force_destroy = false

  labels = {
    environment = var.environment
    managed_by  = "terraform"
    purpose     = "terraform-state"
  }

  lifecycle {
    prevent_destroy = true
  }

  depends_on = [
    google_project_service.storage_api
  ]
}
