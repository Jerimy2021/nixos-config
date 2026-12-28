{
  runCommand,
  python3,
  cldr-annotations,
  unicode-emoji,
}:

runCommand "emojis-es.json" { nativeBuildInputs = [ python3 ]; } ''
  python3 ${./emojis.py} \
    ${unicode-emoji}/share/unicode/emoji/emoji-test.txt \
    ${cldr-annotations}/share/unicode/cldr/common/annotations/es.xml \
    ${cldr-annotations}/share/unicode/cldr/common/annotationsDerived/es.xml \
    > $out
''
