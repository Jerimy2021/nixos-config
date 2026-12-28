{
  config,
  lib,
  pkgs,
  ...
}:

let
  battery-notify = import ./battery-notify.nix { inherit pkgs; };
in
{
  options.display.panelMode = lib.mkOption {
    type = lib.types.str;
    example = "1920x1080@60";
    description = "Modo de la pantalla integrada (eDP-1) que usa hdmi-control.";
  };

  config = {
    home.packages = [
      battery-notify
      (import ./agenda-control.nix { inherit pkgs; })
      (import ./app-toggle.nix { inherit pkgs; })
      (import ./hdmi-control.nix {
        inherit pkgs;
        inherit (config.display) panelMode;
      })
      (import ./hypr-gamemode.nix { inherit pkgs; })
      (import ./nixfm-fileops.nix { inherit pkgs; })
      (import ./nm-applet-ctl.nix { inherit pkgs; })
      (import ./prompt-palette.nix { inherit pkgs; })
      (import ./sidepad-toggle.nix { inherit pkgs; })
      (import ./ssh-control.nix { inherit pkgs; })
      (import ./system-stats.nix { inherit pkgs; })
      (import ./workspace-wallpaper.nix { inherit pkgs; })
    ];

    systemd.user.services.battery-notify = {
      Unit = {
        Description = "Notificación de batería baja";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Service = {
        ExecStart = "${battery-notify}/bin/battery-notify";
        Restart = "on-failure";
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };
}
