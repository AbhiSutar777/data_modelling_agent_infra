terraform {
  backend "gcs" {
    bucket = "data-agent-prod-519414-tfstate"
    prefix = "infrastructure"
  }
}