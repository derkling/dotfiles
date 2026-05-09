#!/bin/bash
# ~/.config/scripts/setup_alternatives.sh - Ensure vim points to neovim

set -e

ansi_green() { echo -e "\033[0;32m$1\033[0m"; }

# 1. Detect Environment
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS_ID=$ID
else
    OS_ID=$(uname -s | tr '[:upper:]' '[:lower:]')
fi

# 2. Configure alternatives based on OS
if [[ "$OS_ID" == "debian" ]] || [[ "$OS_ID" == "ubuntu" ]]; then
    ansi_green "Configuring update-alternatives for Neovim..."
    NVIM_BIN=$(command -v nvim || echo "/usr/bin/nvim")
    
    # We use sudo as these are system-wide alternatives
    sudo update-alternatives --install /usr/bin/vi vi "$NVIM_BIN" 60
    sudo update-alternatives --set vi "$NVIM_BIN"
    sudo update-alternatives --install /usr/bin/vim vim "$NVIM_BIN" 60
    sudo update-alternatives --set vim "$NVIM_BIN"
    sudo update-alternatives --install /usr/bin/editor editor "$NVIM_BIN" 60
    sudo update-alternatives --set editor "$NVIM_BIN"

elif grep -q "VARIANT_ID=.*-atomic" /etc/os-release 2>/dev/null; then
    ansi_green "Configuring ~/.local/bin symlinks for Neovim (Fedora Atomic)..."
    # For Fedora Atomic, we use ~/.local/bin symlinks since /usr is read-only
    BIN_DIR="$HOME/.local/bin"
    mkdir -p "$BIN_DIR"
    
    # Ensure nvim is wrapped if not already
    if [ ! -L "$BIN_DIR/nvim" ]; then
        ln -sf "host-toolbox-wrapper" "$BIN_DIR/nvim"
    fi
    
    # Point vi and vim to nvim wrapper
    ln -sf "nvim" "$BIN_DIR/vi"
    ln -sf "nvim" "$BIN_DIR/vim"
    
else
    ansi_green "Generic environment: ensuring vim points to nvim in ~/.local/bin..."
    BIN_DIR="$HOME/.local/bin"
    mkdir -p "$BIN_DIR"
    if command -v nvim >/dev/null; then
        NVIM_PATH=$(command -v nvim)
        ln -sf "$NVIM_PATH" "$BIN_DIR/vi"
        ln -sf "$NVIM_PATH" "$BIN_DIR/vim"
    fi
fi
