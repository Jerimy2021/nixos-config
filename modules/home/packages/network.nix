{ pkgs, ... }:

{
  home.packages = with pkgs; [
    aircrack-ng
    protonvpn-gui
    termshark
    wireguard-tools
  ];
}
