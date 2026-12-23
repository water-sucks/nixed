final: prev: let
  inherit (final) resolveBuildSystem;

  buildSystemOverrides = {
    gssapi = {
      setuptools = [];
      cython = [];
    };

    psycopg-c = {
      setuptools = [];
    };

    opencontainers = {
      setuptools = [];
    };

    lxml = {
      setuptools = [];
    };

    xmlsec = {
      setuptools = [];
      pkgconfig = [];
      lxml = [];
    };
  };
in
  builtins.mapAttrs
  (name: spec:
    prev.${name}.overrideAttrs (old: {
      nativeBuildInputs =
        (old.nativeBuildInputs or [])
        ++ resolveBuildSystem spec;
    }))
  buildSystemOverrides
