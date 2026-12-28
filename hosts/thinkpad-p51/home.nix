{
  imports = [
    ../../modules/home
    ../../modules/home/programs/ssh.nix
    ../../modules/home/shell/starship.nix
  ];

  display.panelMode = "1920x1080@60";

  home.stateVersion = "24.11";
}
