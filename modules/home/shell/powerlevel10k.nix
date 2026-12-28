{ lib, pkgs, ... }:

{
  programs.zsh = {
    initContent = lib.mkOrder 999 ''
      source ~/.p10k.zsh
      typeset -g -a POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS
      POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS+=(aws gcloud)
    '';

    plugins = [
      {
        name = "powerlevel10k";
        src = pkgs.zsh-powerlevel10k;
        file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
      }
    ];
  };
}
