#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq
# Pins the newest Brave Nightly that has a .deb. Rebuild afterwards.
set -euo pipefail

version=$(curl -fsS 'https://api.github.com/repos/brave/brave-browser/releases?per_page=50' \
  | jq -r 'first(.[] | (.tag_name | ltrimstr("v")) as $v
      | select(any(.assets[]; .name == "brave-browser-nightly_\($v)_amd64.deb")) | $v)')
[[ -n $version ]] || { echo "no nightly release found" >&2; exit 1; }

url=https://github.com/brave/brave-browser/releases/download/v$version/brave-browser-nightly_${version}_amd64.deb
hash=$(nix store prefetch-file --json "$url" | jq -r .hash)

jq -n --arg version "$version" --arg hash "$hash" '{ $version, $hash }' >"$(dirname "$0")/nightly.json"
echo "Brave Nightly $version"
