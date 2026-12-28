{
  networking.networkmanager.enable = true;

  networking.firewall = {
    allowedTCPPorts = [ 22 ];
    checkReversePath = false;
  };

  services.openssh = {
    enable = true;
    ports = [ 22 ];
    settings = {
      PasswordAuthentication = true;
      PermitRootLogin = "no";
    };
  };

  programs.wireshark.enable = true;
}
