#!/usr/bin/env sh
# Optional: copies the verified runtime asset from a checkout of Fony PR #80.
# No external download, no production pack, and no binary duplication in git.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
input=${1:-"$root/../fony/Godot-Preview/assets/Fony-Placket.glb"}
if [ ! -f "$input" ]; then
  printf 'Missing Fony-Placket.glb. Pass its path (see README.md).\n' >&2
  exit 1
fi
mkdir -p "$root/assets"
cp -- "$input" "$root/assets/fony.glb"
