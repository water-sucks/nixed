{
  version,
  src,

  stdenv,
  nodejs_26,
  pnpm_12,
  fetchPnpmDeps,
  pnpmConfigHook,
}: let
  nodejs = nodejs_26;
  pnpm = pnpm_12;
in
  stdenv.mkDerivation (finalAttrs: {
    pname = "authentik-frontend";
    inherit version src;

    pnpmRoot = "web";

    pnpmDeps = fetchPnpmDeps {
      inherit (finalAttrs) pname version src;
      inherit pnpm;
      sourceRoot = "${src.name}/web";
      fetcherVersion = 5;
      hash = "sha256-ycxmAC96ep3fozfgtjTmLAP/7GQiVAWNKO+Agda5KqA=";
    };

    env = {
      NODE_ENV = "production";
    };

    nativeBuildInputs = [
      nodejs
      pnpm
      pnpmConfigHook
    ];

    buildPhase = ''
      runHook preBuild

      pnpm --dir web run build
      pnpm --dir web run build:sfe

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out/share/authentik/web

      cp -r web/dist $out/share/authentik/web/
      cp -r web/authentik $out/share/authentik/web/

      runHook postInstall
    '';
  })
