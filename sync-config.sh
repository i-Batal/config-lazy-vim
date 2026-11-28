#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd -P)"
MODE="${1:---check}"
if [[ "$#" -gt 1 || ( "$MODE" != --check && "$MODE" != --write ) ]]; then
  echo "Usage: ./sync-config.sh [--check|--write]" >&2
  exit 2
fi

sources=(
  "$HOME/.config/aerospace/aerospace.toml"
  "$HOME/.config/aerospace/universes"
  "$HOME/.hammerspoon/init.lua"
  "$HOME/.config/karabiner/karabiner.json"
  "$HOME/.config/neovide/config.toml"
  "$HOME/.config/git/ignore"
)
targets=(
  "macos/aerospace/aerospace.toml"
  "macos/aerospace/universes"
  "macos/hammerspoon/init.lua"
  "macos/karabiner/karabiner.json"
  "macos/neovide/config.toml"
  "macos/git/ignore"
)

changed=()
for i in "${!sources[@]}"; do
  source="${sources[$i]}"
  target="${targets[$i]}"
  if [[ ! -f "$source" || ! -f "$ROOT/$target" ]]; then
    printf 'Fichier absent : %s ou %s\n' "$source" "$ROOT/$target" >&2
    exit 1
  fi
  if ! cmp -s "$source" "$ROOT/$target"; then
    printf 'Different : %s\n' "$target"
    changed+=("$i")
  fi
done

if (( ${#changed[@]} == 0 )); then
  echo 'Configurations identiques.'
  exit 0
fi

if [[ "$MODE" == --check ]]; then
  echo 'Pour copier les versions actives dans le depot : ./sync-config.sh --write'
  exit 0
fi

# Check every target before writing any of them.
for i in "${changed[@]}"; do
  target="${targets[$i]}"
  if ! git -C "$ROOT" diff --quiet -- "$target" || ! git -C "$ROOT" diff --cached --quiet -- "$target"; then
    printf 'Modification deja presente dans le depot : %s\n' "$target" >&2
    exit 1
  fi
done
for i in "${changed[@]}"; do
  cp -p "${sources[$i]}" "$ROOT/${targets[$i]}"
  printf 'Copie : %s\n' "${targets[$i]}"
done
echo 'Verifier git diff avant de commiter ou publier.'
