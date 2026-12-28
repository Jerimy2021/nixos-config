{ pkgs, ... }:

pkgs.writeShellScriptBin "nm-applet-ctl" ''
  PGREP=${pkgs.procps}/bin/pgrep
  KILLALL=${pkgs.psmisc}/bin/killall
  NMAPPLET=${pkgs.networkmanagerapplet}/bin/nm-applet

  case "$1" in
    stop)
      "$KILLALL" nm-applet
      ;;
    toggle)
      if "$PGREP" -x "nm-applet" >/dev/null; then
        "$KILLALL" nm-applet
      else
        "$NMAPPLET" --indicator &
      fi
      ;;
    *)
      "$NMAPPLET" --indicator &
      ;;
  esac
''
