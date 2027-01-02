# Create a Cloud Router for managing NAT configuration
resource "google_compute_router" "router" {
  name    = "${var.environment}-cloud-router"
  project = var.project_id
  region  = var.region
  network = var.network
}

# Create Cloud NAT to allow private VMs to access the internet
resource "google_compute_router_nat" "nat" {
  name    = "${var.environment}-cloud-nat"
  router  = google_compute_router.router.name
  project = var.project_id
  region  = var.region

  # Automatically allocate external IP addresses for NAT
  nat_ip_allocate_option = "AUTO_ONLY"

  # Apply NAT to all subnet IP ranges in the VPC
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  # Enable NAT logging for troubleshooting
  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}