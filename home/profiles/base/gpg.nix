{
  pkgs,
  lib,
  ...
}: let
  gnupg = pkgs.gnupg_25_experimental;

  inherit (pkgs.stdenv.hostPlatform) isLinux;
in
  lib.mkMerge [
    {
      programs.gpg = {
        enable = true;
        package = gnupg;
        settings = {
          trust-model = "tofu+pgp";
        };
        mutableKeys = false;
        mutableTrust = false;
      };

      services.gpg-agent = {
        enable = true;
        pinentry.package = pkgs.pinentry-curses;
        defaultCacheTtl = 60 * 30;
        enableSshSupport = true;

        # HM's shell hooks run bare `gpg-connect-agent updatestartuptty` with no
        # timeout; a wedged agent hangs every new interactive shell.
        enableBashIntegration = false;
        enableFishIntegration = false;
        enableNushellIntegration = false;
        enableZshIntegration = false;
      };

      programs.zsh.initContent = ''
        export GPG_TTY=''${TTY:-$(tty)}
      '';
    }
    (lib.mkIf isLinux {
      systemd.user.services.gpg-agent = {
        Unit = {
          RefuseManualStart = lib.mkForce false;
          Requires = lib.mkForce [];
        };
        Service = {
          Type = lib.mkForce "forking";
          ExecStart = lib.mkForce "${lib.getExe' gnupg "gpg-agent"} --verbose --daemon";
          ExecStop = lib.mkForce "${lib.getExe' gnupg "gpgconf"} --kill gpg-agent";
          Restart = "always";
        };
        Install = {
          WantedBy = ["default.target"];
        };
      };

      systemd.user.sockets = {
        gpg-agent.Install.WantedBy = lib.mkForce [];
        gpg-agent-ssh.Install.WantedBy = lib.mkForce [];
      };

      persistence = {
        directories = [".gnupg"];
      };
    })
  ]
