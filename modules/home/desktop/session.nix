{ osConfig, ... }:

{
  fonts.fontconfig.enable = true;

  home.sessionVariables = {
    NIXOS_HOST = osConfig.networking.hostName;
    TERMINAL = "foot";
    TERM = "foot";
  };

  xdg.enable = true;
  xdg.mimeApps.enable = true;

  services.hyprpolkitagent.enable = true;

  systemd.user.targets.hyprland-session.Unit = {
    Description = "Sesión de Hyprland";
    BindsTo = [ "graphical-session.target" ];
    Wants = [ "graphical-session-pre.target" ];
    After = [ "graphical-session-pre.target" ];
  };
}
