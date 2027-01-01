output "service_account_email" {
  description = "Application service account email"
  value       = google_service_account.app_service_account.email
}

output "service_account_id" {
  description = "Application service account ID"
  value       = google_service_account.app_service_account.id
}