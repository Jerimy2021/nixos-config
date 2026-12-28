{ pkgs, ... }:

{
  boot = {
    loader = {
      systemd-boot.enable = true;
      systemd-boot.configurationLimit = 5;
      efi.canTouchEfiVariables = true;
    };

    plymouth = {
      enable = true;
      theme = "copo";
      themePackages = [ (pkgs.callPackage ./plymouth-theme.nix { }) ];
    };

    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "systemd.show_status=auto"
      "udev.log_level=3"
    ];
    initrd = {
      verbose = false;
      kernelModules = [ "i915" ];
    };
  };
}
