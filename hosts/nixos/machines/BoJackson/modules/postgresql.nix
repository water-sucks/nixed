{
  config,
  pkgs,
  lib,
  ...
}: let
  tfstate-password-file = config.sops.secrets.tfstate-user-password.path;
in {
  sops.secrets = {
    tfstate-user-password = {
      sopsFile = ../secrets/postgresql.yml;
      format = "yaml";
      key = "tfstate_password";
      owner = "postgres";
      group = "postgres";
    };
  };

  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_18;
    settings = {
      listen_addresses = lib.mkForce "*";
      password_encryption = "scram-sha-256";
      port = 5432;
    };
    ensureDatabases = [
      "tfstate"
    ];
    ensureUsers = [
      {
        name = "tfstate";
        ensureDBOwnership = true;
      }
    ];
    authentication = ''
      host tfstate tfstate 100.64.0.0/10 scram-sha-256
    '';
  };

  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [
    5432
  ];

  systemd.services.postgresql.postStart = lib.mkAfter ''
    psql -U postgres -tA <<EOF
      DO \$\$
      DECLARE
        password TEXT;
      BEGIN
        password := pg_read_file('${tfstate-password-file}');
        EXECUTE 'ALTER ROLE "tfstate" WITH PASSWORD ' || quote_literal(password);
      END \$\$;
    EOF
  '';

  environment.persistence."/persist" = {
    directories = [
      "/var/lib/postgres"
    ];
  };
}
