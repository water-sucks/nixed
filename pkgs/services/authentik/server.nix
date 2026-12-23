{
  version,
  src,
  frontend,

  rustPlatform,
  python314,
  cmake,
  clang,
  pkg-config,
  go,
  perl,
  openssl,
  ...
}:
rustPlatform.buildRustPackage {
  pname = "authentik-server";
  inherit version src;

  postPatch = ''
    mkdir -p web/dist/standalone/loading

    cp \
      ${frontend}/share/authentik/web/dist/standalone/loading/startup.html \
      web/dist/standalone/loading/startup.html
  '';

  env = {
    PYO3_PYTHON = "${python314}/bin/python3";
    AWS_LC_SYS_USE_SYSTEM = "0";
    AWS_LC_FIPS_SYS_USE_SYSTEM = "0";

    # Unfortunately, the build does require Go
    # for building the aws-lc-fips-sys based
    # on the  source-provided version rather
    # than the nixpkgs or host-provided one.
    HOME = "/build";
    GOPATH = "/build/go";
    GOCACHE = "/build/go-cache";
    GOMODCACHE = "/build/go/pkg/mod";
    GOTOOLCHAIN = "local";

    RUSTFLAGS = "--cfg tokio_unstable";
  };

  nativeBuildInputs = [
    cmake
    clang
    pkg-config
    go
    # Perl is required for building aws-lc-fips-sys
    perl
    openssl
  ];

  buildInputs = [
    python314
  ];

  cargoLock.lockFile = "${src}/Cargo.lock";
  cargoBuildType = "release";

  cargoBuildFlags = [
    "--no-default-features"
    "--features"
    "core"
  ];

  dontCargoUseSystemLibs = true;

  # A lot of tests rely on CA certs being
  # present on the system and I'm frankly
  # too lazy to support this.
  doCheck = false;
}
