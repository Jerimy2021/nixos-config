#!/usr/bin/env bash
set -euo pipefail

target="$(dirname "$(readlink -f "$0")")/source.json"
index="https://downloads.claude.ai/claude-desktop/apt/stable/dists/stable/main/binary-amd64/Packages"

latest="$(curl -fsSL "$index" | awk '
  /^Package: / { package = $2 }
  /^Version: / { version = $2 }
  /^SHA256: / && package == "claude-desktop" { print version, $2 }
' | sort -V | tail -n1)"

read -r version sha256 <<< "$latest"
[[ -n "$version" && "$sha256" =~ ^[0-9a-f]{64}$ ]]

printf '{\n  "version": "%s",\n  "sha256": "%s"\n}\n' "$version" "$sha256" > "$target"
echo "claude-desktop $version"
