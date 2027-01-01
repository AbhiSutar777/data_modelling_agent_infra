terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
  }
}

### Enagle the Compute Engine API for the project...
resource "google_project_service" "compute" {
  project            = var.project_id
  service            = "compute.googleapis.com"
  disable_on_destroy = false
}

#### Create the VPC and Subnet for the project...
module "networking" {
  source = "../../modules/networking"

  vpc_name    = "prod-vpc"
  subnet_name = "prod-subnet"
  subnet_cidr = "10.20.0.0/24"
  region      = var.region

  ### Ensure that the networking module is created after the Compute Engine API is enabled...
  depends_on = [
    google_project_service.compute
  ]
}