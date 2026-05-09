#!/usr/bin/env bash
set -euo pipefail

DIR=$(dirname "$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)")
. "$DIR/scripts/base.sh"
. "$DIR/scripts/ansi"

export HOMEBREW_BUNDLE_FILE="$DIR/Brewfile"
export DEBIAN_BUNDLE_FILE="$DIR/Debfile"
export PACMAN_BUNDLE_FILE="$DIR/Pacfile"
export CARGO_BUNDLE_FILE="$DIR/Cargofile"

HOSTNAME=$(hostname -f | awk -F. '{print $1}')

cargo_install() {
    local bundle_file=$1
    if [[ ! -f "$bundle_file" ]]; then
        return
    fi

    if ! command -v cargo &>/dev/null; then
        ansi --yellow "Cargo not found. Installing rustc and cargo..."
        if [[ "${OSTYPE:?}" == "debian"* ]]; then
            sudo apt-get install -y rustc cargo
        elif [[ "${OSTYPE:?}" == "arch"* ]]; then
            sudo pacman -S --noconfirm --needed rust
        fi
    fi

    ansi --green "Using $bundle_file bundle file"
    for pkg in $(grep -e '^[a-zA-Z]' "$bundle_file" | awk '{print $1}'); do
        if ! command -v "$pkg" &>/dev/null; then
            ansi --blue "Installing $pkg via cargo..."
            cargo install "$pkg"
        else
            ansi --blue "$pkg is already installed"
        fi
    done
}

if [[ "$OSTYPE" == "darwin"* ]]; then
	ansi --green "Using $HOMEBREW_BUNDLE_FILE bundle file"
	brew bundle
	exit 0
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
	if which apt-get &>/dev/null; then
		OSTYPE="debian"
	elif which pamac &>/dev/null; then
		OSTYPE="arch"
	fi
fi

# ask sudo upfront
sudo -v
if [[ "${OSTYPE:?}" == "debian"* ]]; then
        sudo apt-get update
        ansi --green "Using $DEBIAN_BUNDLE_FILE bundle file"
        sudo apt-get install -y $(grep -e '^[a-zA-Z]' "$DEBIAN_BUNDLE_FILE" | awk '{print $1}')

        if [[ -f "$DIR/Debfile.extra" ]]; then
            ansi --green "Using $DIR/Debfile.extra bundle file"
            sudo apt-get install -y $(grep -e '^[a-zA-Z]' "$DIR/Debfile.extra" | awk '{print $1}')
        fi

        if [[ -f "$DIR/Debfile.$HOSTNAME" ]]; then
            ansi --green "Using $DIR/Debfile.$HOSTNAME bundle file"
            sudo apt-get install -y $(grep -e '^[a-zA-Z]' "$DIR/Debfile.$HOSTNAME" | awk '{print $1}')
        fi

        # Configure Alternatives
        if [[ -f "$DIR/scripts/setup_alternatives.sh" ]]; then
            bash "$DIR/scripts/setup_alternatives.sh"
        fi
elif [[ "${OSTYPE:?}" == "arch"* ]]; then

	# ask sudo upfront
	sudo -v
	sudo pacman -Syy
	ansi --green "Using $PACMAN_BUNDLE_FILE bundle file"
	sudo pacman -S --noconfirm --needed - <"$PACMAN_BUNDLE_FILE"

	if [[ -f "$DIR/Pacfile.$HOSTNAME" ]]; then
		ansi --green "Using $DIR/Pacfile.$HOSTNAME bundle file"
		sudo pacman -S --noconfirm --needed - <"$DIR/Pacfile.$HOSTNAME"
	fi
fi

cargo_install "$CARGO_BUNDLE_FILE"
cargo_install "$CARGO_BUNDLE_FILE.$HOSTNAME"
