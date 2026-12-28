{ config, lib, ... }:

let
  cfg = config.remoteAccess;
in
{
  options.remoteAccess.startOnBoot = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Enciende SSH al arrancar. Si es false, se enciende desde el panel.";
  };

  config = {
    services.openssh = {
      enable = true;
      ports = [ 22 ];
      openFirewall = true;
      settings = {
        PasswordAuthentication = true;
        PermitRootLogin = "no";
        AllowUsers = [ "jerimy" ];
      };
    };

    systemd.services.sshd.wantedBy = lib.mkIf (!cfg.startOnBoot) (lib.mkForce [ ]);

    security.polkit.extraConfig = ''
      polkit.addRule(function(action, subject) {
        var verb = action.lookup("verb");
        if (action.id == "org.freedesktop.systemd1.manage-units"
            && action.lookup("unit") == "sshd.service"
            && (verb == "start" || verb == "stop")
            && subject.user == "jerimy" && subject.local && subject.active) {
          return polkit.Result.YES;
        }
      });
    '';
  };
}
