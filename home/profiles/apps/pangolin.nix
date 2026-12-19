{pkgs, ...}: {
  home.packages = [
    pkgs.pangolin-cli
  ];

  persistence = {
    directories = [
      ".config/pangolin"
    ];
  };
}
