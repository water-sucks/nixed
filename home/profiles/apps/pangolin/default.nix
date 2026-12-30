{
  pkgs,
  lib,
  ...
}: let
  inherit (pkgs.stdenv.hostPlatform) isLinux;

  pangolin-cli = pkgs.pangolin-cli.overrideAttrs (_: {
    version = "0.25.0";
    src = pkgs.fetchFromGitHub {
      owner = "fosrl";
      repo = "cli";
      tag = "0.25.0";
      hash = "sha256-ZF3qHrYEiXCdzvfytQjHcJknNsdasZTCDHcovbcww1U=";
    };

    patches = [
      ./exempt-completion-from-guards.patch
    ];

    vendorHash = "sha256-xqlxIZbBqtLqRgKdk0E8LrZv5htWH712ltqlkHWMmIE=";
  });
in
  lib.mkMerge [
    {
      home.packages = [
        pangolin-cli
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
