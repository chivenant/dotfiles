#!/usr/bin/env bash
# Copies live rice configs into this repo. Re-run to update.
set -euo pipefail
cd "$(dirname "$0")"
# Kando entry to leave out; kept in local git config so the name stays private
hidden_app=$(git config dotfiles.hiddenApp)

configs=(
  hypr/hyprland.lua hypr/colors.lua hypr/colors.conf hypr/monitors.lua hypr/hypridle.conf
  hypr/hyprlock.conf hypr/scheme hypr/screenshot.sh
  quickshell caelestia/shell.json caelestia/config.json
  matugen wallust rofi gtk-3.0 gtk-4.0 kdeglobals
  ghostty/config ghostty/colors.conf ghostty/hyprlain.conf ghostty/wallust-fg.conf
  fastfetch btop cava waybar/scripts/update
  kando/config.json kando/menus.json kando/menu-themes
)

for path in "${configs[@]}"; do
  rsync -a --relative --delete --exclude='*.bak*' "$HOME/.config/./$path" config/
done
rsync -a "$HOME/.zshrc" "$HOME/.zshenv" "$HOME/.p10k.zsh" home/
rsync -a --mkpath --relative "$HOME/.local/share/./sounds/hyprlain-beep.mp3" local/share/
rsync -a --mkpath "$HOME/.local/bin/gsr-name-tracks" local/bin/

# Machine-specific: a GPU path that doesn't exist elsewhere stops Hyprland from starting
sed -i -E '/AQ_DRM_DEVICES|CAELESTIA_RECORDINGS_DIR/d' config/hypr/hyprland.lua

# Keep secrets and the username out of the repo
sed -i -E 's#obsws://localhost:4455/[^ "]+#obsws://localhost:4455/$OBS_WS_PASSWORD#' config/hypr/hyprland.lua
sed -i "s#$HOME/.config/ghostty/##" config/ghostty/config
/usr/bin/grep -rlI "$HOME" config home | xargs -r sed -i "s#$HOME#~#g"
sed -i -E 's#("weatherLocation": )"[^"]*"#\1""#' config/caelestia/shell.json
menus=$(jq --arg app "$hidden_app" 'del(.. | .children? // empty | .[] | select(any(.selectWorkflow.actions[]?; .command? == "gtk-launch " + $app)))' config/kando/menus.json)
printf '%s\n' "$menus" > config/kando/menus.json
