resource "vultr_iso_private" "nixos_installer" {
  url = "https://slop-assets.snare.dev/nixos-vultr-installer.iso"
}

resource "vultr_instance" "machine" {
  label    = var.name
  hostname = var.name

  region = var.region
  plan   = var.plan
  iso_id = coalesce(var.installer_iso_id, vultr_iso_private.nixos_installer.id)

  vpc_ids = var.vpc_ids

  ssh_key_ids = var.vultr_ssh_key_ids

  enable_ipv6      = var.enable_ipv6
  activation_email = false

  tags = concat(["nixos", "opentofu"], var.tags)

  lifecycle {
    ignore_changes = [iso_id]
  }
}

resource "terraform_data" "detach_installer_iso" {
  count = var.install_nixos ? 1 : 0

  triggers_replace = [
    vultr_instance.machine.id,
  ]

  depends_on = [module.install_nixos]

  provisioner "local-exec" {
    command = <<-EOT
      curl --fail --silent --show-error \
        -X POST \
        -H "Authorization: Bearer $VULTR_API_KEY" \
        "https://api.vultr.com/v2/instances/${vultr_instance.machine.id}/iso/detach"
    EOT
  }
}
