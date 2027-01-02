variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}
variable "secret_id" {
  description = "Secret Manager secret ID used by the application"
  type        = string
}