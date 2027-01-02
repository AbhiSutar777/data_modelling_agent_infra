
variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "vm_name" {
  description = "Compute Engine VM name"
  type        = string
}

variable "machine_type" {
  description = "Compute Engine machine type"
  type        = string
  default     = "e2-small"
}

variable "zone" {
  description = "GCP zone"
  type        = string
}

variable "network" {
  description = "Existing VPC network ID"
  type        = string
}

variable "subnetwork" {
  description = "Existing subnet ID"
  type        = string
}

variable "service_account_email" {
  description = "Existing application service account email"
  type        = string
}

variable "container_image" {
  description = "Full Artifact Registry container image URL"
  type        = string
}

variable "artifact_registry_hostname" {
  description = "Artifact Registry Docker hostname"
  type        = string
  default     = "asia-south1-docker.pkg.dev"
}

variable "app_port" {
  description = "Chatbot application port"
  type        = number
  default     = 8501
}
