{ pkgs, ... }:

pkgs.writeShellScriptBin "ssh-control" ''
  SYSTEMCTL=${pkgs.systemd}/bin/systemctl
  IP=${pkgs.iproute2}/bin/ip
  SS=${pkgs.iproute2}/bin/ss
  JQ=${pkgs.jq}/bin/jq
  WC=${pkgs.coreutils}/bin/wc

  case "''${1:-status}" in
    status)
      active=false
      "$SYSTEMCTL" is-active --quiet sshd.service && active=true
      address=$("$IP" -j -4 route get 1.1.1.1 2>/dev/null | "$JQ" -r '.[0].prefsrc // empty')
      sessions=$("$SS" -Htn state established '( sport = :22 )' | "$WC" -l)
      "$JQ" -nc --argjson active "$active" --arg address "$address" --argjson sessions "$sessions" \
        '{active: $active, address: $address, sessions: $sessions}'
      ;;
    start|stop)
      "$SYSTEMCTL" "$1" sshd.service
      ;;
    *)
      echo "Uso: ssh-control [status|start|stop]" >&2
      exit 1
      ;;
  esac
''
