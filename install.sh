#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config"
WALLPAPER_DIR="$HOME/Images/Wallpapers"

PACKAGES=(
  hyprland
  quickshell
  fish
  hypridle
  mpvpaper
)

# Vérifications
if [[ $EUID -eq 0 ]]; then
  echo "Ne lance pas ce script en root."
  exit 1
fi

if ! command -v pacman >/dev/null 2>&1; then
  echo "Ce script nécessite une distribution basée sur Arch Linux."
  exit 1
fi

for dir in hypr quickshell Wallpapers; do
  if [[ ! -d "$REPO_DIR/$dir" ]]; then
    echo "Dossier manquant : $dir/"
    exit 1
  fi
done

echo "Mise à jour du système..."
sudo pacman -Syu

# Séparation des paquets officiels et AUR
OFFICIAL=()
AUR=()

for package in "${PACKAGES[@]}"; do
  if pacman -Si "$package" >/dev/null 2>&1; then
    OFFICIAL+=("$package")
  else
    AUR+=("$package")
  fi
done

# Installation des paquets officiels
if ((${#OFFICIAL[@]})); then
  echo "Installation des paquets officiels..."
  sudo pacman -S --needed "${OFFICIAL[@]}"
fi

# Installation d'un helper AUR si nécessaire
if ((${#AUR[@]})); then
  if command -v yay >/dev/null 2>&1; then
    AUR_HELPER="yay"
  elif command -v paru >/dev/null 2>&1; then
    AUR_HELPER="paru"
  else
    echo "Installation de yay..."
    sudo pacman -S --needed git base-devel

    TEMP_DIR="$(mktemp -d)"
    git clone https://aur.archlinux.org/yay-bin.git "$TEMP_DIR/yay-bin"
    (
      cd "$TEMP_DIR/yay-bin"
      makepkg -si
    )
    rm -rf "$TEMP_DIR"
    AUR_HELPER="yay"
  fi

  echo "Installation des paquets AUR..."
  "$AUR_HELPER" -S --needed "${AUR[@]}"
fi

# Sauvegarde des anciennes configurations
BACKUP_DIR="$CONFIG_DIR/dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

mkdir -p "$CONFIG_DIR"

for config in hypr quickshell fish; do
  if [[ -d "$CONFIG_DIR/$config" ]]; then
    mkdir -p "$BACKUP_DIR"
    mv "$CONFIG_DIR/$config" "$BACKUP_DIR/$config"
    echo "Ancienne configuration sauvegardée : $config"
  fi

  cp -a "$REPO_DIR/$config" "$CONFIG_DIR/$config"
done

# Wallpapers : ne remplace pas les fichiers déjà présents
mkdir -p "$WALLPAPER_DIR"
cp -an "$REPO_DIR/Wallpapers/." "$WALLPAPER_DIR/"

echo
echo "Installation terminée !"
echo "Configurations : ~/.config/"
echo "Wallpapers : ~/Images/Wallpapers/"
if [[ -d "$BACKUP_DIR" ]]; then
  echo "Sauvegardes : $BACKUP_DIR"
fi
