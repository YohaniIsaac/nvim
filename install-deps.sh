#!/usr/bin/env bash
# Dependencias del sistema para el config de Neovim.
# Probado en Arch Linux (2026-05-09).

PACMAN_PACKAGES=(
    zathura
    zathura-pdf-mupdf
    python-pynvim
)

# neovim-remote (nvr) solo está en AUR
AUR_PACKAGES=(
    neovim-remote
)

sudo pacman -S --needed "${PACMAN_PACKAGES[@]}"
yay -S --needed "${AUR_PACKAGES[@]}"
