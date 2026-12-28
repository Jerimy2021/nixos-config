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
}
