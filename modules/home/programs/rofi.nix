{ pkgs, ... }:

{
  programs.rofi = {
    enable = true;
    package = pkgs.rofi;
    plugins = with pkgs; [ rofi-calc ];
  };

  xdg.configFile = {
    "rofi/rofi-border.rasi".source = ../../rofi/rofi-border.rasi;
    "rofi/glass-window.rasi".source = ../../rofi/glass-window.rasi;
    "rofi/cheatsheet.rasi".source = ../../rofi/cheatsheet.rasi;
    "rofi/projects.rasi".source = ../../rofi/projects.rasi;
  };
}
