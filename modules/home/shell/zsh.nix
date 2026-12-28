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
      '')
    ];
  };
}
