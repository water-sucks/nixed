{config, ...}: {
  hardware.cpu.amd.updateMicrocode = true;

  boot = {
    loader = {
      efi.canTouchEfiVariables = true;
      systemd-boot.enable = true;
    };

    zfs = {
      devNodes = "/dev/disk/by-uuid";
      requestEncryptionCredentials = true;
      forceImportRoot = false;
    };

    initrd = {
      systemd = {
        settings.Manager = {
          DefaultDeviceTimeoutSec = "infinity";
        };

        # Enable the systemd network management facilities
        # in the initrd.
        network = {
          enable = true;
          wait-online = {
            enable = true;
            anyInterface = true;
          };

          inherit (config.systemd.network) networks links;
        };

        users.root.shell = "/bin/systemd-tty-ask-password-agent";
      };

      network = {
        enable = true;
        # TODO: configure tailscale || newt for remote initrd access
        ssh = {
          enable = true;
          hostKeys = [
            "/persist/var/secrets/initrd/ssh_host_key"
          ];
          authorizedKeys = [
            (builtins.readFile ../../../../users/varun/keys/gpg-id-rsa.pub)
          ];
        };
      };

      availableKernelModules = ["nvme" "iwlwifi" "r8169" "xhci_pci" "ahci" "usb_storage" "usbhid" "sd_mod"];
    };

    kernelModules = ["kvm-amd"];
  };

  zfs.impermanence = {
    enable = true;
    volumes = [
      {
        volume = "rpool/root";
        target = "blank";
      }
    ];
  };

  fileSystems."/" = {
    device = "rpool/root";
    fsType = "zfs";
    neededForBoot = true;
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/84EF-3E10";
    fsType = "vfat";
  };

  fileSystems."/nix" = {
    device = "rpool/nix";
    fsType = "zfs";
    neededForBoot = true;
  };

  fileSystems."/persist" = {
    device = "rpool/persist";
    fsType = "zfs";
    neededForBoot = true;
  };

  fileSystems."/locker/db-snapshots" = {
    device = "rpool/db-snapshots";
    fsType = "zfs";
  };

  fileSystems."/var/lib/openbao" = {
    device = "rpool/openbao";
    fsType = "zfs";
  };

  swapDevices = [
    {device = "/dev/zvol/rpool/swap";}
  ];

  services.zfs = {
    autoScrub = {
      enable = true;
      interval = "monthly";
    };

    trim = {
      enable = true;
      interval = "weekly";
    };
  };
}
