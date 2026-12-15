module "nixos_system" {
  count = var.install_nixos ? 1 : 0

  source = "git::https://github.com/nix-community/nixos-anywhere.git//terraform/nix-build?ref=${var.nixos_anywhere_ref}"

  attribute = "${var.nixos_flake}#nixosConfigurations.${var.nixos_configuration}.config.system.build.toplevel"
}

module "nixos_disko" {
  count = var.install_nixos ? 1 : 0

  source = "git::https://github.com/nix-community/nixos-anywhere.git//terraform/nix-build?ref=${var.nixos_anywhere_ref}"


  attribute = "${var.nixos_flake}#nixosConfigurations.${var.nixos_configuration}.config.system.build.diskoScript"
}

module "install_nixos" {
  count = var.install_nixos ? 1 : 0

  source = "git::https://github.com/nix-community/nixos-anywhere.git//terraform/install?ref=${var.nixos_anywhere_ref}"

  nixos_system      = module.nixos_system[0].result.out
  nixos_partitioner = module.nixos_disko[0].result.out

  instance_id = vultr_instance.machine.id

  target_host = vultr_instance.machine.main_ip
  # TODO: make users configurable?
  target_user = "nixos"

  build_on_remote = var.build_on_remote

  extra_files_script = "${path.module}/scripts/install-extra-files.sh"

  # TODO: add support for extra env vars during install?
  extra_environment = {
    EXTRA_FILES_JSON = jsonencode(var.extra_files)
  }
}
