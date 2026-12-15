locals {
  varun_gpg_key_id = trimspace(file("../../../../users/varun/keys/gpg-id-rsa.pub"))
}

resource "vultr_ssh_key" "varun_gpg" {
  name    = "varun-gpg"
  ssh_key = local.varun_gpg_key_id
}

resource "vultr_vpc" "varuns_vultr_playground" {
  description = "Varun's Vultr playground of cloud compute"
  region      = var.region
}

module "john_madden" {
  source = "../../modules/vultr-nixos-machine"

  name   = "JohnMadden"
  region = var.region
  plan   = "vhp-1c-2gb-amd"

  vpc_ids = [vultr_vpc.varuns_vultr_playground.id]

  tags = ["pangolin"]

  install_nixos = var.nixos_bootstrap != null

  vultr_ssh_key_ids = [vultr_ssh_key.varun_gpg.id]

  nixos_flake         = "sourcehut:~watersucks/nixed"
  nixos_configuration = "JohnMadden"

  # This machine is far too small to support
  # building locally; no, I did not hamstring
  # it just because, I need to save money.
  build_on_remote = false

  authorized_keys = [local.varun_gpg_key_id]

  extra_files = var.nixos_bootstrap != null ? {
    sops_encryption_key = {
      src  = var.nixos_bootstrap.john_madden_sops_age_key_path
      dest = "/var/secrets/sops-key"
      mode = "0400"
    }
  } : {}
}
