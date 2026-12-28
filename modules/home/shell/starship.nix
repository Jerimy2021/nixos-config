{ lib, ... }:

{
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
}
