{
  pkgs,
  lib,
  ...
}: let
  inherit (pkgs.stdenv.hostPlatform) isLinux;
in {
  users.users.varun = lib.mkMerge [
    {
      uid = 1000;
      description = "Varun Narravula";
      shell = pkgs.zsh;
    }
    (lib.mkIf isLinux {
      extraGroups = ["wheel" "audio" "video" "input" "networkmanager" "libvirtd" "adbusers" "dialout" "docker"];
      isNormalUser = true;
      openssh.authorizedKeys.keys = [
        (builtins.readFile ./keys/gpg-id-rsa.pub)
      ];
    })
  ];

  home-manager.users.varun = ./home.nix;
}
