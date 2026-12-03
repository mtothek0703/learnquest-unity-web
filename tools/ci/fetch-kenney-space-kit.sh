#!/usr/bin/env bash
# Pinned, free CC0 Kenney Space Kit models (NOT paid source pack).
# The upstream creator explicitly licenses Space Kit as CC0:
# https://kenney.nl/assets/space-kit
# A reproducible immutable mirror commit is used for every import.
# Content is verified against the original Git blob SHA-1, not just HTTP 200.
set -euo pipefail
DEST="godot/assets/vendor/kenney_space_kit"
mkdir -p "$DEST"
SOURCE="https://raw.githubusercontent.com/Hidencod/tge-assets/3d7e5c02b7dd9f15e3b839e3f058eeba0d7fd90b/packs/space-kit"
while read -r name expected; do
  [ -n "$name" ] || continue
  target="$DEST/$name.glb"
  if [ ! -s "$target" ]; then
    curl --fail --location --silent --show-error --retry 3 --connect-timeout 12 --max-time 45 \
      "$SOURCE/$name.glb" -o "$target"
  fi
  got="$(git hash-object "$target")"
  if [ "$got" != "$expected" ]; then
    echo "Asset integrity mismatch for $name: $got"
    exit 1
  fi
  echo "KENNEY SPACE KIT CC0 VERIFIED: $name ($(wc -c < "$target") bytes)"
done <<'MODELS'
monorail-trainfront 6cca8a8b4d7106f7c26d3fd5b024c54d3e3dd714
monorail-trainpassenger d0fe6f6a774974105965244641da214c896442a4
hangar-smalla ce9a88e458c22e0cd9cf6eb80955f3cc34be8619
hangar-largea 7ef9b8a140d85ec906ea5086789f12b197ef2a24
machine-generator dabe18df6670c6dc85782a3cb1165b9d074fd96e
machine-wireless 988bb055b5d7820fb91d8f222f4327a77d0bb1e1
satellitedish-detailed 84be45e722446aa596ee8df2aed103af30a4eb80
gate-complex 8ff5fe639dc89033369e1f8a5e6a9219c731756f
craft-speedera 6c5193162add914fd71bbb4d420622f734201e1d
turret-single f38bdc5de9e8e459e238febe0fbab3d386526f9e
MODELS
