
output "vm_name" {
  description = "Compute Engine VM name"
  value       = google_compute_instance.app_vm.name
}

output "vm_id" {
  description = "Compute Engine VM ID"
  value       = google_compute_instance.app_vm.id
}

output "internal_ip" {
  description = "VM internal IP address"
  value       = google_compute_instance.app_vm.network_interface[0].network_ip
}

output "external_ip" {
  description = "VM external IP address"
  value       = google_compute_instance.app_vm.network_interface[0].access_config[0].nat_ip
}

output "zone" {
  description = "VM deployment zone"
  value       = google_compute_instance.app_vm.zone
}
