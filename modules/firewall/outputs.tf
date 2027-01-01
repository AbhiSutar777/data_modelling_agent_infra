output "internal_firewall_name" {
  value = google_compute_firewall.allow_internal.name
}

output "iap_ssh_firewall_name" {
  value = google_compute_firewall.allow_iap_ssh.name
}

output "lb_app_firewall_name" {
  value = google_compute_firewall.allow_lb_app.name
}