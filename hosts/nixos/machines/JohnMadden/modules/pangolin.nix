{
  config,
  lib,
  pkgs,
  ...
}: let
  baseDomain = "snare.dev";
  dashboardDomain = "pangolin.${baseDomain}";

  traefikAcmeDir = "/var/lib/traefik";
  traefikAcmeFile = "${traefikAcmeDir}/acme.json";

  inherit (config.services.pangolin) dataDir;
  pangolinAcmeDir = "${dataDir}/config/letsencrypt";
  pangolinAcmeFile = "${pangolinAcmeDir}/acme.json";
in {
  sops.secrets = {
    pangolin-env = {
      sopsFile = ../secrets/pangolin.env;
      format = "dotenv";
      mode = "0400";
      owner = "pangolin";
      group = "fossorial";
    };
    traefik-env = {
      sopsFile = ../secrets/traefik.env;
      format = "dotenv";
      mode = "0400";
      owner = "traefik";
      group = "fossorial";
    };
  };

  services.pangolin = {
    enable = true;

    inherit baseDomain dashboardDomain;
    openFirewall = true;

    dnsProvider = "porkbun";
    letsEncryptEmail = "varun@snare.dev";
    environmentFile = config.sops.secrets.pangolin-env.path;

    settings = {
      # TODO; switch to postgres
      app = {
        dashboard_url = "https://${dashboardDomain}";
      };

      domains = lib.mkForce {
        domain1 = {
          base_domain = baseDomain;
          prefer_wildcard_cert = false;
        };
        domain2 = {
          base_domain = "int.${baseDomain}";
          prefer_wildcard_cert = true;
        };
      };

      server = {
        external_port = 3000;
        internal_port = 3001;
        next_port = 3002;
        integration_port = 3003;
        internal_hostname = "localhost";
      };

      flags = {
        disable_signup_without_invite = true;
        enable_integration_api = false;
        disable_enterprise_features = true;
        allow_raw_resources = true;
        enable_acme_cert_sync = true;
      };

      email = {
        smtp_host = "fastmail.com";
        smtp_port = 587;
        no_reply = "pangolin@snare.dev";
      };

      gerbil = {
        base_endpoint = dashboardDomain;
        subnet_group = "10.250.0.0/20";
        block_size = 24;
        site_block_size = 30;
      };

      orgs = {
        subnet_group = "10.251.0.0/20";
        block_size = 24;
        utility_subnet_group = "10.252.0.0/20";
      };

      traefik = {
        prefer_wildcard_cert = true;
      };

      acme = {
        # Gets synced from Traefik via a oneshot service
        acme_json_path = "${pangolinAcmeFile}";
      };
    };
  };

  systemd.tmpfiles.settings = {
    "10-fossorial-paths" = lib.mkForce {
      "${dataDir}".d = {
        user = "pangolin";
        group = "fossorial";
        mode = "0770";
      };
      "${dataDir}/config".d = {
        user = "pangolin";
        group = "fossorial";
        mode = "0770";
      };
      "${pangolinAcmeDir}".d = {
        user = "pangolin";
        group = "fossorial";
        mode = "0770";
      };

      # Keeping this directory separate from the pangolin config
      # dir in order to avoid tmpfiles creation warnings about
      # bad permission inheritance
      "${traefikAcmeDir}".d = {
        user = "traefik";
        group = "fossorial";
        mode = "0750";
      };
    };
  };

  services.traefik = {
    environmentFiles = [
      config.sops.secrets.traefik-env.path
    ];
    staticConfigOptions = {
      certificatesResolvers.letsencrypt.acme =
        lib.mkForce
        {
          dnsChallenge.provider = config.services.pangolin.dnsProvider;
          email = config.services.pangolin.letsEncryptEmail;
          storage = "/var/lib/traefik/acme.json";
          caServer = "https://acme-v02.api.letsencrypt.org/directory";
        };
    };
    dynamicConfigOptions = {
      http.routers = lib.mkForce {
        main-app-router-redirect = {
          rule = "Host(`${dashboardDomain}`)";
          service = "next-service";
          entryPoints = ["web"];
          middlewares = ["redirect-to-https"];
        };
        next-router = {
          rule = "Host(`${dashboardDomain}`) && !PathPrefix(`/api/v1`)";
          service = "next-service";
          entryPoints = ["websecure"];
          tls = {
            certResolver = "letsencrypt";
          };
        };
        api-router = {
          rule = "Host(`${dashboardDomain}`) && PathPrefix(`/api/v1`)";
          service = "api-service";
          entryPoints = ["websecure"];
          tls.certResolver = "letsencrypt";
        };
        ws-router = {
          rule = "Host(`${dashboardDomain}`)";
          service = "api-service";
          entryPoints = ["websecure"];
          tls.certResolver = "letsencrypt";
        };
      };
    };
  };

  systemd.paths.acme-json-sync = {
    description = "Watch Traefik acme.json directory for updates";
    wantedBy = ["multi-user.target"];
    pathConfig = {
      PathChanged = traefikAcmeDir;
      Unit = "acme-json-sync.service";
    };
  };

  systemd.services.acme-json-sync = let
    syncScript = pkgs.writeShellScript "sync-acme-json" ''
      if [ -f "${traefikAcmeFile}" ]; then
        ${pkgs.coreutils}/bin/install \
          -D \
          -m 0600 \
          -o pangolin \
          -g fossorial \
          "${traefikAcmeFile}" "${pangolinAcmeFile}"
      fi
    '';
  in {
    description = "Copy Traefik acme.json to pangolin user-readable dir";
    wantedBy = ["multi-user.target"];
    after = ["local-fs.target"];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${syncScript}";
    };
  };
}
