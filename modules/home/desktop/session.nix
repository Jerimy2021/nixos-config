{
  fonts.fontconfig.enable = true;

  home.sessionVariables = {
    TERMINAL = "foot";
    TERM = "foot";
  };

  xdg.enable = true;
  xdg.mimeApps.enable = true;

  systemd.user.targets.hyprland-session.Unit = {
    Description = "Sesión de Hyprland";
    BindsTo = [ "graphical-session.target" ];
    Wants = [ "graphical-session-pre.target" ];
    After = [ "graphical-session-pre.target" ];
  };
}
