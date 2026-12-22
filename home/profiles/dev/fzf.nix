{
  config,
  pkgs,
  lib,
  ...
}: let
  c = config.colorscheme.palette;
in {
  programs.fzf = {
    enable = true;
    defaultOptions = [
      "--height 69%"
      "--border"
    ];
    # Configured below manually instead with
    # fully custom/minimal keybinds.
    enableZshIntegration = false;
    defaultCommand = "fd --type f";
    fileWidget.command = "fd --type f";
    colors = {
      fg = "#${c.dark-pink}";
      bg = "#${c.bg}";
      hl = "#${c.dark-red}";
      "fg+" = "#${c.pink}";
      "bg+" = "#${c.dark-purple}";
      gutter = "#${c.dark-purple}";
      "hl+" = "#${c.red}";
      info = "#${c.magenta}";
      border = "#${c.dark-purple}";
      prompt = "#${c.fg-secondary}";
      pointer = "#${c.dark-red}";
      marker = "#${c.dark-red}";
      spinner = "#${c.gray}";
      header = "#${c.gray}";
    };
  };

  programs.zsh.initContent = lib.mkAfter ''
    source <(${pkgs.fzf}/bin/fzf --zsh)

    # `fzf` widget to insert directory path onto the command line
    # just like the file picker does.
    fzf-dir-widget() {
      LBUFFER="''${LBUFFER}$(FZF_CTRL_T_COMMAND='fd --type d' __fzf_select)"
      local ret=$?
      zle reset-prompt
      return $ret
    }
    zle -N fzf-dir-widget

    for m in emacs vicmd viins; do
      bindkey -M $m -r '\ec'
      bindkey -M $m '^T' fzf-file-widget
      bindkey -M $m '^F' fzf-dir-widget
    done
  '';
}
