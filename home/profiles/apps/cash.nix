{
  config,
  pkgs,
  lib,
  ...
}: let
  inherit (pkgs.stdenv.hostPlatform) isLinux isDarwin;

  alphavantageAPIKey = config.sops.secrets.alphavantage-api-key or null;

  gnucash-wrapped =
    if alphavantageAPIKey != null
    then
      pkgs.symlinkJoin {
        name = "gnucash";

        paths = [pkgs.gnucash];

        nativeBuildInputs = [pkgs.makeWrapper];

        postBuild = let
          exportSecrets = ''
            export ALPHAVANTAGE_API_KEY="$(cat ${alphavantageAPIKey.path})"
          '';
        in ''
          wrapProgram "$out/bin/gnucash" \
            --run ${pkgs.lib.escapeShellArg exportSecrets}
          wrapProgram "$out/bin/gnucash-cli" \
            --run ${pkgs.lib.escapeShellArg exportSecrets}
        '';
      }
    else pkgs.gnucash;
in
  lib.mkMerge [
    (lib.mkIf isLinux {
      home.packages = [
        gnucash-wrapped
      ];

      gtk.gtk3.extraCss = ''
        gnc-id-sheet-list {
          background-color: @theme_bg_color;
        }
      '';

      dconf.settings = {
        "org/GnuCash/dialogs/new-user" = {
          first-startup = false;
        };

        "org/gnucash/GnuCash/general/register" = {
          use-gnucash-color-theme = false;
        };
      };

      persistence = {
        directories = [
          ".config/gnucash"
          ".local/share/gnucash"
        ];
      };
    })
    (lib.mkIf isDarwin {
      homebrew.casks = [
        "gnucash"
      ];
    })
  ]
