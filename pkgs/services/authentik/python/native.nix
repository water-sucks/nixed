{
  pkgs,
  rustPlatform,
}: _final: prev: {
  gssapi = prev.gssapi.overrideAttrs (old: {
    buildInputs =
      (old.buildInputs or [])
      ++ [
        pkgs.krb5
      ];

    NIX_CFLAGS_COMPILE =
      (old.NIX_CFLAGS_COMPILE or "")
      + " -include ${pkgs.krb5.dev}/include/gssapi/gssapi_ext.h";
  });

  lxml = prev.lxml.overrideAttrs (old: {
    buildInputs =
      (old.buildInputs or [])
      ++ [
        pkgs.libxml2
        pkgs.libxslt
        pkgs.zlib
      ];
  });

  python-kadmin-rs = prev.python-kadmin-rs.overrideAttrs (old: {
    nativeBuildInputs =
      (old.nativeBuildInputs or [])
      ++ [
        rustPlatform.rust.rustc
        rustPlatform.rust.cargo
        pkgs.pkg-config
        rustPlatform.bindgenHook
      ];

    buildInputs =
      (old.buildInputs or [])
      ++ [
        pkgs.krb5
      ];
  });

  cryptography = prev.cryptography.overrideAttrs (old: {
    buildInputs =
      (old.buildInputs or [])
      ++ [
        pkgs.openssl
      ];
  });

  xmlsec = prev.xmlsec.overrideAttrs (old: {
    nativeBuildInputs =
      (old.nativeBuildInputs or [])
      ++ [
        pkgs.pkg-config
        pkgs.libtool
      ];

    buildInputs =
      (old.buildInputs or [])
      ++ [
        pkgs.xmlsec
        pkgs.libxml2
      ];
  });

  psycopg-c = prev.psycopg-c.overrideAttrs (old: {
    nativeBuildInputs =
      (old.nativeBuildInputs or [])
      ++ [
        pkgs.libpq.pg_config
        pkgs.pkg-config
      ];

    buildInputs =
      (old.buildInputs or [])
      ++ [
        pkgs.libpq.pg_config
      ];
  });
}
