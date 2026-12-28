{ lib, pkgs, ... }:

let
  glyph = code: builtins.fromJSON "\"${code}\"";

  icons = {
    left = glyph "\\ue0b6";
    right = glyph "\\ue0b4";
    directory = glyph "\\uf07b";
    lock = glyph "\\udb80\\udf3e";
    branch = glyph "\\ue0a0";
    nix = glyph "\\uf313";
    host = glyph "\\uf233";
    duration = glyph "\\udb81\\udd1b";
    failure = glyph "\\uf00d";
    aws = glyph "\\udb83\\ude0f";
    gcloud = glyph "\\udb84\\uddf6";
    prompt = glyph "\\u276f";
    promptVi = glyph "\\u276e";
    ahead = glyph "\\u21e1";
    behind = glyph "\\u21e3";
    ellipsis = glyph "\\u2026";
  };

  openIsland = color: "[${icons.left}](fg:${color})";
  closeIsland = color: "[${icons.right}](fg:${color})";
  island = color: body: "${openIsland color}${body}${closeIsland color}";

  promptPalette = import ../scripts/prompt-palette.nix { inherit pkgs; };
in
{
  programs.starship = {
    enable = true;
    enableZshIntegration = true;

    settings = {
      add_newline = true;
      format = lib.concatStrings [
        "$username$hostname"
        "$directory$git_branch$git_status$nix_shell"
        "$line_break$character"
      ];
      right_format = "$status$cmd_duration$aws$gcloud";

      palette = "base";
      palettes.base = {
        primary = "#d1bcfe";
        on_primary = "#37265d";
        surface = "#4e3d75";
        on_surface = "#e9ddff";
        accent = "#f0b8c7";
        on_accent = "#4a2531";
        muted = "#cac4cf";
        error = "#ffb4ab";
        on_error = "#690005";
      };

      username = {
        show_always = false;
        format = "${openIsland "accent"}[${icons.host}  $user](bold fg:on_accent bg:accent)";
      };

      hostname = {
        ssh_only = true;
        format = "[@$hostname](bold fg:on_accent bg:accent)${closeIsland "accent"} ";
      };

      directory = {
        truncation_length = 3;
        truncate_to_repo = true;
        read_only = " ${icons.lock}";
        format = lib.concatStrings [
          "${openIsland "primary"}[${icons.directory} ](fg:on_primary bg:primary)"
          "[ $path$read_only](bold fg:on_surface bg:surface)${closeIsland "surface"} "
        ];
      };

      git_branch = {
        symbol = "${icons.branch} ";
        truncation_length = 28;
        truncation_symbol = icons.ellipsis;
        format = "${openIsland "surface"}[$symbol](fg:primary bg:surface)[$branch](fg:on_surface bg:surface)";
      };

      git_status = {
        conflicted = " =$count";
        staged = " +$count";
        modified = " ~$count";
        renamed = " »$count";
        deleted = " -$count";
        untracked = " ?$count";
        stashed = "";
        ahead = " ${icons.ahead}$count";
        behind = " ${icons.behind}$count";
        diverged = " ${icons.ahead}$ahead_count${icons.behind}$behind_count";
        format = "([$all_status$ahead_behind](bold fg:accent bg:surface))${closeIsland "surface"} ";
      };

      nix_shell = {
        symbol = icons.nix;
        heuristic = false;
        format = "${island "surface" "[$symbol  ](fg:primary bg:surface)[$name](fg:on_surface bg:surface)"} ";
      };

      character = {
        success_symbol = "[${icons.prompt}](bold fg:primary)";
        error_symbol = "[${icons.prompt}](bold fg:error)";
        vimcmd_symbol = "[${icons.promptVi}](bold fg:accent)";
      };

      status = {
        disabled = false;
        format = " ${island "error" "[${icons.failure} $status( $signal_name)](bold fg:on_error bg:error)"} ";
      };

      cmd_duration = {
        min_time = 2000;
        format = "[ ${icons.duration} $duration ](fg:muted)";
      };

      aws.format = "[ ${icons.aws} ](fg:primary)[$profile ](fg:muted)";

      gcloud = {
        format = "[ ${icons.gcloud} ](fg:primary)[$project ](fg:muted)";
        detect_env_vars = [
          "CLOUDSDK_ACTIVE_CONFIG_NAME"
          "CLOUDSDK_CORE_PROJECT"
          "GOOGLE_CLOUD_PROJECT"
        ];
      };
    };
  };

  programs.zsh.initContent = lib.mkOrder 1100 ''
    if [[ -s "''${XDG_CACHE_HOME:-$HOME/.cache}/prompt/starship.toml" ]]; then
      export STARSHIP_CONFIG="''${XDG_CACHE_HOME:-$HOME/.cache}/prompt/starship.toml"
    fi
  '';

  home.activation.promptPalette = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run ${promptPalette}/bin/prompt-palette || true
  '';
}
