#!/bin/bash

DOTS_DIR="$HOME/Dotfiles"
CONF_DIR="$HOME/.config"
BIN_DIR="$HOME/.local/bin"

# 1. Sync files to the dotfiles folder
echo "Syncing configs..."
rsync -av --delete --exclude 'google-chrome' --exclude 'discord' "$CONF_DIR/fastfetch" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/astro" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/btop" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/cava" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/cliphist" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/gtk-3.0" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/gtk-4.0" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/hypr" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/jamesdsp" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/kdeconnect" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/kitty" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/MangoHud" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/nmrs" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/nvim" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/nwg-look" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/OpenRGB" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/qt5ct" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/qt6ct" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/quickshell-bar" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/rofi" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/swappy" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/swaync" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/swayosd" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/systemd" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/vlc" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/vshypr-theme-manager" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/waybar" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/xdg-desktop-portal" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/yazi" "$DOTS_DIR/config/"
rsync -av --delete "$CONF_DIR/zed" "$DOTS_DIR/config/"

rsync -av --delete --exclude '*.AppImage' "$BIN_DIR/" "$DOTS_DIR/local/bin/"

# 2. Git Automation
cd "$DOTS_DIR" || exit
git add .

# Only commit if there are changes
if git diff-index --quiet HEAD --; then
    echo "No changes to backup."
    notify-send -a "Dotfiles Backup Script" "No Backup" "No changes detected, nothing to sync." -i ~/.local/share/icons/YAMIS/apps/scalable/github-desktop.svg
else
    echo "Changes detected. Pushing to GitHub..."
    git commit -m "Backup: $(date +'%Y-%m-%d %H:%M:%S')"
    git push origin main
    notify-send -a "Dotfiles Backup Script" "Backup Complete" "Dotfiles have been synced to GitHub." -i ~/.local/share/icons/YAMIS/apps/scalable/github-desktop.svg
fi
