{ lib, osConfig, ... }:

{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      ls = "eza --icons";
      ll = "eza -l --icons";
      la = "eza -la --icons --group-directories-first";
      cat = "bat";
      cd = "z";
      nix-rebuild-fast = "sudo nixos-rebuild switch --flake ~/system/nixos/#${osConfig.networking.hostName}";
    };

    initContent = lib.mkMerge [
      (lib.mkOrder 100 ''
        if [[ "$(tty)" == /dev/tty[0-9]* ]]; then
          fastfetch
          exec bash
        fi
      '')

      (lib.mkOrder 1000 ''
        [ -f "$HOME/.cache/quickshell/cloud-context.sh" ] && source "$HOME/.cache/quickshell/cloud-context.sh"

        eval "$(zoxide init zsh)"

        export LS_COLORS="$(vivid generate lava)"
        export EZA_COLORS="$(vivid generate lava)"

        typeset -A ZSH_HIGHLIGHT_STYLES
        ZSH_HIGHLIGHT_STYLES[command]='fg=cyan,bold'
        ZSH_HIGHLIGHT_STYLES[alias]='fg=magenta,bold'
        ZSH_HIGHLIGHT_STYLES[builtin]='fg=cyan,bold'
        ZSH_HIGHLIGHT_STYLES[function]='fg=blue,bold'

        if [[ $TERM != dumb && $TERM != linux ]]; then
          title_folder() { printf '\e]0;%s\a' "''${(%):-%~}" }
          title_command() {
            setopt local_options extended_glob
            local name="''${1[(wr)^(*=*|sudo|-*)]:t}"
            printf '\e]0;%s · %s\a' "''${(V)name%;}" "''${(%):-%1~}"
          }
          autoload -Uz add-zsh-hook
          add-zsh-hook precmd title_folder
          add-zsh-hook preexec title_command
        fi
      '')
    ];
  };
}
