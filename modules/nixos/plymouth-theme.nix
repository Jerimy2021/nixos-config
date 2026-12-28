{
  runCommand,
  imagemagick,
  nixos-icons,
}:

runCommand "plymouth-copo" { nativeBuildInputs = [ imagemagick ]; } ''
  dir=$out/share/plymouth/themes/copo
  mkdir -p $dir
  source=${nixos-icons}/share/icons/hicolor/512x512/apps/nix-snowflake-white.png

  magick $source -resize 168x168 -background none -gravity center -extent 200x200 -alpha extract mask.png
  magick -size 200x200 gradient:'#cba6f7'-'#89b4fa' mask.png -alpha off -compose CopyOpacity -composite PNG32:$dir/logo.png
  magick $source -resize 168x168 -background none -gravity center -extent 520x520 \
    -channel A -blur 0x34 -level 0,42% +channel -fill '#cba6f7' -colorize 100 PNG32:$dir/halo.png
  magick -size 220x3 xc:none -fill '#2a2838' -draw 'roundrectangle 0,0 219,2 1,1' PNG32:$dir/riel.png
  magick -size 220x3 xc:none -fill '#cba6f7' -draw 'roundrectangle 0,0 219,2 1,1' PNG32:$dir/avance.png

  cp ${./plymouth.script} $dir/copo.script
  cat > $dir/copo.plymouth <<END
  [Plymouth Theme]
  Name=Copo
  Description=Copo de NixOS con halo
  ModuleName=script

  [script]
  ImageDir=$dir
  ScriptFile=$dir/copo.script
  END
''
