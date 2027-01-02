variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "environment" {
  description = "Environment name such as dev or prod"
  type        = string
}

variable "region" {
  description = "GCP region where Cloud Router and NAT will be created"
  type        = string
}

variable "network" {
  description = "VPC network ID for Cloud Router"
  type        = string
}