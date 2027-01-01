# Create application service account
resource "google_service_account" "app_service_account" {
  project      = var.project_id
  account_id   = "${var.environment}-data-agent-vm"
  display_name = "${upper(var.environment)} Data Modelling Agent VM"
  description  = "Service account for Data Modelling Agent application VMs"
}

# Allow application VMs to pull Docker images
resource "google_project_iam_member" "artifact_registry_reader" {
  project = var.project_id
  role    = "roles/artifactregistry.reader"
  member  = "serviceAccount:${google_service_account.app_service_account.email}"
}

# Allow application VMs to write logs
resource "google_project_iam_member" "logging_writer" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.app_service_account.email}"
}

# Allow application VMs to write monitoring metrics
resource "google_project_iam_member" "monitoring_metric_writer" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.app_service_account.email}"
}