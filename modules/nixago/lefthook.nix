{pkgs, ...}: let
  treefmt = "${pkgs.treefmt}/bin/treefmt";

  lefthookConfig = {
    colors = {
      cyan = "#4D5566";
      gray = "#888888";
      green = "#9E4244";
      red = "#6d0011";
      yellow = "#A26B35";
    };
    output = [
      "empty_summary"
      "failure"
      "execution_info"
      "skips"
    ];

    pre-commit = {
      jobs = [
        {
          name = "treefmt";
          tags = ["format"];
          run = "${treefmt} {staged_files}";
          env = {
            # This is an odd workaround for very slow commits.
            TERM = "tmux";
          };
          stage_fixed = true;
        }
        {
          name = "check";
          group = {
            parallel = true;
            jobs = [
              {
                name = "statix";
                tags = ["check"];
                glob = "*.nix";
                exclude = "**/generated.nix";
                # statix only supports single files; cringe
                run = "echo {staged_files} | xargs -n1 ${pkgs.statix}/bin/statix check";
              }
              {
                name = "deadnix";
                tags = ["check"];
                glob = "*.nix";
                exclude = "**/generated.nix";
                run = "${pkgs.deadnix}/bin/deadnix -f {staged_files}";
              }
              {
                name = "editorconfig-checker";
                tags = ["check"];
                run = "${pkgs.editorconfig-checker}/bin/editorconfig-checker -disable-charset";
              }
            ];
          };
        }
      ];
    };
  };
in {
  data = lefthookConfig;
  output = "lefthook.yml";
  format = "yaml";
}
