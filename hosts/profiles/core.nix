{
  pkgs,
  lib,
  ...
}: let
  inherit (pkgs.stdenv.hostPlatform) isLinux;
in {
  programs.zsh.enable = true;

  environment = {
    systemPackages = with pkgs;
      [
        bat
        bc
        binutils
        bottom
        coreutils
        curl
        dnsutils
        dosfstools
        fd
        git
        jq
        lsd
        lsof
        moreutils
        ncdu
        neovim
        nmap
        ripgrep
        tokei
        tree
        zoxide
      ]
      ++ (lib.optionals isLinux [
        file
        gptfdisk
        iputils
        man-pages
        man-pages-posix
        procs
        usbutils
        util-linux
      ]);

    variables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };
  };
}
