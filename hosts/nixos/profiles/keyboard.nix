{pkgs, ...}: let
  inherit (pkgs) via;
in {
  environment.systemPackages = [via];

  services.udev.packages = [via];
}
