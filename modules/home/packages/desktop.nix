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
    matugen
    nerd-fonts.jetbrains-mono
    networkmanagerapplet
    papirus-folders
    papirus-icon-theme
    pavucontrol
    playerctl
    pywal
    quickshell
    slurp
    waypaper
    wl-clipboard
    wlr-randr
    wlsunset
    wtype
  ];
}
