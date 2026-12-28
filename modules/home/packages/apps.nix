{ pkgs, ... }:

{
  home.packages = with pkgs; [
    claude-desktop
    discord
    firefox
    foot
    prismlauncher
    qalculate-gtk
    rofimoji
    spotify
    tor-browser
    zoom-us
  ];
}
