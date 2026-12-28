{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos
  ];

  networking.hostName = "laptop";

  hardware.nvidia.powerManagement.finegrained = true;

  system.stateVersion = "24.11";
}
