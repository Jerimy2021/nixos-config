{
  networking.networkmanager.enable = true;

  networking.firewall = {
    checkReversePath = false;
  };

  programs.wireshark.enable = true;
}
