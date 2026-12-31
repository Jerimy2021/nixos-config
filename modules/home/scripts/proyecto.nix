{ pkgs, ... }:

let
  path = pkgs.lib.makeBinPath (
    with pkgs;
    [
      bash
      claude-code
      coreutils
      foot
      git
      hyprland
      jq
      libnotify
      procps
      rofi
      util-linux
      zoxide
      zsh
    ]
  );

  notice = pkgs.writeShellScript "proyecto-aviso" ''
    export PATH=${path}:$PATH
    entrada=$(cat)
    visible=$(hyprctl monitors -j | jq -r '.[].specialWorkspace.name')
    grep -qxF "special:$PROYECTO_ESPACIO" <<< "$visible" && exit 0

    if [ "$(jq -r .hook_event_name <<< "$entrada")" = Stop ]; then
      titulo="Claude terminó"
    else
      titulo="Claude espera tu respuesta"
    fi

    export titulo
    setsid -f bash -c '
      accion=$(notify-send -a "Claude Code" -A abrir=Abrir "$titulo" "$(basename "$PROYECTO_CARPETA")")
      [ "$accion" = abrir ] && proyecto abrir "$PROYECTO_CARPETA"
    ' > /dev/null 2>&1 < /dev/null
  '';

  hook = [
    {
      type = "command";
      command = "${notice}";
      timeout = 10;
    }
  ];

  settings = pkgs.writeText "proyecto-claude.json" (
    builtins.toJSON {
      hooks = {
        Stop = [ { hooks = hook; } ];
        Notification = [
          {
            matcher = "permission_prompt|elicitation_dialog";
            hooks = hook;
          }
        ];
      };
    }
  );

  editor = pkgs.writeText "proyecto.lua" ''
    local ok, session = pcall(require, "persistence")
    if ok then
      session.load()
      vim.api.nvim_create_autocmd("FocusLost", {
        callback = function()
          for _, window in ipairs(vim.api.nvim_list_wins()) do
            if vim.wo[window].diff then
              return
            end
          end
          session.save()
        end,
      })
    end
    vim.schedule(function()
      if Snacks and vim.api.nvim_buf_get_name(0) == "" then
        Snacks.picker.smart()
      end
    end)
  '';

  assistant = pkgs.writeShellScript "proyecto-claude" ''
    export PATH=${path}:$PATH
    ventana=$1

    puerto() {
      for archivo in "''${CLAUDE_CONFIG_DIR:-$HOME/.claude}"/ide/*.lock; do
        [ -f "$archivo" ] || continue
        pid=$(jq -r '.pid // empty' "$archivo" 2> /dev/null)
        while [ "''${pid:-0}" -gt 1 ]; do
          if [ "$pid" = "$ventana" ]; then
            basename "$archivo" .lock
            return
          fi
          pid=$(ps -o ppid= -p "$pid" | tr -d ' ')
        done
      done
    }

    if [ -n "$ventana" ]; then
      for _ in $(seq 40); do
        conexion=$(puerto)
        [ -n "$conexion" ] && break
        sleep 0.1
      done
    fi
    if [ -n "''${conexion:-}" ]; then
      export CLAUDE_CODE_SSE_PORT=$conexion ENABLE_IDE_INTEGRATION=true FORCE_CODE_TERMINAL=true
    fi

    inicio=$SECONDS
    claude --settings ${settings} --continue || {
      [ $((SECONDS - inicio)) -lt 5 ] && printf '\033c' && claude --settings ${settings}
    }
    exec zsh
  '';
in
pkgs.writeShellScriptBin "proyecto" ''
  export PATH=${path}:$PATH
  unset HL_INITIAL_WORKSPACE_TOKEN HL_EXEC_RULE_TOKEN
  estado="''${XDG_STATE_HOME:-$HOME/.local/state}/proyecto"
  mkdir -p "$(dirname "$estado")"
  exec 9> "''${XDG_RUNTIME_DIR:-/tmp}/proyecto.lock"
  flock -n 9 || exit 0
  exec 2> "''${XDG_RUNTIME_DIR:-/tmp}/proyecto.log"
  set -x

  hypr() {
    hyprctl dispatch "$1" >&2
  }

  raiz() {
    git -C "$1" rev-parse --show-toplevel 2> /dev/null
  }

  visible() {
    hyprctl monitors -j | jq -r '.[] | select(.focused) | .specialWorkspace.name'
  }

  elige() {
    zoxide query -l | rofi -dmenu -i -p '󰉋 Proyecto' -theme "$HOME/.config/rofi/projects.rasi"
  }

  desde_terminal() {
    activa=$(hyprctl activewindow -j)
    case "$(jq -r '.class // ""' <<< "$activa")" in
      foot | footclient) ;;
      *) return ;;
    esac
    pid=$(jq -r .pid <<< "$activa")
    while hijo=$(pgrep -n -P "$pid"); do
      pid=$hijo
    done
    carpeta=$(raiz "$(readlink "/proc/$pid/cwd")")
    [ "$carpeta" != "$HOME" ] && echo "$carpeta"
  }

  ventana() {
    hyprctl clients -j | jq -r --arg w "special:$espacio" --arg c "proyecto-$1" --arg d "$2" \
      'first(.[] | select(.workspace.name == $w and .class == $c)) | .[$d] // empty'
  }

  enfoca() {
    hypr "hl.dsp.focus({ window = \"address:$(ventana "$1" address)\" })"
  }

  lanza() {
    tipo=$1
    shift
    foot --app-id "proyecto-$tipo" -D "$carpeta" "$@" > /dev/null 2>&1 &
    proceso=$!
    disown
    for _ in $(seq 100); do
      IFS=$'\t' read -r direccion lugar < <(
        hyprctl clients -j | jq -r --argjson p "$proceso" \
          'first(.[] | select(.pid == $p)) | [.address, .workspace.name] | @tsv'
      )
      if [ -n "$direccion" ]; then
        [ "$lugar" = "special:$espacio" ] ||
          hypr "hl.dsp.window.move({ workspace = \"special:$espacio\", window = \"address:$direccion\" })"
        return
      fi
      kill -0 "$proceso" || break
      sleep 0.05
    done
    fallo "$tipo"
  }

  fallo() {
    [ -z "$(ventana nvim address)$(ventana claude address)$(ventana terminal address)" ] &&
      [ "$(visible)" = "special:$espacio" ] &&
      hypr "hl.dsp.workspace.toggle_special(\"$espacio\")"
    notify-send -u critical "No se pudo abrir el proyecto" "Falló la ventana: $1" 9>&-
    exit 1
  }

  junto() {
    enfoca "$1"
    hypr "hl.dsp.layout(\"preselect $2\")"
  }

  proporcion() {
    enfoca "$1"
    hypr "hl.dsp.layout(\"splitratio $2 exact\")"
  }

  abre() {
    carpeta=$(realpath "$1")
    [ -d "$carpeta" ] || exit 1
    espacio="proyecto-$(basename "$carpeta" | tr -c '[:alnum:]\n' '-')-$(cksum <<< "$carpeta" | cut -c1-5)"
    export PROYECTO_CARPETA=$carpeta PROYECTO_ESPACIO=$espacio
    echo "$carpeta" > "$estado"
    zoxide add "$carpeta"

    [ "$(visible)" = "special:$espacio" ] || hypr "hl.dsp.workspace.toggle_special(\"$espacio\")"

    if [ -z "$(ventana nvim address)" ]; then
      [ -n "$(ventana claude address)" ] && junto claude l
      lanza nvim nvim -S ${editor} 9>&-
    fi
    if [ -z "$(ventana claude address)" ]; then
      junto nvim r
      lanza claude ${assistant} "$(ventana nvim pid)" 9>&-
      proporcion claude 1.24
    fi
    if [ -z "$(ventana terminal address)" ]; then
      junto nvim d
      lanza terminal zsh 9>&-
      proporcion terminal 1.4
    fi
    enfoca nvim
  }

  case "''${1:-alternar}" in
    alternar)
      actual=$(visible)
      case "$actual" in
        special:proyecto-*)
          hypr "hl.dsp.workspace.toggle_special(\"''${actual#special:}\")"
          exit 0
          ;;
      esac
      destino=$(desde_terminal)
      [ -z "$destino" ] && [ -f "$estado" ] && destino=$(cat "$estado")
      [ -d "$destino" ] || destino=""
      [ -z "$destino" ] && destino=$(elige)
      ;;
    elegir)
      destino=$(elige)
      ;;
    abrir)
      destino=''${2:?Falta la carpeta}
      ;;
    *)
      echo "Uso: proyecto [alternar|elegir|abrir CARPETA]"
      exit 1
      ;;
  esac

  [ -n "$destino" ] && abre "$destino"
''
