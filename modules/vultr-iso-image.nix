{inputs, ...}: {
  perSystem = {
    packages.nixos-vultr-installer = let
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
  };
}
