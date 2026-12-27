{
  pkgs,
  lib,
  ...
}: let
  inherit (pkgs.stdenv.hostPlatform) isLinux;
in
  lib.mkMerge [
    {
      home.packages = [
        pkgs.pangolin-cli
      ];
    }
    (lib.mkIf isLinux {
      persistence = {
        directories = [
          ".config/pangolin"
        ];
      };
    })
  ]
