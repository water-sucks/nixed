{
  config,
  lib,
  ...
}: {
  networking.wireguard.enable = true;

  sops.secrets = {
    newt-env = {
      sopsFile = ../secrets/newt.env;
      format = "dotenv";
      mode = "0400";
    };
  };

  services.newt = {
    enable = true;
    environmentFile = config.sops.secrets.newt-env.path;
    settings = {
      endpoint = "https://pangolin.snare.dev";
      # native = true;
    };
  };

  users.users.newt = {
    isSystemUser = true;
    group = "newt";
  };
  users.groups.newt = {};

  systemd.services.newt = {
    serviceConfig = {
      DynamicUser = lib.mkForce false;
      User = "newt";
      Group = "newt";

      StateDirectory = "newt";
      StateDirectoryMode = "0700";

      # RuntimeDirectory = "wireguard";
      # RuntimeDirectoryMode = "0755";

      Environment = [
        "HOME=/var/lib/newt"
      ];

      # NoNewPrivileges = true;
      # PrivateUsers = lib.mkForce false;
      # PrivateDevices = lib.mkForce false;
      # AmbientCapabilities = ["CAP_NET_ADMIN"];
      # CapabilityBoundingSet = ["CAP_NET_ADMIN"];
    };
  };
}
