{
  inputs,
  lib,
  ...
}: let
  callPackage = pkgs: path: args: let
    sources = pkgs.callPackage _sources/generated.nix {};
  in
    pkgs.callPackage path ({inherit sources;} // args);

  packages' = {
    get-appname = ./tools/get-appname;
    pi-mcp-adapter = ./tools/pi-mcp-adapter;

    nsmb-mvl = ./games/nsmb-mvl;

    berkeley-mono = ./fonts/berkeley-mono;
  };
in {
  perSystem = {
    pkgs,
    system,
    ...
  }: let
    rustPlatform_1_100 = let
      toolchain =
        (inputs.fenix.packages.${system}.toolchainOf {
          channel = "1.100.0";
          sha256 = "sha256-MFHoWVcPZKjFrLnQnodCXbUsfZcofGfo9tV9fTTvklg=";
        }).minimalToolchain;
    in
      pkgs.makeRustPlatform {
        cargo = toolchain;
        rustc = toolchain;
      };
  in {
    packages =
      (lib.mapAttrs (_: v: callPackage pkgs v {}) packages')
      // {
        authentik = pkgs.callPackage ./services/authentik {
          rustPlatform = rustPlatform_1_100;
          inherit
            (inputs)
            pyproject-nix
            uv2nix
            pyproject-build-systems
            ;
        };
      };
  };

  flake.overlays = {
    default = _final: prev:
      (lib.mapAttrs (_: v: callPackage prev v {}) packages')
      // {
        stable = import inputs.nixpkgs-stable {
          inherit (prev.stdenv.hostPlatform) system;
        };

        formats = (import ./pkgs-lib {inherit (prev) lib pkgs;}).formats // prev.formats;

        fetchHuggingFaceModel = {
          repo,
          rev,
          file,
          hash,
        }:
          prev.fetchurl {
            url = "https://huggingface.co/${repo}/resolve/${rev}/${file}";
            inherit hash;
          };
      };
  };
}
