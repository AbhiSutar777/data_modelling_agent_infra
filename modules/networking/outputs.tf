output "vpc_name" {
  description = "Created VPC name"
  value       = google_compute_network.vpc.name
}

output "vpc_id" {
  description = "Created VPC ID"
  value       = google_compute_network.vpc.id
}

output "subnet_name" {
  description = "Created subnet name"
  value       = google_compute_subnetwork.subnet.name
}

output "subnet_id" {
  description = "Created subnet ID"
  value       = google_compute_subnetwork.subnet.id
}

output "subnet_cidr" {
  description = "Created subnet CIDR"
  value       = google_compute_subnetwork.subnet.ip_cidr_range
}