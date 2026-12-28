{ pkgs, ... }:

pkgs.writeShellScriptBin "set-wallpaper" ''
  WALLPAPER="$1"

  if [ -z "$WALLPAPER" ]; then
      echo "Uso: set-wallpaper /ruta/a/tu/imagen.jpg"
      exit 1
  fi

  ${pkgs.awww}/bin/awww img "$WALLPAPER" \
      --transition-type grow \
      --transition-pos 0.5,0.5 \
      --transition-step 90 \
      --transition-fps 60

  LUMA=$(${pkgs.imagemagick}/bin/magick "$WALLPAPER" -resize 1x1 -colorspace Gray -format "%[fx:int(mean*255)]" info:)

  if [ "$LUMA" -gt 140 ]; then
      ${pkgs.pywal}/bin/wal -i "$WALLPAPER" -n -q -a 32 -l
      ${pkgs.matugen}/bin/matugen image "$WALLPAPER" --mode "light" --prefer saturation < /dev/null
  else
      ${pkgs.pywal}/bin/wal -i "$WALLPAPER" -n -q -a 32
      ${pkgs.matugen}/bin/matugen image "$WALLPAPER" --mode "dark" --prefer saturation < /dev/null
  fi

''
