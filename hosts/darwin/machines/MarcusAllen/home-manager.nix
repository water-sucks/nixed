let
  gpgModule = {lib, ...}: {
    programs.gpg = {
      mutableKeys = lib.mkForce true;
      mutableTrust = lib.mkForce true;
    };
  };

  kittyModule = {
    programs.kitty = {
      font.size = 13;
    };
  };

  wallpaperModule = {
    services.darwin-wallpaper.file = ../../../../assets/moonscape.jpg;
  };
in {
  home-manager.sharedModules = [
    gpgModule
    kittyModule
    wallpaperModule
  ];

  home-manager.users.varun = {
    profiles.messaging.slack.enable = false;
  };
}
