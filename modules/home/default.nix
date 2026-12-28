{
  imports = [
    ./desktop
    ./packages
    ./programs
    ./scripts
    ./shell
  ];

  home.username = "jerimy";
  home.homeDirectory = "/home/jerimy";

  programs.home-manager.enable = true;
}
