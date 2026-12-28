SOURCE="$HOME/Pictures/Wallpapers"
TARGET=/var/lib/atmosfera/fondos
CATALOG="$TARGET/catalogo.json"

exec 9> "$TARGET/.lock"
flock -x 9

save() {
  printf '%s\n' "$1" > "$CATALOG.tmp"
  chmod 644 "$CATALOG.tmp"
  mv "$CATALOG.tmp" "$CATALOG"
}

if [ ! -d "$SOURCE" ]; then
  save "[]"
  exit 0
fi

list() {
  find -L "$SOURCE" -maxdepth 1 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) -print0 | sort -z
}

snapshot() {
  list | xargs -0 -r stat -L -c "%n %Y %s"
}

scan() {
  previous='[]'
  [ -s "$CATALOG" ] && jq -e 'type == "array"' "$CATALOG" > /dev/null 2>&1 && previous=$(cat "$CATALOG")
  current='[]'

  while IFS= read -r -d "" file; do
    key=$(printf '%s %s' "$file" "$(stat -L -c '%Y %s' "$file")" | sha256sum | cut -c1-20)
    image="$key.jpg"
    water=$(jq -r --arg name "$(basename "${file%.*}")" '.[$name] // 0' "$WATER")
    entry=$(jq -c --arg a "$image" --argjson w "$water" 'map(select(.archivo == $a))[0] // empty | .agua = $w' <<< "$previous")
    if [ -z "$entry" ] || [ ! -s "$TARGET/$image" ]; then
      magick "${file}[0]" -auto-orient -resize '1920x1080^' -gravity center -extent 1920x1080 -strip -quality 90 "jpg:$TARGET/$image.tmp" || continue
      accent=$(matugen image "$file" --mode dark --type scheme-vibrant --prefer saturation --json hex --dry-run --quiet 2> /dev/null \
        | jq -r '.colors.primary.dark.color // empty') || accent=""
      light=$(magick "jpg:$TARGET/$image.tmp" -gravity northwest -crop 45%x42%+0+0 +repage -colorspace Gray -format '%[fx:mean>0.5?1:0]' info:)
      chmod 644 "$TARGET/$image.tmp"
      mv "$TARGET/$image.tmp" "$TARGET/$image"
      entry=$(jq -nc --arg o "$file" --arg a "$image" --arg c "${accent:-#8fe6d0}" --argjson l "$light" --argjson w "$water" \
        '{origen: $o, archivo: $a, acento: $c, claro: ($l == 1), agua: $w}')
    fi
    current=$(jq -c --argjson e "$entry" '. + [$e]' <<< "$current")
    if [ "$previous" = '[]' ]; then
      save "$current"
    fi
  done < <(list)

  save "$current"
}

while :; do
  seen=$(snapshot)
  scan
  [ "$seen" = "$(snapshot)" ] && break
done

find "$TARGET" -maxdepth 1 -type f \( -name '*.jpg' -o -name '*.tmp' \) ! -name foto.jpg -print0 | while IFS= read -r -d "" old; do
  jq -e --arg a "$(basename "$old")" 'any(.archivo == $a)' <<< "$current" > /dev/null || rm -f "$old"
done

if [ -f "$HOME/.face.icon" ] && magick "$HOME/.face.icon[0]" -auto-orient -resize '256x256^' -gravity center -extent 256x256 -strip "jpg:$TARGET/foto.jpg"; then
  echo 1 > "$TARGET/foto.lista"
  chmod 644 "$TARGET/foto.jpg" "$TARGET/foto.lista"
else
  rm -f "$TARGET/foto.jpg" "$TARGET/foto.lista"
fi
