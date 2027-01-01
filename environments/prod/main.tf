terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
  }
}
###-------------------------------------------------------------------------------------

### Enagle the Compute Engine API for the project...
resource "google_project_service" "compute" {
  project            = var.project_id
  service            = "compute.googleapis.com"
  disable_on_destroy = false
}

#### Enable the IAM API for the project...
resource "google_project_service" "iam" {
  project            = var.project_id
  service            = "iam.googleapis.com"
  disable_on_destroy = false
}
###-------------------------------------------------------------------------------------
#### Create the VPC and Subnet for the project...
module "networking" {
  source = "../../modules/networking"

  vpc_name    = var.vpc_name
  subnet_name = var.subnet_name
  subnet_cidr = var.subnet_cidr
  region      = var.region

  ### Ensure that the networking module is created after the Compute Engine API is enabled...
  depends_on = [
    google_project_service.compute
  ]
}
###-------------------------------------------------------------------------------------
### Create the firewall rules for the project...
module "firewall" {
  source = "../../modules/firewall"

  environment = "prod"
  network     = module.networking.vpc_id
  subnet_cidr = var.subnet_cidr

  depends_on = [
    google_project_service.compute
  ]
}
###-------------------------------------------------------------------------------------
#### Create the IAM service account for the project...
module "iam" {
  source = "../../modules/iam"

  project_id  = var.project_id
  environment = "prod"

  depends_on = [
    google_project_service.iam
  ]
}