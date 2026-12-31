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

  system.stateVersion = "26.11";
}
