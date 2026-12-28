{ pkgs, ... }:

{
  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
    gtk3.extraConfig.gtk-application-prefer-dark-theme = 1;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = 1;
  };

  home.pointerCursor = {
    gtk.enable = true;
    name = "Bibata-Modern-Ice";
    package = pkgs.bibata-cursors;
    size = 24;
  };

  xdg.configFile = {
    "gtk-3.0/gtk.css".source = ../../gtk/gtk.css;
    "gtk-global/base.css".source = ../../gtk-global/base.css;
  };

  dconf.settings."org/gnome/desktop/wm/preferences".button-layout = "close,minimize,maximize:";
}
