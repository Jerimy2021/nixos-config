{ pkgs, ... }:

let
  shellConfig = {
    border = {
      thickness = 10;
      rounding = 25;
    };
    bar = {
      width = 48;
      entries = [
        "Logo"
        "Workspaces"
        "Clock"
        "Tray"
        "StatusIcons"
        "Power"
      ];
    };
    popouts = {
      rounding = 22;
    };
    moduleGap = 10;
    modules = {
      activeWindow = true;
      tray = true;
      cloud = true;
      ssh = true;
      polkit = true;
      agenda = true;
    };
    polkit = {
      width = 380;
      dim = 0.45;
    };
    notifications = {
      width = 390;
      toastWidth = 360;
      toastTimeout = 6000;
      handle = true;
    };
    launcher = {
      width = 600;
      rows = 6;
    };
    agenda = {
      width = 520;
      rows = 5;
      refresh = 10;
      reminder = 10;
    };
    weather = {
      auto = true;
      place = "Lima";
      latitude = -12.05;
      longitude = -77.04;
    };
    nightLight = {
      from = 19;
      to = 9;
      temperature = 4000;
    };
  };

  emojis = pkgs.callPackage ./emojis.nix { };

  quickshellModule = pkgs.runCommand "quickshell-module" { } ''
    mkdir -p $out
    cp -r ${../../quickshell}/. $out/
    chmod -R u+w $out
    mkdir -p $out/config
    cp ${pkgs.writeText "shell-config.json" (builtins.toJSON shellConfig)} $out/config/shell-config.json
    cp ${emojis} $out/config/emojis.json
  '';
in
{
  xdg.configFile."quickshell".source = quickshellModule;
}
