{inputs, ...}: {
  perSystem = {
    self',
    pkgs,
    lib,
    ...
  }: {
    packages = {
      nixos-vultr-installer = let
        inherit (inputs) nixpkgs;

        module = {lib, ...}: {
          imports = [
            "${nixpkgs}/nixos/modules/installer/cd-dvd/iso-image.nix"
          ];

          system.nixos.variant_id = lib.mkDefault "installer";

          networking = {
            hostName = "nixos-installer";
            useNetworkd = true;
            networkmanager.enable = false;
          };

          systemd.network.networks."10-wan" = {
            matchConfig.Name = "en* eth*";
            networkConfig = {
              DHCP = "yes";
              IPv6AcceptRA = true;
            };
          };

          services.openssh = {
            enable = true;

            settings = {
              PasswordAuthentication = false;
              KbdInteractiveAuthentication = false;
              PermitRootLogin = "yes";
              PubkeyAuthentication = true;
            };
          };

          systemd.services.sshd.wantedBy =
            lib.mkForce ["multi-user.target"];

          users.users.nixos = {
            isNormalUser = true;
            extraGroups = ["wheel"];
            initialHashedPassword = "";

            openssh.authorizedKeys.keys = [
              (lib.strings.trim (builtins.readFile ../users/varun/keys/gpg-id-rsa.pub))
            ];
          };
          users.users.root = {
            initialHashedPassword = "";
            openssh.authorizedKeys.keys = [
              (lib.strings.trim (builtins.readFile ../users/varun/keys/gpg-id-rsa.pub))
            ];
          };

          security.sudo = {
            enable = true;
            wheelNeedsPassword = false;
          };

          nix.settings.trusted-users = ["nixos"];

          boot.kernelParams = [
            "console=tty0"
            "console=ttyS0,115200n8"
          ];

          services.getty.autologinUser = "nixos";
          systemd.services."serial-getty@ttyS0".wantedBy = [
            "getty.target"
          ];

          environment.variables = {
            # For Nix GC to more aggressively perform GC
            # in memory-constrained environments
            GC_INITIAL_HEAP_SIZE = "1M";
          };

          isoImage = {
            makeEfiBootable = false;
            makeBiosBootable = true;
            squashfsCompression = "zstd -Xcompression-level 19";
          };

          hardware = {
            enableRedistributableFirmware = false;
            enableAllFirmware = false;
          };

          documentation = {
            enable = false;
            nixos.enable = false;
          };

          system.stateVersion = lib.trivial.release;
        };

        installer = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [module];
        };
      in
        installer.config.system.build.isoImage;

      tigris-cli = let
        inherit
          (pkgs)
          stdenvNoCC
          fetchFromGitHub
          pnpmConfigHook
          pnpmBuildHook
          nodejs-slim_22
          makeWrapper
          ;
        pnpm = pkgs.pnpm_10.override {
          nodejs-slim = nodejs-slim_22;
        };
      in
        stdenvNoCC.mkDerivation (finalAttrs: {
          pname = "tigris";
          version = "3.21.0";

          src = fetchFromGitHub {
            owner = "tigrisdata";
            repo = "storage";
            rev = "tigris@${finalAttrs.version}";
            hash = "sha256-xuAMUKgrzkZtSbjcuwjzMEle7FEFSSIerDc2tLz8ZwY=";
          };

          pnpmWorkspaces = [
            "@tigrisdata/shared"
            "@tigrisdata/cli"
            "@tigrisdata/iam"
            "@tigrisdata/storage"
          ];

          pnpmDeps = pkgs.fetchPnpmDeps {
            inherit (finalAttrs) pname version src pnpmWorkspaces;
            inherit pnpm;
            fetcherVersion = 5;
            hash = "sha256-HXAmxVUcn9APC49SQlf3/mqf00T3Md1DQ1eaByMx7LM=";
          };

          nativeBuildInputs = [
            pnpm
            pkgs.nodejs_22
            pnpmConfigHook
            pnpmBuildHook
            makeWrapper
          ];

          buildPhase = ''
            runHook preBuild

            pnpm --filter=@tigrisdata/cli... build

            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall

            mkdir -p $out/packages

            # Preserve workspace package locations and their node_modules links.
            cp -a packages/cli $out/packages/
            cp -a packages/iam $out/packages/
            cp -a packages/storage $out/packages/
            cp -a shared $out/

            # Preserve pnpm's virtual store.
            cp -a node_modules $out/

            mkdir -p $out/bin

            makeWrapper ${nodejs-slim_22}/bin/node $out/bin/tigris \
              --add-flags "$out/packages/cli/dist/cli.js"

            ln -s $out/bin/tigris $out/bin/t3

            runHook postInstall
          '';

          meta = {
            description = "Tigris object storage CLI";
            homepage = "https://github.com/tigrisdata/cli";
            license = lib.licenses.mit;
            mainProgram = "tigris";
            platforms = lib.platforms.unix;
          };
        });
    };

    apps.upload-vultr-installer-image = {
      program = let
        package = self'.packages.nixos-vultr-installer;
        isoPath = "${package}/iso/${package.isoName}";
      in
        pkgs.writeShellApplication {
          name = "upload-to-tigris";
          runtimeInputs = [
            self'.packages.tigris-cli
          ];
          text = ''
            BUCKET="varuns-slop-assets"
            KEY="nixos-vultr-installer.iso"
            SRC="${isoPath}"

            if ! tigris whoami >/dev/null 2>&1; then
              tigris login oauth
            fi

            tigris objects put "$BUCKET" "$KEY" "$SRC"
          '';
        };
    };
  };
}
