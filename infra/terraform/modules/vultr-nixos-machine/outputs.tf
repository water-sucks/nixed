output "id" {
  value = vultr_instance.machine.id
}

output "name" {
  value = vultr_instance.machine.label
}

output "public_ipv4" {
  value = vultr_instance.machine.main_ip
}

output "private_ipv4" {
  value = vultr_instance.machine.internal_ip
}

output "region" {
  value = vultr_instance.machine.region
}
