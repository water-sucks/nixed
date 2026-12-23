{
  version,
  src,
  frontend,
  server,

  pythonEnv,
  lib,
  stdenvNoCC,
  makeWrapper,
  cacert,
  geoip,
  ...
}: let
  app = "$out/share/authentik";
  runtime = "$out/lib/authentik";
in
  stdenvNoCC.mkDerivation {
    pname = "authentik";
    inherit version src;

    dontBuild = true;

    nativeBuildInputs = [
      makeWrapper
    ];

    installPhase = ''
      runHook preInstall

      mkdir -p \
        ${app}/authentik \
        ${app}/lifecycle \
        ${app}/packages \
        ${app}/schemas \
        ${app}/locale \
        ${app}/blueprints \
        ${app}/web \
        ${app}/tests \
        ${app}/ak-root \
        ${runtime} \
        $out/bin \
        $out/etc

      cp -r $src/authentik/. ${app}/authentik/
      cp -r $src/lifecycle/. ${app}/lifecycle/
      cp -r $src/packages/. ${app}/packages/

      cp -r $src/schemas/. ${app}/schemas/
      cp -r $src/locale/. ${app}/locale/
      cp -r $src/blueprints/. ${app}/blueprints/

      ln -s ${frontend}/share/authentik/web/dist \
        ${app}/web/dist
      ln -s ${frontend}/share/authentik/web/authentik \
        ${app}/web/authentik

      cp $src/manage.py ${app}/manage.py

      ln -s ${pythonEnv} ${runtime}/python

      ln -s ${server}/bin/authentik \
        ${app}/authentik-bin
      ln -s ${server}/bin/authentik \
        $out/bin/authentik-server

      ln -s ${geoip} ${app}/geoip

      ln -s ${app}/packages ${app}/ak-root/packages

      cp $src/authentik/sources/kerberos/krb5.conf \
        $out/etc/krb5.conf

      # Like the heathen smorgasboard this is,
      # authentik expects its application root
      # to be the current working  directory
      # because it launches gunicorn using
      # a relative path.
      #
      # Instead of potentially patching the source
      # for a lot of these, it is more worth it to
      # just configure /var/lib/authentik to be the
      # place to write to via a NixOS module instead.
      makeWrapper ${pythonEnv}/bin/ak $out/bin/ak \
        --chdir ${app} \
        --prefix PATH : "${server}/bin:${app}/lifecycle:${pythonEnv}/bin" \
        --set VENV_PATH "${pythonEnv}" \
        --set PYTHONPATH "${app}:${app}/lifecycle" \
        --set PYTHONUNBUFFERED 1 \
        --set PYTHONDONTWRITEBYTECODE 1 \
        --set TMPDIR /dev/shm \
        --set GOFIPS 1 \
        --set RUST_BACKTRACE full \
        --set-default SSL_CERT_FILE "${cacert}/etc/ssl/certs/ca-bundle.crt" \
        --set-default REQUESTS_CA_BUNDLE "${cacert}/etc/ssl/certs/ca-bundle.crt"

      runHook postInstall
    '';

    meta = {
      description = "Authentik identity provider";
      homepage = "https://goauthentik.io";
      mainProgram = "ak";
      license = lib.licenses.mit;
      platforms = lib.platforms.linux;
    };
  }
