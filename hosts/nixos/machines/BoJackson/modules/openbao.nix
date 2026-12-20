{
  config,
  lib,
  ...
}: {
  services.openbao = {
    enable = true;
    settings = {
      ui = false;

      listener.default = {
        type = "tcp";
        address = "127.0.0.1:8200";
        # Ingress/TLS is controlled through Pangolin.
        tls_disable = true;
      };

      api_addr = "https://secrets.int.snare.dev";
      cluster_addr = "https://127.0.0.1:8201";

      storage.raft = {
        path = "/var/lib/openbao";
        node_id = config.networking.hostName;
      };

      seal = {
        static = {
          current_key_id = "a386870d-270b-460e-afe2-0b2b64b7a823";
          current_key = "file:///run/secrets/openbao-seal-key";
        };
      };
    };
  };

  # Yes, I'm aware of the implications around this,
  # lmao. Break into my system, you won't. Or maybe
  # you will. Have fun if you try :}
  sops.secrets.openbao-seal-key = {
    sopsFile = ../secrets/openbao-seal-key;
    format = "binary";
    owner = "root";
    group = "openbao";
    mode = "0440";
  };

  users.users.openbao = {
    isSystemUser = true;
    group = "openbao";
  };
  users.groups.openbao = {};

  systemd.services.openbao = {
    unitConfig = {
      RequiresMountsFor = "/var/lib/openbao";
    };

    serviceConfig = {
      DynamicUser = lib.mkForce false;
      User = "openbao";
      Group = "openbao";
    };
  };

  services.sanoid = {
    templates.openbao = {
      frequently = 4;
      hourly = 48;
      daily = 30;
      monthly = 6;
      yearly = 0;
      autosnap = true;
      autoprune = true;
    };

    datasets = {
      "rpool/openbao" = {
        useTemplate = ["openbao"];
      };
    };
  };
}
