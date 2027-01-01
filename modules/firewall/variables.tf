variable "environment" {
  description = "Environment name"
  type        = string
}

variable "network" {
  description = "VPC network self link"
  type        = string
}

variable "subnet_cidr" {
  description = "Subnet CIDR range"
  type        = string
}