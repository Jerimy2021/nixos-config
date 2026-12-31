{
  config,
  pkgs,
  ...
}:

let
  driver = pkgs.callPackage ../fingerprint/python-validity.nix { };

  daemon = pkgs.open-fprintd.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      install -Dm644 ${../fingerprint/open-fprintd.conf} \
        $out/share/dbus-1/system.d/net.reactivated.Fprint.conf
    '';
  });

  clients = pkgs.runCommand "fprintd-clientes" { } ''
    mkdir -p $out/bin
    for orden in enroll list verify delete; do
      ln -s ${pkgs.fprintd}/bin/fprintd-$orden $out/bin/
    done
  '';

  reset = pkgs.writeShellScriptBin "huella-reinicia" ''
    [ "$(id -u)" -eq 0 ] || { echo "Ejecuta: sudo huella-reinicia" >&2; exit 1; }
    systemctl stop python-validity.service
    sleep 3
    cd /var/lib/python-validity
    ${driver}/share/python-validity/playground/factory-reset.py
    estado=$?
    sleep 3
    systemctl reset-failed python-validity.service
    systemctl start python-validity.service
    exit $estado
  '';
in
{
  services.dbus.packages = [
    daemon
    driver
  ];

  environment.systemPackages = [
    clients
    reset
  ];

  systemd.services = {
    open-fprintd = {
      description = "Servicio de huella digital";
      serviceConfig = {
        Type = "dbus";
        BusName = "net.reactivated.Fprint";
        ExecStart = "${daemon}/lib/open-fprintd/open-fprintd";
      };
    };

    python-validity = {
      description = "Controlador del lector de huella";
      wantedBy = [ "multi-user.target" ];
      wants = [ "open-fprintd.service" ];
      after = [ "open-fprintd.service" ];
      startLimitIntervalSec = 300;
      startLimitBurst = 8;
      serviceConfig = {
        ExecStart = "${driver}/lib/python-validity/dbus-service";
        StateDirectory = "python-validity";
        StateDirectoryMode = "0700";
        WorkingDirectory = "/var/lib/python-validity";
        Restart = "always";
        RestartSec = 3;
      };
    };

    python-validity-resume = {
      description = "Despierta el lector de huella al volver de la suspensión";
      wantedBy = [
        "suspend.target"
        "hibernate.target"
        "hybrid-sleep.target"
        "suspend-then-hibernate.target"
      ];
      after = [
        "suspend.target"
        "hibernate.target"
        "hybrid-sleep.target"
        "suspend-then-hibernate.target"
      ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${config.systemd.package}/bin/systemctl --no-block restart python-validity.service";
      };
    };
  };

  security.pam.services = {
    sudo = {
      fprintAuth = true;
      rules.auth.fprintd.settings = {
        max-tries = 2;
        timeout = 10;
      };
    };

    atmosfera-huella.text = ''
      auth required ${pkgs.fprintd}/lib/security/pam_fprintd.so max-tries=1 timeout=20
      account required pam_deny.so
      password required pam_deny.so
      session required pam_deny.so
    '';
  };
}
