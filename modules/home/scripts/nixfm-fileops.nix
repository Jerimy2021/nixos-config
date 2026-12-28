{ pkgs, ... }:

pkgs.writeShellScriptBin "nixfm-fileops" ''
  CP=${pkgs.coreutils}/bin/cp
  MV=${pkgs.coreutils}/bin/mv
  RM=${pkgs.coreutils}/bin/rm
  MKDIR=${pkgs.coreutils}/bin/mkdir
  DATE=${pkgs.coreutils}/bin/date
  BASENAME=${pkgs.coreutils}/bin/basename
  STAT=${pkgs.coreutils}/bin/stat
  JQ=${pkgs.jq}/bin/jq
  MODE="$1"; shift || true

  case "$MODE" in
    copy)
      "$CP" -r -- "$1" "$2"
      ;;
    move)
      "$MV" -- "$1" "$2"
      ;;
    mkdir)
      "$MKDIR" -p -- "$1"
      ;;
    delete)
      "$RM" -rf -- "$1"
      ;;
    trash)
      SRC="$1"
      [ -e "$SRC" ] || { echo "no existe: $SRC" >&2; exit 1; }

      DATA_HOME="''${XDG_DATA_HOME:-$HOME/.local/share}"
      TRASH_DIR="$DATA_HOME/Trash"
      "$MKDIR" -p "$TRASH_DIR/files" "$TRASH_DIR/info"

      SRC_DEV=$("$STAT" -c %d "$SRC")
      TRASH_DEV=$("$STAT" -c %d "$TRASH_DIR")
      if [ "$SRC_DEV" != "$TRASH_DEV" ]; then
        echo "cross-device, no soportado en v1: $SRC" >&2
        exit 2
      fi

      NAME=$("$BASENAME" -- "$SRC")
      DEST="$TRASH_DIR/files/$NAME"
      INFO="$TRASH_DIR/info/$NAME.trashinfo"
      i=1
      while [ -e "$DEST" ] || [ -e "$INFO" ]; do
        DEST="$TRASH_DIR/files/$NAME.$i"
        INFO="$TRASH_DIR/info/$NAME.$i.trashinfo"
        i=$((i + 1))
      done

      ENCODED=$(printf '%s' "$SRC" | "$JQ" -sRr @uri)
      DELETION_DATE=$("$DATE" '+%Y-%m-%dT%H:%M:%S')

      printf '[Trash Info]\nPath=%s\nDeletionDate=%s\n' "$ENCODED" "$DELETION_DATE" > "$INFO"
      "$MV" -- "$SRC" "$DEST"
      ;;
    *)
      echo "Uso: nixfm-fileops [copy|move|mkdir|delete|trash] ..." >&2
      exit 1
      ;;
  esac
''
