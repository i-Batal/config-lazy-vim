#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd -P)"
DRY_RUN=0
LINKS_ONLY=0
BACKUP_EXISTING=0

usage() {
  echo "Usage: ./install.sh [--dry-run] [--links-only] [--backup-existing]"
  echo "  --dry-run          Show changes without making them"
  echo "  --links-only       Skip Homebrew and shell plugin installation"
  echo "  --backup-existing  Back up existing files before replacing them"
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --links-only) LINKS_ONLY=1 ;;
    --backup-existing) BACKUP_EXISTING=1 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
done

run() {
  if (( DRY_RUN )); then
    printf '[simulation]'; printf ' %q' "$@"; printf '\n'
  else
    "$@"
  fi
}

link_file() {
  local source="$1" target="$2" backup
  if [[ -L "$target" && "$(readlink "$target")" == "$source" ]]; then
    printf 'Deja configure : %s\n' "$target"
    return
  fi
  if [[ -e "$target" || -L "$target" ]]; then
    if (( ! BACKUP_EXISTING )); then
      printf 'Conserve (existe deja) : %s\n' "$target"
      return
    fi
    backup="${target}.backup.$(date +%Y%m%d-%H%M%S)"
    if [[ -e "$backup" || -L "$backup" ]]; then
      printf 'Sauvegarde deja presente : %s\n' "$backup" >&2
      return 1
    fi
    run mv "$target" "$backup"
    printf 'Sauvegarde : %s\n' "$backup"
  fi
  run mkdir -p "$(dirname "$target")"
  run ln -s "$source" "$target"
  printf 'Configure : %s\n' "$target"
}

clone_if_missing() {
  local url="$1" destination="$2"
  if [[ -d "$destination" ]]; then
    printf 'Deja installe : %s\n' "$destination"
    return
  fi
  run mkdir -p "$(dirname "$destination")"
  run git clone --depth 1 "$url" "$destination"
}

if [[ "$(uname -s)" != Darwin ]]; then
  echo "Cet installateur est prevu pour macOS." >&2
  exit 1
fi

if (( ! LINKS_ONLY )); then
  if ! command -v brew >/dev/null 2>&1; then
    echo "Installe d'abord Homebrew : https://brew.sh/" >&2
    exit 1
  fi
  run brew bundle --file "$ROOT/Brewfile" --no-upgrade
  clone_if_missing https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
  clone_if_missing https://github.com/zsh-users/zsh-autosuggestions.git "$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions"
  clone_if_missing https://github.com/zsh-users/zsh-syntax-highlighting.git "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting"
fi

# Avoid trying to replace the repository when it already lives at its target.
if [[ -d "$HOME/.config/nvim" && "$(cd "$HOME/.config/nvim" && pwd -P)" == "$ROOT" ]]; then
  printf 'Deja configure : %s\n' "$HOME/.config/nvim"
else
  link_file "$ROOT" "$HOME/.config/nvim"
fi
link_file "$ROOT/macos/aerospace/aerospace.toml" "$HOME/.config/aerospace/aerospace.toml"
link_file "$ROOT/macos/aerospace/universes" "$HOME/.config/aerospace/universes"
link_file "$ROOT/macos/hammerspoon/init.lua" "$HOME/.hammerspoon/init.lua"
link_file "$ROOT/macos/hammerspoon/Spoons" "$HOME/.hammerspoon/Spoons"
link_file "$ROOT/macos/karabiner/karabiner.json" "$HOME/.config/karabiner/karabiner.json"
link_file "$ROOT/macos/neovide/config.toml" "$HOME/.config/neovide/config.toml"
link_file "$ROOT/lazygit/config.yml" "$HOME/.config/lazygit/config.yml"
link_file "$ROOT/macos/git/ignore" "$HOME/.config/git/ignore"
link_file "$ROOT/macos/zsh/zshrc" "$HOME/.zshrc"
link_file "$ROOT/macos/zsh/zprofile" "$HOME/.zprofile"

echo "Termine. Consulte le README pour les autorisations et les secrets."
