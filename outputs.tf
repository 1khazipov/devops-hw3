output "ssh" {
  value = "ssh -i ~/.ssh/${local.vm_name} yc-user@${yandex_compute_instance.bookstore.network_interface[0].nat_ip_address}"
}

output "url" {
  value = "http://${yandex_compute_instance.bookstore.network_interface[0].nat_ip_address}:8080"
}
