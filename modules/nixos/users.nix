{ pkgs, ... }:

{
  programs.zsh.enable = true;

  users.users.jerimy = {
    isNormalUser = true;
    description = "Jerimy";
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "audio"
      "docker"
      "wireshark"
      "dialout"
    ];
    shell = pkgs.zsh;
  };
}
