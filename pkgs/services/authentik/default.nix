{
  lib,
  pkgs,
  fetchFromGitHub,
  uv2nix,
  pyproject-nix,
  pyproject-build-systems,
  ...
}: let
  version = "2026.11.1";

  src = fetchFromGitHub {
    owner = "goauthentik";
    repo = "authentik";
    tag = "version/${version}";
    hash = "sha256-RJppOAtkdsJ6muw2/Hdg9siwAUcSHoJxPR4HxkQf3dg=";
  };

  mkPackages = {
    rustPlatform,
    python314,
    uv2nix,
    pyproject-nix,
    pyproject-build-systems,
  }: let
    packageArgs = {
      inherit
        version
        src
        rustPlatform
        python314
        uv2nix
        pyproject-nix
        pyproject-build-systems
        ;
    };
  in
    lib.makeScope
    (self:
      lib.callPackageWith (pkgs // packageArgs // self))
    (self: {
      frontend = self.callPackage ./frontend.nix {};
      server = self.callPackage ./server.nix {};
      pythonEnv = self.callPackage ./python {};
      authentik = self.callPackage ./package.nix {};
    });

  mkAuthentik = {
    rustPlatform ? pkgs.rustPlatform,
    python314 ? pkgs.python314,
    uv2nix,
    pyproject-nix,
    pyproject-build-systems,
    packageOverrides ? (_: _: {}),
  }: let
    basePackages = mkPackages {
      inherit
        rustPlatform
        python314
        uv2nix
        pyproject-nix
        pyproject-build-systems
        ;
    };

    packages = basePackages.overrideScope packageOverrides;
  in
    packages.authentik.overrideAttrs (old: {
      passthru =
        (old.passthru or {})
        // {
          inherit packages;
        };
    });
in
  lib.makeOverridable mkAuthentik {
    inherit
      uv2nix
      pyproject-nix
      pyproject-build-systems
      ;
  }
