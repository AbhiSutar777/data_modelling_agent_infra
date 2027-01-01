terraform {
  backend "gcs" {
    bucket = "data-agent-dev-519414-tfstate"
    prefix = "infrastructure"
  }
}