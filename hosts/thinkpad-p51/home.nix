{ config, pkgs, inputs, lib, ... }:

let
  mis-scripts = import ./scripts.nix { inherit pkgs; };

  nixfm = import ./filemanager.nix { inherit pkgs; };

  applicationsMenu = pkgs.runCommand "applications-menu" { } ''
    mkdir -p $out/etc/xdg/menus
    cp ${../../modules/kde-integration/applications.menu} $out/etc/xdg/menus/applications.menu
  '';

  shellConfig = {
    border = {
      thickness = 10;
      rounding = 25;
    };
    bar = {
      width = 48;
      entries = [ "Logo" "Workspaces" "Clock" "Tray" "StatusIcons" "Power" ];
    };
    popouts = {
      rounding = 22;
    };
    moduleGap = 10;
    modules = {
      activeWindow = true;
      tray = true;
      cloud = true;
    };
  };

  quickshellModule = pkgs.runCommand "quickshell-module" { } ''
    mkdir -p $out
    cp -r ${../../modules/quickshell}/. $out/
    chmod -R u+w $out
    mkdir -p $out/config
    cp ${pkgs.writeText "shell-config.json" (builtins.toJSON shellConfig)} $out/config/shell-config.json
  '';
in
{
  home.username = "jerimy";
  home.homeDirectory = "/home/jerimy";

  fonts.fontconfig.enable = true;

  home.sessionVariables = {
    NIXOS_HOST = "thinkpad-p51";

    TERMINAL = "foot";
    TERM = "foot";
    QT_QPA_PLATFORMTHEME = "qt6ct";
  };

  # --- PAQUETES (LOS OBREROS) ---
  home.packages = with pkgs; [
    # 1. ENTORNO GRÁFICO Y TEMAS
    awww
    waypaper
    hyprlock
    hypridle
    hyprpicker
    networkmanagerapplet
    blueman
    gnome-themes-extra
    quickshell
    kdePackages.qt6ct
    kdePackages.kio-extras
    kdePackages.ark
    kdePackages.kimageformats
    kdePackages.kservice
    applicationsMenu
    papirus-icon-theme
    imv
	protonvpn-gui
    wireguard-tools
    tor-browser
    google-cloud-sdk
    awscli2
    nixfm
    mis-scripts.nixfm-fileops

    # 2. DEPENDENCIAS DE SCRIPTS
    jq
    imagemagick
    libnotify
    cliphist
    wl-clipboard
    grim
    slurp
    wlsunset
    hyprshade
    grimblast

    # 3. MULTIMEDIA Y CONTROL
    pavucontrol
    playerctl
    brightnessctl

    # 4. HERRAMIENTAS HACKER / PRO (Terminal Moderna)
    fastfetch
    btop
    ripgrep
    fd
    fzf
    eza
    bat
    zoxide
    tldr

    # 5. UTILIDADES BASE
    unzip
    gcc
	gnumake
    wget
    direnv
    nix-direnv
    vivid
	tree-sitter
	gnutar
	curl

    # 6. APLICACIONES
    foot
	papirus-folders
    firefox
    neovim
    rofimoji
    wtype
    qalculate-gtk
    spotify
    discord
    inputs.claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop-with-fhs

    # 7. DESARROLLO
    nodejs_22
    claude-code
    lua-language-server # LSP de Lua para nvim-config (Hito: fix LSP) — global porque
                         # no es dependencia de un proyecto (no varía por flake.nix),
                         # es la herramienta con la que se edita este mismo repo y
                         # nvim-config. Los demás lenguajes (C++/Python/Rust/C#/Java/
                         # web) se declaran per-proyecto en cada flake.nix, no acá.

    # 8. FUENTES E ICONOS
    nerd-fonts.jetbrains-mono
    font-awesome

    psmisc
    matugen
    glib
    bc
    findutils
    pywal

    # 9. JUEGOS Y VIDEOLLAMADAS
    prismlauncher
    zoom-us

    # 10. REDES Y SEGURIDAD
    aircrack-ng
    termshark
    rsync

    # 11. SCRIPTS NATIVOS DE NIX
    mis-scripts.hypr-gamemode
    mis-scripts.set-wallpaper
    mis-scripts.workspace-wallpaper
	mis-scripts.sidepad-toggle
	mis-scripts.battery-notify
    mis-scripts.nm-applet-ctl
    mis-scripts.app-toggle
    mis-scripts.system-stats
    mis-scripts.hdmi-control
    wlr-randr
  ];

  home.activation.rebuildKSycoca = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.kdePackages.kservice}/bin/kbuildsycoca6 --noincremental
  '';

  systemd.user.services.battery-notify = {
    Unit = {
      Description = "Notificación de batería baja";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${mis-scripts.battery-notify}/bin/battery-notify";
      Restart = "on-failure";
    };
    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };

  xdg.configFile = {
    "nvim".source = inputs.nvim-config;
    "quickshell".source = quickshellModule;
    "hypr".source = ../../modules/hyprland;
    "rofi/rofi-border.rasi".source = ../../modules/rofi/rofi-border.rasi;
    "rofi/glass-window.rasi".source = ../../modules/rofi/glass-window.rasi;
    "rofi/cheatsheet.rasi".source = ../../modules/rofi/cheatsheet.rasi;
    "rofi/projects.rasi".source = ../../modules/rofi/projects.rasi;
    "matugen".source = ../../modules/matugen;
    "gtk-3.0/gtk.css".source = ../../modules/gtk/gtk.css;
    "gtk-global/base.css".source = ../../modules/gtk-global/base.css;
    "kdeglobals".source = ../../modules/kde-integration/kdeglobals;
    "qt6ct/qt6ct.conf".source = ../../modules/kde-integration/qt6ct.conf;
  };

  dconf.settings = {
     "org/gnome/desktop/wm/preferences" = {
     button-layout = "close,minimize,maximize:";
    };
  };

  # --- CONFIGURACIÓN DE TERMINAL PREDETERMINADA PARA XFCE ---
  xdg.configFile."xfce4/helpers.rc".text = ''
     TerminalEmulator=foot
  '';

  # --- APLICACIONES POR DEFECTO (LA SOLUCIÓN A THUNAR) ---
  xdg = {
    enable = true;

    # 1. Creamos un acceso directo "falso" que obliga a usar Foot
    desktopEntries.nvim-foot = {
      name = "Neovim (Foot)";
      genericName = "Text Editor";
      exec = "foot -e nvim %F"; # Aquí está la magia: Abre foot y dentro ejecuta nvim
      terminal = false; # Se pone false porque nosotros ya estamos llamando a la terminal manualmente arriba
      categories = [ "Development" "Utility" "TextEditor" ];
      mimeType = [
        "text/plain"
        "text/markdown"
        "text/x-c"
        "text/x-c++"
        "text/x-c++src"
        "text/x-c++hdr"
        "text/x-csrc"
        "text/x-chdr"
        "text/x-python"
        "text/x-java"
        "text/x-go"
        "text/x-rust"
        "text/x-javascript"
        "text/x-typescript"
        "text/x-html"
        "text/x-css"
        "application/json"
        "application/xml"
        "application/x-shellscript"
        "application/x-yaml"
        "text/x-cmake"
        "text/x-nix"
      ];
	};

    desktopEntries.nixfm = {
      name = "nixfm";
      genericName = "File Manager";
      comment = "Explorador de archivos Kirigami + KIO";
      exec = "nixfm %u";
      icon = "system-file-manager";
      terminal = false;
      categories = [ "Qt" "System" "FileTools" "FileManager" ];
      mimeType = [ "inode/directory" ];
    };

    # 2. Le decimos al sistema qué usar para cada archivo
    mimeApps = {
      enable = true;
      defaultApplications = {
        # Todo tipo de código o texto a Neovim en Foot
        "text/plain" = "nvim-foot.desktop";
        "text/markdown" = "nvim-foot.desktop";
        "text/x-c" = "nvim-foot.desktop";
        "text/x-c++" = "nvim-foot.desktop";
        "text/x-c++src" = "nvim-foot.desktop";
        "text/x-c++hdr" = "nvim-foot.desktop";
        "text/x-csrc" = "nvim-foot.desktop";
        "text/x-chdr" = "nvim-foot.desktop";
        "text/x-python" = "nvim-foot.desktop";
        "text/x-java" = "nvim-foot.desktop";
        "text/x-go" = "nvim-foot.desktop";
        "text/x-rust" = "nvim-foot.desktop";
        "text/x-javascript" = "nvim-foot.desktop";
        "text/x-typescript" = "nvim-foot.desktop";
        "text/x-html" = "nvim-foot.desktop";
        "text/x-css" = "nvim-foot.desktop";
        "application/json" = "nvim-foot.desktop";
        "application/xml" = "nvim-foot.desktop";
        "application/x-shellscript" = "nvim-foot.desktop";
        "application/x-yaml" = "nvim-foot.desktop";
        "text/x-cmake" = "nvim-foot.desktop";
        "text/x-nix" = "nvim-foot.desktop";

        # Imágenes estrictamente a IMV
        "image/png" = "imv.desktop";
        "image/jpeg" = "imv.desktop";
        "image/jpg" = "imv.desktop";
        "image/gif" = "imv.desktop";
        "image/webp" = "imv.desktop";
        "image/svg+xml" = "imv.desktop";
        "inode/directory" = "nixfm.desktop";
      };
    };
  };

  # --- GIT ---
  programs.git = {
    enable = true;
    extraConfig = {
      user.name = "jerimy";
      user.email = "jerimy.sandoval@utec.edu.pe";
      init.defaultBranch = "main"; 
    };
  };

  # --- SSH CLIENTE Y AGENTE ---
  services.ssh-agent.enable = true;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    matchBlocks = {
      "github.com" = {
        hostname = "github.com";
        user = "git";
        identityFile = "~/.ssh/id_ed25519";
        identitiesOnly = true;
        addKeysToAgent = "yes";
      };
    };
  };

  # --- FOOT TERMINAL ---
  programs.foot = {
    enable = true;
    settings = {
      main = {
        font = "JetBrainsMono Nerd Font:size=11";
        font-bold = "JetBrainsMono Nerd Font:style=Bold:size=11";
        font-italic = "JetBrainsMono Nerd Font:style=Italic:size=11";
        font-bold-italic = "JetBrainsMono Nerd Font:style=Bold Italic:size=11";
        pad = "12x12";
        selection-target = "clipboard";
      };
      cursor = {
        style = "beam";
        blink = "yes";
      };
      "colors-dark" = {
        alpha = "0.85";
        foreground = "cdd6f4";
        background = "1e1e2e";
        regular0 = "45475a"; # black
        regular1 = "f38ba8"; # red
        regular2 = "a6e3a1"; # green
        regular3 = "f9e2af"; # yellow
        regular4 = "89b4fa"; # blue
        regular5 = "f5c2e7"; # magenta
        regular6 = "94e2d5"; # cyan
        regular7 = "bac2de"; # white
      };
    };
  };

  programs.rofi = {
    enable = true;
    package = pkgs.rofi;
    plugins = with pkgs; [ rofi-calc ];
  };

  # --- ZSH ---
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      ls = "eza --icons";
      ll = "eza -l --icons";
      la = "eza -la --icons --group-directories-first";
      cat = "bat";
      cd = "z";
      nix-rebuild-fast = "sudo nixos-rebuild switch --flake ~/system/nixos/#thinkpad-p51";
    };

    initContent = lib.mkMerge [
      (lib.mkOrder 100 ''
        if [[ "$(tty)" == /dev/tty[0-9]* ]]; then
          fastfetch
          exec bash
        fi
      '')

      (lib.mkOrder 1000 ''
        [ -f "$HOME/.cache/quickshell/cloud-context.sh" ] && source "$HOME/.cache/quickshell/cloud-context.sh"

        eval "$(zoxide init zsh)"

        export LS_COLORS="$(vivid generate lava)"
        export EZA_COLORS="$(vivid generate lava)"

        typeset -A ZSH_HIGHLIGHT_STYLES
        ZSH_HIGHLIGHT_STYLES[command]='fg=cyan,bold'
        ZSH_HIGHLIGHT_STYLES[alias]='fg=magenta,bold'
        ZSH_HIGHLIGHT_STYLES[builtin]='fg=cyan,bold'
        ZSH_HIGHLIGHT_STYLES[function]='fg=blue,bold'
      '')
    ];
  };

  # --- STARSHIP ---
  programs.starship = {
    enable = true;
    enableZshIntegration = true;

    settings = {
      add_newline = true;

      format = lib.concatStrings [
        "[](#38bdf8)"
        "$username"
        "$hostname"
        "[](fg:#38bdf8 bg:#172554)"
        "$directory"
        "[](fg:#172554 bg:#3b174d)"
        "$git_branch"
        "$git_status"
        "[](fg:#3b174d)"
        "$nix_shell"
        "$line_break"
        "$character"
      ];

      right_format = lib.concatStrings [
        "$cmd_duration"
        "$aws"
        "$gcloud"
        "$time"
      ];

	  username = {
	  show_always = true;
	  format = "[  $user ]($style)";
	  style_user = "bold fg:#0b1020 bg:#38bdf8";
	  style_root = "bold fg:#0b1020 bg:#fb7185";
	  };

      hostname = {
        ssh_only = false;
        format = "[@$hostname ]($style)";
        style = "bold fg:#0b1020 bg:#38bdf8";
      };

      directory = {
        format = "[  $path ]($style)";
        style = "bold fg:#67e8f9 bg:#172554";
        truncation_length = 3;
        truncate_to_repo = true;
        read_only = " 󰌾";
      };

      git_branch = {
        symbol = " ";
        format = "[ $symbol$branch ]($style)";
        style = "bold fg:#f0abfc bg:#3b174d";
      };

      git_status = {
        format = "[$all_status$ahead_behind ]($style)";
        style = "bold fg:#f9a8d4 bg:#3b174d";
      };

      nix_shell = {
        symbol = " ";
        format = "[ $symbol$name ]($style)";
        style = "bold fg:#67e8f9";
      };

      character = {
        success_symbol = "[❯](bold #22d3ee)";
        error_symbol = "[❯](bold #fb7185)";
        vimcmd_symbol = "[❮](bold #c084fc)";
      };

      cmd_duration = {
        min_time = 1000;
        format = "[ 󰔛 $duration ](fg:#fbbf24)";
      };

      aws = {
        format = "[ 󰸏 $profile ](bold fg:#fb923c)";
      };

      gcloud = {
        format = "[ 󱇶 $account ](bold fg:#60a5fa)";
      };

      time = {
        disabled = false;
        time_format = "%I:%M:%S %p";
        format = "[  $time ](fg:#c4b5fd)";
      };
    };
  };


  # --- MEJORAS GTK ---
  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
	iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };
    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };
  };

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  home.stateVersion = "24.11";

  # --- CONFIGURACIÓN DEL CURSOR (MOUSE) ---
  home.pointerCursor = {
    gtk.enable = true;
    name = "Bibata-Modern-Ice";
    package = pkgs.bibata-cursors;
    size = 24;
  };

  programs.home-manager.enable = true;
}
