
{ config, pkgs, inputs, lib, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # ==========================================
  # PERMISOS Y FLAKES
  # ==========================================
  nixpkgs.config = {
    allowUnfree = true;
    allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
      "steam" "steam-original" "steam-unwrapped" "steam-run"
      "claude-code"
    ];
  };

  nixpkgs.overlays = [
    (import ../../modules/claude-desktop/overlay.nix { inherit (inputs) claude-desktop; })
    (final: prev: {
      claude-code = (import inputs.nixpkgs-claude {
        system = prev.stdenv.hostPlatform.system;
        config.allowUnfree = true;
      }).claude-code;
    })
  ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.settings.auto-optimise-store = true;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  # ==========================================
  # ARRANQUE Y RED
  # ==========================================
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 5;

  networking.hostName = "thinkpad-p51";
  networking.networkmanager.enable = true;

  time.timeZone = "America/Lima";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "la-latin1";

  services.logind.settings.Login = {
    HandleLidSwitchDocked = "ignore";
    HoldoffTimeoutSec = "5s";
  };

  services.xserver = {
    enable = true;
    xkb = {
      layout = "latam";
      variant = "";
    };
  };

  # ==========================================
  # GRÁFICOS, HYPRLAND Y NVIDIA
  # ==========================================
  programs.hyprland.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    branch = "legacy_580";
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = false;
    open = false;
    nvidiaSettings = true;

    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };

      # Intel HD Graphics 630
      intelBusId = "PCI:0:2:0";

      # NVIDIA Quadro M1200
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  # ==========================================
  # AUDIO Y BLUETOOTH
  # ==========================================
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General.Enable = "Source,Sink,Media,Socket";
  };

  services.blueman.enable = true;

  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  # ==========================================
  # SSH Y RED
  # ==========================================
  services.openssh = {
    enable = true;
    ports = [ 22 ];
    settings = {
      PasswordAuthentication = true;
      PermitRootLogin = "no";
    };
  };

  services.gvfs.enable = true;

  networking.firewall.allowedTCPPorts = [ 22 ];
  networking.firewall.checkReversePath = false;

  # ==========================================
  # BINARIOS GENÉRICOS (NPM / CLAUDE)
  # ==========================================
  programs.nix-ld.enable = true;

  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc.lib
    zlib
    openssl
    curl
    glibc
  ];

  # ==========================================
  # JUEGOS (STEAM)
  # ==========================================
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };

  # ==========================================
  # FUENTES, DOCKER Y WIRESHARK
  # ==========================================
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    font-awesome
    rubik
    material-symbols
  ];

  virtualisation.docker.enable = true;
  programs.wireshark.enable = true;

  # ==========================================
  # USUARIO JERIMY
  # ==========================================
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

  programs.zsh.enable = true;

  # ==========================================
  # VERSION INICIAL DEL SISTEMA
  # ==========================================
  system.stateVersion = "26.11";
}
