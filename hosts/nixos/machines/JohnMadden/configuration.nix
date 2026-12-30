{pkgs, ...}: {
  imports = [
    ./modules
    ./hardware-configuration.nix
  ];

  # Since this is running on a VPS with extremely limited
  # RAM and without ZFS snapshots, impermanence does not
  # provide us much value at the moment.
  environment.persistence."/persist".enable = false;

  users.users.admin = {
    description = "JohnMadden admin";
    shell = pkgs.bash;
    isNormalUser = true;
    extraGroups = ["wheel"];
    openssh.authorizedKeys.keys = [
      (builtins.readFile ../../../../users/varun/keys/gpg-id-rsa.pub)
    ];
  };

  security.sudo.wheelNeedsPassword = false;

  networking = {
    hostId = "38829caf";

    useNetworkd = true;

    useDHCP = false;
    usePredictableInterfaceNames = false;

    nameservers = [
      # Cloudflare DNS
      "1.1.1.1"
      "1.0.0.1"
      "2606:4700:4700::1111"
      "2606:4700:4700::1001"
    ];
  };

  systemd.network = {
    enable = true;
    networks = {
      "10-wan" = {
        matchConfig.Name = ["en*" "eth*"];
        networkConfig = {
          DHCP = "yes";
          IPv6AcceptRA = true;
        };

        # Keep boot from hanging if a secondary/unused interface is down
        linkConfig.RequiredForOnline = "routable";
      };
    };

    wait-online.anyInterface = true;
  };

  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNSSEC = "yes";
      DNSOverTLS = "yes";
      Domains = ["~."];
      MulticastDNS = "no";
    };
  };

  sops.age.keyFile = "/var/secrets/sops_key";

  documentation = {
    enable = false;
    nixos.enable = false;
  };

  programs.nixos-cli = {
    option-cache.enable = false;
  };

  services.journald = {
    settings.Journal = {
      SystemMaxUse = "100M";
      RuntimeMaxUse = "32M";
    };
  };

  system.stateVersion = "27.05";
}
