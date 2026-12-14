resource "vultr_instance" "machine" {
  label    = var.name
  hostname = var.name

  region = var.region
  plan   = var.plan
  iso_id = var.installer_iso_id

  vpc_ids = var.vpc_ids

  ssh_key_ids = var.vultr_ssh_key_ids

  enable_ipv6      = var.enable_ipv6
  activation_email = false

  tags = concat(["nixos", "opentofu"], var.tags)
}
