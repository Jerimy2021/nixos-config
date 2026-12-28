{ pkgs, ... }:

pkgs.writeShellScriptBin "set-wallpaper" ''
  WALLPAPER="$1"

  if [ -z "$WALLPAPER" ]; then
      echo "Uso: set-wallpaper /ruta/a/tu/imagen.jpg"
      exit 1
  fi

  # 1. Transición de cristal con AWWW (fork de swww; nixpkgs renombró el
  # atributo pkgs.swww -> pkgs.awww, pero el binario resultante también
  # pasó a llamarse "awww", no "swww" — bug preexistente detectado y
  # corregido en Hito 004, ver commit).
  ${pkgs.awww}/bin/awww img "$WALLPAPER" \
      --transition-type grow \
      --transition-pos 0.5,0.5 \
      --transition-step 90 \
      --transition-fps 60

  # 2. Inteligencia Artificial Básica (Calcular Luz)
  LUMA=$(${pkgs.imagemagick}/bin/magick "$WALLPAPER" -resize 1x1 -colorspace Gray -format "%[fx:int(mean*255)]" info:)

  # 3. Extraer paleta y aplicar modo Claro/Oscuro
  # --prefer saturation: fix de Hito 004 — sin esto, matugen aborta con
  # "Multiple source colors found, no preference was inputted" en
  # cualquier imagen con más de un color dominante viable (la mayoría).
  # saturation también es la opción más coherente con la estética
  # Hacker Pro/Cyberpunk del sistema (alta saturación, nunca pastel).
  if [ "$LUMA" -gt 140 ]; then
      ${pkgs.pywal}/bin/wal -i "$WALLPAPER" -n -q -a 32 -l
      ${pkgs.matugen}/bin/matugen image "$WALLPAPER" --mode "light" --prefer saturation < /dev/null
  else
      ${pkgs.pywal}/bin/wal -i "$WALLPAPER" -n -q -a 32
      ${pkgs.matugen}/bin/matugen image "$WALLPAPER" --mode "dark" --prefer saturation < /dev/null
  fi

  # 4. Refrescar la interfaz — ya no hace falta (Hito 004): QuickShell lee
  # todo por binding reactivo (FileView.watchChanges, Process, señales de
  # Hyprland), no por una señal de refresco explícita como waybar
  # (pkill -SIGUSR2) o swaync (swaync-client -rs), ambos retirados.
''
