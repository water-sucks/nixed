{
  config,
  pkgs,
  ...
}: {
  imports = [
    ./modules
    ./hardware-configuration.nix
  ];

  networking = {
    hostId = "6d421a34";
    useDHCP = false;
    useNetworkd = true;
    usePredictableInterfaceNames = false;
  };

  systemd.network = {
    enable = true;
    links = {
      "10-eth0" = {
        matchConfig.MACAddress = "24:4b:fe:59:44:99";
        linkConfig.Name = "eth0";
      };
    };

    networks = {
      "10-wired" = {
        matchConfig.Name = "eth0";
        DHCP = "no";
        address = [
          "192.168.1.69/24"
        ];
        routes = [
          {Gateway = "192.168.1.254";}
        ];
      };
    };
  };

  i18n.defaultLocale = "en_US.UTF-8";

  sops = {
    age.keyFile = "/persist/var/secrets/sops_key";
    secrets = {
      ssh-host-key = {
        sopsFile = ./secrets/ssh_keys.yml;
        format = "yaml";
        key = "host_key";
        neededForUsers = true;
      };
      tailscale-key = {
        sopsFile = ./secrets/tailscale.yml;
        format = "yaml";
        key = "auth_key";
      };
      sanjay-soup-env = {
        sopsFile = ./secrets/sanjay_soup.env;
        format = "dotenv";
        mode = "0400";
        owner = "sanjay";
        group = "sanjay";
      };
    };
  };

  environment.persistence."/persist" = {
    hideMounts = true;
    directories = [
      "/var/log"
      "/var/lib/nixos"
      "/var/lib/systemd/coredump"
      "/var/secrets"
      "/etc/ssh"
    ];
    files = [
      "/etc/machine-id"
    ];
  };

  users.users.admin = {
    description = "BoJackson admin";
    shell = pkgs.bash;
    isNormalUser = true;
    extraGroups = ["wheel"];
    openssh.authorizedKeys.keys = [
      (builtins.readFile ../../../../users/varun/keys/gpg-id-rsa.pub)
    ];
  };

  security.sudo.wheelNeedsPassword = false;

  services.openssh = {
    hostKeys = [
      {
        inherit (config.sops.secrets.ssh-host-key) path;
        type = "ed25519";
      }
    ];
  };

  services.tailscale = {
    authKeyFile = config.sops.secrets.tailscale-key.path;
  };

  systemd.services.sanjaysoup = {
    serviceConfig = {
      EnvironmentFile = config.sops.secrets.sanjay-soup-env.path;
    };
  };

  # TODO: configure syncoid

  services.earlyoom.enable = true;

  documentation = {
    enable = false;
    nixos.enable = false;
  };

  programs.nixos-cli = {
    option-cache.enable = false;
  };

  system.stateVersion = "26.05";
}
