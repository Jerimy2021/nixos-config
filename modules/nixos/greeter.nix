{
  config,
  lib,
  pkgs,
  ...
}:

let
  user = "jerimy";
  fullName = config.users.users.${user}.description;
  water = {
    fall-echo-tries = 0.74;
  };

  theme = ../greeter;
  state = "/var/lib/atmosfera";
  quickshell = lib.getExe pkgs.quickshell;
  hyprland = config.programs.hyprland.package;

  environment = ''
    export ATMOSFERA_USUARIO=${lib.escapeShellArg user}
    export ATMOSFERA_NOMBRE=${lib.escapeShellArg fullName}
    export ATMOSFERA_MEMORIA=${state}
    export ATMOSFERA_AHORRO=auto
  '';

  wallpapers = pkgs.writeShellApplication {
    name = "atmosfera-fondos";
    runtimeInputs = with pkgs; [
      coreutils
      findutils
      imagemagick
      jq
      matugen
      util-linux
    ];
    runtimeEnv.WATER = pkgs.writeText "atmosfera-agua.json" (builtins.toJSON water);
    text = builtins.readFile ./greeter-wallpapers.sh;
  };

  greeter = pkgs.writeShellScript "atmosfera-greeter" ''
    ${environment}
    export PATH=${
      lib.makeBinPath [
        pkgs.coreutils
        pkgs.gnugrep
        hyprland
        config.systemd.package
      ]
    }:$PATH
    export HOME=${state}/estado XDG_STATE_HOME=${state}/estado XDG_CACHE_HOME=${state}/estado
    export XCURSOR_THEME=Bibata-Modern-Ice XCURSOR_SIZE=24 XCURSOR_PATH=${pkgs.bibata-cursors}/share/icons
    export QT_QPA_PLATFORM=wayland
    export ATMOSFERA_SESION='["systemd-cat","-t","hyprland","start-hyprland"]'
    export ATMOSFERA_LANZADA="$XDG_RUNTIME_DIR/atmosfera-lanzada"
    rm -f "$ATMOSFERA_LANZADA"

    for _ in $(seq 20); do
      [ -s ${state}/fondos/catalogo.json ] && break
      sleep 0.5
    done

    Hyprland --config ${compositor} 2>&1 | systemd-cat -t atmosfera
    [ -e "$ATMOSFERA_LANZADA" ] && exit 0

    echo "La pantalla de acceso no pudo iniciar. Entra con tu usuario y contraseña."
    exec ${pkgs.greetd}/bin/agreety --cmd start-hyprland
  '';

  compositor = pkgs.writeText "atmosfera-hyprland.lua" ''
    hl.monitor({ output = "eDP-1", mode = "preferred", position = "0x0", scale = 1 })
    hl.monitor({ output = "", mode = os.getenv("EXTERNAL_DISPLAY_MODE") or "preferred", position = "auto", scale = 1 })
    hl.config({
      general = { border_size = 0, gaps_in = 0, gaps_out = 0 },
      animations = { enabled = false },
      misc = { disable_hyprland_logo = true, disable_splash_rendering = true, disable_watchdog_warning = true },
      ecosystem = { no_update_news = true, no_donation_nag = true },
      cursor = { inactive_timeout = 4 },
      input = {
        kb_layout = "${config.services.xserver.xkb.layout}",
        kb_variant = "${config.services.xserver.xkb.variant}",
        kb_options = "caps:escape",
        numlock_by_default = true,
        touchpad = { natural_scroll = true, tap_to_click = true }
      }
    })
    hl.on("hyprland.start", function()
      hl.exec_cmd("${launcher}")
    end)
  '';

  launcher = pkgs.writeShellScript "atmosfera-login" ''
    ${quickshell} -p ${theme}/login.qml && touch "$ATMOSFERA_LANZADA"
    hyprctl dispatch 'hl.dsp.exit()'
  '';

  lock = pkgs.writeShellScriptBin "atmosfera-bloqueo" ''
    ${environment}
    export ATMOSFERA_PAM=hyprlock
    [ -e /etc/pam.d/atmosfera-huella ] && export ATMOSFERA_HUELLA=atmosfera-huella
    exec 9> "$XDG_RUNTIME_DIR/atmosfera-bloqueo.lock"
    ${pkgs.util-linux}/bin/flock -n 9 || exit 0
    ${quickshell} -p ${theme}/bloqueo.qml || ${lib.getExe pkgs.hyprlock}
  '';

  preview = pkgs.writeShellScriptBin "atmosfera-prueba" ''
    ${environment}
    exec ${quickshell} -p ${theme}/prueba.qml
  '';
in
{
  services.xserver.displayManager.lightdm.enable = false;

  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${greeter}";
      user = "greeter";
    };
  };

  environment.systemPackages = [
    lock
    preview
  ];

  systemd.tmpfiles.rules = [
    "d ${state} 0755 root root -"
    "d ${state}/estado 0755 greeter greeter -"
    "d ${state}/fondos 0755 ${user} users -"
  ];

  systemd.services.atmosfera-fondos = {
    description = "Prepara los fondos de la pantalla de acceso";
    wantedBy = [ "multi-user.target" ];
    after = [
      "local-fs.target"
      "systemd-tmpfiles-setup.service"
    ];
    serviceConfig = {
      Type = "oneshot";
      User = user;
      Nice = 10;
      ExecStart = lib.getExe wallpapers;
    };
  };

  systemd.paths.atmosfera-fondos = {
    description = "Vigila la carpeta de fondos";
    wantedBy = [ "multi-user.target" ];
    pathConfig.PathChanged = "${config.users.users.${user}.home}/Pictures/Wallpapers";
  };
}
