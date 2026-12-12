{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.services.authentik;

  package = pkgs.authentik;

  yamlFormat = pkgs.formats.yaml {};

  authentikRootDir = "/var/lib/authentik";

  defaultSettings = {
    postgresql = {
      host = "/run/postgresql";
      port = config.services.postgresql.settings.port;
      name = "authentik";
      user = "authentik";
      password = "";
      sslmode = "disable";
    };

    storage = {
      backend = "file";
      file = {
        path = "${authentikRootDir}/data";
      };
    };

    cert_discovery_dir = "${authentikRootDir}/certs";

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

  settingsFile = yamlFormat.generate "authentik-config.yml" cfg.settings;
in {
  options.services.authentik = {
    enable = lib.mkEnableOption "authentik IdP daemon";

    package = lib.mkPackageOption pkgs "authentik" {};

    settings = lib.mkOption {
      inherit (yamlFormat) type;
      description = "authentik settings, configured as YAML";
      default = {};
      apply = lib.recursiveUpdate defaultSettings;
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [package];

    environment.etc."authentik/config.yml".source = settingsFile;

    users.users.authentik = {
      isSystemUser = true;
      group = "authentik";
      home = authentikRootDir;
    };
    users.groups.authentik = {};

    systemd.services.authentik = {
      description = "authentik IdP daemon";
      wantedBy = ["multiuser.target"];
      after = ["network-online.target" "postgresql.service"];
      requires = ["network-online.target" "postgresql.service"];
      restartTriggers = [settingsFile];

      environment = {
        HOME = authentikRootDir;
        SSL_CERT_FILE = config.security.pki.caBundle;
        REQUESTS_CA_BUNDLE = config.security.pki.caBundle;
      };

      preStart = ''
        ${config.services.postgresql.package}/bin/pg_isready -h /run/postgresql -d authentik -U authentik
      '';

      serviceConfig = {
        Type = "simple";
        User = "authentik";
        Group = "authentik";
        WorkingDirectory = authentikRootDir;
        StateDirectory = "authentik";
        StateDirectoryMode = "0750";
        ExecStart = "${lib.getExe package} allinone";
        Restart = "on-failure";
        RestartSec = 5;
        TimeoutStartSec = "15min";
        TimeoutStopSec = "10min";
        UMask = "0077";

        AmbientCapabilities = ["CAP_NET_BIND_SERVICE"];
        CapabilityBoundingSet = ["CAP_NET_BIND_SERVICE"];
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

    systemd.tmpfiles.rules = [
      "d ${authentikRootDir}/data 0700 authentik authentik -"
      "d ${authentikRootDir}/certs 0700 authentik authentik -"
    ];

    services.postgresql = {
      enable = true;
      package = pkgs.postgresql_18;
      settings = {
        # By default, only allow connections on a Unix socket.
        # When enabling single-instance Postgres on a server,
        # it is usually more ergonomic to use peer authentication
        # based on Unix permissions if accessing with a particular
        # systemd service anyway; when other services use this kind
        # of Postgres in their configs, they can be generalized.
        listen_addresses = lib.mkForce "";
        password_encryption = "scram-sha-256";
      };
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

    environment.persistence."/persist" = {
      directories = [
        authentikRootDir
        "/var/lib/postgres"
      ];
    };
  };
}
