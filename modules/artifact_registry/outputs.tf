output "repository_name" {
  description = "Artifact Registry repository name"
  value       = google_artifact_registry_repository.docker.name
}

output "repository_url" {
  description = "Docker repository URL"
  value       = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.docker.repository_id}"
}