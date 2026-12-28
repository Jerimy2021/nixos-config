{ pkgs, ... }:

{
  home.packages = with pkgs; [
    awww
    blueman
    brightnessctl
    cliphist
    font-awesome
    gnome-themes-extra
    grim
    grimblast
    hypridle
    hyprlock
    hyprpicker
    hyprshade
    imv
    libnotify
    libqalculate
    matugen
    nerd-fonts.jetbrains-mono
    networkmanagerapplet
    papirus-icon-theme
    pavucontrol
    playerctl
    quickshell
    slurp
    waypaper
    wl-clipboard
    wlr-randr
    wlsunset
    wtype
  ];
}
