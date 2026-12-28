{ pkgs, ... }:

pkgs.writeShellScriptBin "prompt-palette" ''
  CAT=${pkgs.coreutils}/bin/cat
  MKDIR=${pkgs.coreutils}/bin/mkdir
  MKTEMP=${pkgs.coreutils}/bin/mktemp
  MV=${pkgs.coreutils}/bin/mv
  SED=${pkgs.gnused}/bin/sed
  JQ=${pkgs.jq}/bin/jq
  FLOCK=${pkgs.util-linux}/bin/flock
  MATUGEN=${pkgs.matugen}/bin/matugen

  BASE="''${XDG_CONFIG_HOME:-$HOME/.config}/starship.toml"
  DIR="''${XDG_CACHE_HOME:-$HOME/.cache}/prompt"
  LAST="$DIR/wallpaper"
  PALETTES="$DIR/palettes.json"
  WALLPAPER="''${1:-}"

  "$MKDIR" -p "$DIR"
  if [ -n "$WALLPAPER" ]; then
    printf '%s' "$WALLPAPER" > "$LAST"
  elif [ -s "$LAST" ]; then
    WALLPAPER=$("$CAT" "$LAST")
  else
    exit 0
  fi
  [ -f "$BASE" ] || exit 0

  exec 9>"$DIR/lock"
  "$FLOCK" -x 9
  [ "$("$CAT" "$LAST")" = "$WALLPAPER" ] || exit 0
  [ -s "$PALETTES" ] || echo '{}' > "$PALETTES"

  if ! "$JQ" -e --arg w "$WALLPAPER" 'has($w)' "$PALETTES" >/dev/null 2>&1; then
    [ -f "$WALLPAPER" ] || exit 0
    ROLES=$("$MATUGEN" image "$WALLPAPER" \
        --mode dark \
        --type scheme-vibrant \
        --prefer saturation \
        --json hex \
        --dry-run \
        --quiet 2>/dev/null </dev/null | "$JQ" -ce '.colors | {
          primary: .primary.dark.color,
          on_primary: .on_primary.dark.color,
          surface: .primary_container.dark.color,
          on_surface: .on_primary_container.dark.color,
          accent: .tertiary.dark.color,
          on_accent: .on_tertiary.dark.color,
          muted: .on_surface_variant.dark.color,
          error: .error.dark.color,
          on_error: .on_error.dark.color
        } | select(all(.[]; type == "string"))') || exit 0
    TMP=$("$MKTEMP" "$DIR/palettes.XXXXXX")
    "$JQ" --arg w "$WALLPAPER" --argjson r "$ROLES" '.[$w] = $r' "$PALETTES" > "$TMP" && "$MV" "$TMP" "$PALETTES"
  fi

  TMP=$("$MKTEMP" "$DIR/starship.XXXXXX")
  {
    "$SED" 's/^palette = .*/palette = "wallpaper"/' "$BASE"
    printf '\n[palettes.wallpaper]\n'
    "$JQ" -r --arg w "$WALLPAPER" '.[$w] | to_entries[] | "\(.key) = \"\(.value)\""' "$PALETTES"
  } > "$TMP" && "$MV" "$TMP" "$DIR/starship.toml"
''
