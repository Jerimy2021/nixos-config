{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos
    ../../modules/nixos/fingerprint.nix
  ];

  networking.hostName = "thinkpad-p51";

  hardware.nvidia = {
    branch = "legacy_580";
    powerManagement.finegrained = false;
  };

  programs.hyprland.package = pkgs.hyprland.override {
    aquamarine = pkgs.aquamarine.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [ ./aquamarine-wait-for-copy.patch ];
    });
  };

  environment.sessionVariables = {
    AQ_MGPU_NO_EXPLICIT = "1";
    AQ_FORCE_LINEAR_BLIT = "0";
    EXTERNAL_DISPLAY_MODE = "1920x1080@60";
  };

  system.stateVersion = "26.11";
}
