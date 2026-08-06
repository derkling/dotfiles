# Shared Environment Variables (POSIX compatible)
# This file is sourced by Bash/Zsh and parsed by Fish.

if command -v nvim >/dev/null 2>&1; then
    export EDITOR="nvim"
    export VISUAL="nvim"
else
    export EDITOR="vim"
    export VISUAL="vim"
fi
export BROWSER="google-chrome"

export GO111MODULE=on

# Multi-Profile Loader:
# Load context-specific variables based on ~/.dotfiles_profile
# and the current short hostname.
export DOTFILES_HOSTNAME=$(hostname -f 2>/dev/null | awk -F. '{print $1}')
[ -z "$DOTFILES_HOSTNAME" ] && export DOTFILES_HOSTNAME=$(hostname 2>/dev/null | awk -F. '{print $1}')

if [ -f "$HOME/.dotfiles_profile" ]; then
    export DOTFILES_PROFILE=$(cat "$HOME/.dotfiles_profile" | head -n 1)
    for profile in $(cat "$HOME/.dotfiles_profile"); do
        if [ -f "$HOME/.config/shell/vars.$profile.sh" ]; then
            . "$HOME/.config/shell/vars.$profile.sh"
        fi
    done
fi

# Load hostname-specific variables
if [ -f "$HOME/.config/shell/vars.$DOTFILES_HOSTNAME.sh" ]; then
    . "$HOME/.config/shell/vars.$DOTFILES_HOSTNAME.sh"
fi
