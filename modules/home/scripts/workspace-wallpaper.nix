{ pkgs, ... }:

pkgs.writeShellScriptBin "workspace-wallpaper" ''
  AWWW=${pkgs.awww}/bin/awww
  MATUGEN=${pkgs.matugen}/bin/matugen
  JQ=${pkgs.jq}/bin/jq
  FLOCK=${pkgs.util-linux}/bin/flock
  PROMPT_PALETTE=${import ./prompt-palette.nix { inherit pkgs; }}/bin/prompt-palette
  MKTEMP=${pkgs.coreutils}/bin/mktemp
  WALLPAPER="$1"
  TRANSITION_TYPE="''${2:-grow}"
  TRANSITION_POS="''${3:-0.5,0.5}"
  CACHE_DIR="$HOME/.cache/quickshell"
  PALETTE_FILE="$CACHE_DIR/palette.json"
  FM_PALETTE_FILE="$CACHE_DIR/filemanager-palette.json"

  [ -f "$WALLPAPER" ] || exit 0
  mkdir -p "$CACHE_DIR"
  [ -f "$PALETTE_FILE" ] || echo '{}' > "$PALETTE_FILE"
  [ -f "$FM_PALETTE_FILE" ] || echo '{}' > "$FM_PALETTE_FILE"

  "$AWWW" img "$WALLPAPER" \
      --transition-type "$TRANSITION_TYPE" \
      --transition-angle 30 \
      --transition-pos "$TRANSITION_POS" \
      --transition-duration 0.9 \
      --transition-fps 60

  "$PROMPT_PALETTE" "$WALLPAPER" >/dev/null 2>&1 &

  NEED_ACCENT=1
  "$JQ" -e --arg w "$WALLPAPER" 'has($w)' "$PALETTE_FILE" >/dev/null 2>&1 && NEED_ACCENT=0
  NEED_ROLES=1
  "$JQ" -e --arg w "$WALLPAPER" 'has($w)' "$FM_PALETTE_FILE" >/dev/null 2>&1 && NEED_ROLES=0

  if [ "$NEED_ACCENT" -eq 1 ] || [ "$NEED_ROLES" -eq 1 ]; then
    (
      MATUGEN_JSON=$("$MATUGEN" image "$WALLPAPER" \
          --mode dark \
          --type scheme-vibrant \
          --prefer saturation \
          --json hex \
          --dry-run \
          --quiet 2>/dev/null)

      if [ "$NEED_ACCENT" -eq 1 ]; then
        COLOR=$(printf '%s' "$MATUGEN_JSON" | "$JQ" -r '.colors.primary.dark.color // empty')
        if [ -n "$COLOR" ]; then
          exec 9>"$CACHE_DIR/palette.lock"
          "$FLOCK" -x 9
          TMP=$("$MKTEMP" "$CACHE_DIR/palette.XXXXXX.json")
          "$JQ" --arg w "$WALLPAPER" --arg c "$COLOR" '.[$w] = $c' "$PALETTE_FILE" > "$TMP" && mv "$TMP" "$PALETTE_FILE"
        fi
      fi

      if [ "$NEED_ROLES" -eq 1 ]; then
        ROLES=$(printf '%s' "$MATUGEN_JSON" | "$JQ" -c '{
            background: (.colors.background.light.color // empty),
            surfaceVariant: (.colors.surface_variant.light.color // empty),
            text: (.colors.on_background.light.color // empty),
            textMuted: (.colors.on_surface_variant.light.color // empty),
            activeBackground: (.colors.primary_container.light.color // empty),
            activeText: (.colors.on_primary_container.light.color // empty),
            link: (.colors.tertiary.light.color // empty)
        }')

        if [ -n "$ROLES" ] && [ "$ROLES" != "null" ]; then
          exec 8>"$CACHE_DIR/filemanager-palette.lock"
          "$FLOCK" -x 8
          TMP2=$("$MKTEMP" "$CACHE_DIR/filemanager-palette.XXXXXX.json")
          "$JQ" --arg w "$WALLPAPER" --argjson r "$ROLES" '.[$w] = $r' "$FM_PALETTE_FILE" > "$TMP2" && mv "$TMP2" "$FM_PALETTE_FILE"
        fi
      fi
    ) &
  fi
''
