{
  lib,
  pkgs,
  src,
  python314,
  rustPlatform,
  uv2nix,
  pyproject-nix,
  pyproject-build-systems,
  ...
}: let
  workspace = uv2nix.lib.workspace.loadWorkspace {
    workspaceRoot = src;

    # Upstream Docker additionally disables wheels for these two.
    # lxml and xmlsec are already configured this way in pyproject.toml.
    config = config:
      lib.recursiveUpdate config {
        tool.uv.no-binary-package = [
          "cryptography"
          "python-kadmin-rs"
        ];
      };
  };

  generatedOverlay = workspace.mkPyprojectOverlay {
    sourcePreference = "wheel";
  };

  pythonBase = pkgs.callPackage pyproject-nix.build.packages {
    python = python314;
  };

  pythonSet = pythonBase.overrideScope (
    lib.composeManyExtensions [
      pyproject-build-systems.overlays.default
      generatedOverlay
      (import ./overrides.nix)
      (import ./native.nix {
        inherit pkgs rustPlatform;
      })
    ]
  );

  pythonEnv =
    (pythonSet.mkVirtualEnv
      "authentik-python-${python314.version}"
      workspace.deps.default)
  .overrideAttrs (old: {
      venvSkip =
        (old.venvSkip or [])
        ++ [
          "lib/python3.14/site-packages/docs/source/conf.py"
        ];
    });
in
  pythonEnv.overrideAttrs (old: {
    passthru =
      (old.passthru or {})
      // {
        inherit workspace pythonSet;
      };
  })
