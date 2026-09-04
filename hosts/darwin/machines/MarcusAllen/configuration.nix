{
  users.users.varun = {
    home = "/Users/varun";
    uid = 501;
    isHidden = false;
  };

  security.pam.services.sudo_local.touchIdAuth = true;

  nix.enable = false;

  determinateNix = {
    enable = true;
    customSettings = {
      allowed-users = ["*"];
      trusted-users = ["root" "@admin"];
      max-jobs = "auto";
      cores = 0;
      auto-optimise-store = false;
      extra-trusted-substituters = [
        "https://nix-community.cachix.org"
      ];
      extra-trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
    };
    nixosVmBasedLinuxBuilder = {
      enable = true;
    };
  };

  networking.hostName = "MarcusAllen";

  system.stateVersion = 6;
}
