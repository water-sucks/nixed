{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (pkgs.stdenv.hostPlatform) isLinux isDarwin;
in {
  imports =
    [
      ../../home/profiles/apps
      ../../home/profiles/base
      ../../home/profiles/dev

      ./mail.nix
    ]
    ++ lib.optionals isLinux [../../home/profiles/graphical];

  programs.git.settings = {
    user.email = "varun@snare.dev";
    user.name = "Varun Narravula";
    signing = {
      key = "A1F17E43F6747FC0";
      signByDefault = true;
    };
  };

  programs.ssh = {
    githubAccounts = {
      "water-sucks" = {email = "varun@snare.dev";};
    };
    sourcehutAccounts = {
      "watersucks" = {email = "varun@snare.dev";};
    };
  };

  home.sessionVariables = lib.mkMerge [
    (lib.mkIf isLinux {
      NIXOS_CONFIG = "$HOME/.nixed";
    })
    (lib.mkIf isDarwin {
      NIX_DARWIN_CONFIG = "$HOME/.nixed";
    })
  ];

  programs.gpg.publicKeys = [
    {
      source = ./keys/pgp.asc;
      trust = 5;
    }
  ];

  services.gpg-agent.sshKeys = [
    "EDEE7D7D0E2436342DFE26852163F745DFBA7D28"
  ];

  sops = let
    secretBlock = sopsFile: secretName: {
      inherit sopsFile;
      format = "yaml";
      key = secretName;
    };

    atuinSecretBlock = secretBlock ./secrets/atuin.yml;
  in {
    # This may be overridden due to impermanence.
    age.keyFile = lib.mkDefault "${config.home.homeDirectory}/.sops_key";
    secrets = {
      atuin-username = atuinSecretBlock "username";
      atuin-password = atuinSecretBlock "password";
      atuin-enc-key = atuinSecretBlock "encryption_key";

      alphavantage-api-key = secretBlock ./secrets/cash.yml "alphavantage-api-key";
    };
  };

  openrgb.profile = lib.mkIf isLinux "darkrose";

  persistence.directories = let
    dir = d: {
      directory = d;
      hideMount = false;
    };
  in
    lib.mkIf isLinux (map dir [
      ".nixed"
      "Code"
      "Documents"
      "Downloads"
      "Music"
      "Pictures"
      "Videos"
      "VMs"
    ]);
}
