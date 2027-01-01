resource "google_artifact_registry_repository" "docker" {
  project       = var.project_id
  location      = var.region
  repository_id = var.repository_id

  description = "Docker repository for ${var.environment} Data Modelling Agent"

  format = "DOCKER"
}