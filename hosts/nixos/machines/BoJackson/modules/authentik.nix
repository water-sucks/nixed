{
  self,
  config,
  pkgs,
  lib,
  ...
}: let
  inherit (pkgs.stdenv.hostPlatform) system;
  inherit (self.packages.${system}) authentik;

  yamlFormat = pkgs.formats.yaml {};

  authentikRootDir = "/var/lib/authentik";

  settings = {
    secret_key = config.sops.secrets.authentik-key.path;

    postgresql = {
      host = "/run/postgresql";
      port = config.services.postgresql.settings.port;
      name = "authentik";
      user = "authentik";
      password = "";
      sslmode = "disable";
    };

    web = {
      base_url = "https://auth.snare.dev";
    };

    storage = {
      backend = "file";
      file = {
        path = "${authentikRootDir}/data";
      };
    };

    cert_discovery_dir = "${authentikRootDir}/certs";

    # Why the FUCK is this hardcoded bruh find a better way
    # to do this
    blueprints_dir = "${authentik}/share/authentik/blueprints";

    disable_update_check = true;
    disable_startup_analytics = true;
    error_reporting = {
      enable = false;
    };

    outposts = {
      discover = false;
      disable_embedded_outpost = false;
    };
  };

  settingsFile = yamlFormat.generate "authentik-config.yml" settings;

  mkService = {
    command,
    description,
    httpAddress ? "127.0.0.1",
    metricsAddress ? "127.0.0.1",
    httpPort,
    metricsPort,
  }: {
    inherit description;
    wantedBy = ["multi-user.target"];
    after = [
      "network-online.target"
      "postgresql.service"
    ];
    wants = ["network-online.target"];
    requires = ["postgresql.service"];
    restartTriggers = [settingsFile];

    environment = {
      AUTHENTIK_LISTEN__HTTP = "${httpAddress}:${toString httpPort}";
      AUTHENTIK_LISTEN__METRICS = "${metricsAddress}:${toString metricsPort}";
    };

    serviceConfig = {
      Type = "simple";
      User = "authentik";
      Group = "authentik";
      WorkingDirectory = authentikRootDir;
      StateDirectory = "authentik";
      StateDirectoryMode = "0750";
      ExecStart = "${lib.getExe authentik} ${command}";
      Restart = "on-failure";
      RestartSec = 5;
      TimeoutStartSec = "15min";
      TimeoutStopSec = "10min";
      UMask = "0077";

      NoNewPrivileges = true;
      PrivateDevices = true;
      PrivateTmp = true;
      ProtectClock = true;
      ProtectControlGroups = true;
      ProtectHome = true;
      ProtectHostname = true;
      ProtectKernelLogs = true;
      ProtectKernelModules = true;
      ProtectKernelTunables = true;
      ProtectSystem = "strict";
      RestrictRealtime = true;
      RestrictSUIDSGID = true;
      LockPersonality = true;
    };
  };
in {
  sops.secrets = {
    authentik-key = {
      sopsFile = ../secrets/authentik.yml;
      owner = "authentik";
      group = "authentik";
      mode = "0400";
      format = "yaml";
      key = "secret_key";
    };
  };

  environment.systemPackages = [self.packages.${system}.authentik];

  environment.etc."authentik/config.yml".source = settingsFile;

  users.users.authentik = {
    isSystemUser = true;
    group = "authentik";
    home = authentikRootDir;
  };
  users.groups.authentik = {};

  systemd.services.authentik-server = mkService {
    command = "server";
    description = "Authentik IdP server daemon";
    httpAddress = "0.0.0.0";
    httpPort = 9000;
    metricsPort = 9300;
  };
  systemd.services.authentik-worker = mkService {
    command = "worker";
    description = "Authentik IdP worker";
    httpPort = 9001;
    metricsPort = 9301;
  };

  systemd.tmpfiles.rules = [
    "d ${authentikRootDir}/data 0700 authentik authentik -"
    "d ${authentikRootDir}/certs 0700 authentik authentik -"
  ];

  services.postgresql = {
    ensureDatabases = ["authentik"];
    ensureUsers = [
      {
        name = "authentik";
        ensureDBOwnership = true;
      }
    ];
    authentication = lib.mkAfter ''
      local authentik authentik peer
    '';
  };

  services.postgresqlBackup = {
    enable = true;
    location = "/locker/db-snapshots/postgres";
    databases = ["authentik"];
    compression = "none"; # Let ZFS zstd handle compression
    startAt = "*-*-* 03:15:00";
  };

  # Instead of relying on tmpfiles, which is subject to
  # global mount ordering circular dependencies, this
  # just creates the required directory explicitly before
  # starting the service.
  systemd.services.ensure-postgres-backup-directory = {
    before = ["postgresqlBackup-authentik.service"];
    requiredBy = ["postgresqlBackup-authentik.service"];

    unitConfig = {
      RequiresMountsFor = "/locker/db-snapshots";
    };

    serviceConfig = {
      Type = "oneshot";
    };

    script = ''
      install -d -o postgres -g postgres -m 0700 \
        /locker/db-snapshots/postgres
    '';
  };

  services.sanoid = {
    enable = true;
    interval = "*:0/15";

    templates.db = {
      hourly = 0;
      daily = 14;
      monthly = 3;
      autosnap = true;
      autoprune = true;
    };

    datasets = {
      "rpool/db-snapshots" = {
        useTemplate = ["db"];
        recursive = true;
      };
    };
  };

  environment.persistence."/persist" = {
    directories = [
      authentikRootDir
    ];
  };
}
