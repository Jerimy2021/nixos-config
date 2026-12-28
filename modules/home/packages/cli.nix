{ pkgs, ... }:

{
  home.packages = with pkgs; [
    bat
    bc
    btop
    curl
    eza
    fastfetch
    fd
    findutils
    fzf
    glib
    gnutar
    imagemagick
    jq
    psmisc
    ripgrep
    rsync
    tldr
    unzip
    vivid
    wget
    zoxide
  ];
}
