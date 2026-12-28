import json
import re
import sys
import xml.etree.ElementTree as ET

names = {}
words = {}
for path in sys.argv[2:]:
    for node in ET.parse(path).getroot().iter("annotation"):
        key = node.get("cp").replace("\ufe0f", "")
        if node.get("type") == "tts":
            names[key] = node.text
        else:
            words[key] = node.text.replace(" | ", " ")

result = []
with open(sys.argv[1], encoding="utf-8") as source:
    for line in source:
        match = re.match(r"([0-9A-F ]+?)\s*; fully-qualified\s+# \S+ E[\d.]+ (.+)", line)
        if not match:
            continue
        points = [int(point, 16) for point in match[1].split()]
        if any(0x1F3FB <= point <= 0x1F3FF for point in points):
            continue
        emoji = "".join(map(chr, points))
        key = emoji.replace("\ufe0f", "")
        result.append([emoji, names.get(key, match[2]), words.get(key, "")])

json.dump(result, sys.stdout, ensure_ascii=False)
