{ pkgs, ... }:

{
  home.packages = with pkgs; [
    claude-desktop
    discord
    firefox
    foot
    qalculate-gtk
    rofimoji
    spotify
    tor-browser
    zoom-us
  ];
}
