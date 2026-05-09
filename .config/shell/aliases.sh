# Shared Aliases (POSIX compatible)
# This file is sourced by Bash/Zsh and parsed by Fish.

# MIBA / SSH
alias miba_destroy='gcertdestroy -f'
alias miba_policy_check='/google/bin/releases/miba-team/public/miba_policy_check'
alias miba_ssh_session='/google/src/head/depot/google3/security/ssh/miba/tools/miba_ssh_session'
alias miba_status='miba_ssh_session -a -- gcertstatus -format=miba'

# Utils
alias glow='glow -s ~/.config/glow/tokyo_night.json -w80 -p'
alias slabinfo="sudo cat /proc/slabinfo | sed 's/#//' | column -t"
alias yy='yazi'

# Host Shell & Command Access
# 'host' allows running a single command on the host (e.g., host rpm-ostree status)
# 'host-shell' starts a host shell (best used from a host terminal)
# 'bash-shell' starts a bash shell without transitioning to fish
alias host='flatpak-spawn --host'
alias host-shell='SKIP_TOOLBOX=1 fish'
alias bash-shell='SKIP_FISH=1 bash'

# Hostname-specific Aliases
[ -n "$DOTFILES_HOSTNAME" ] && [ -f "$HOME/.config/shell/aliases.$DOTFILES_HOSTNAME.sh" ] && . "$HOME/.config/shell/aliases.$DOTFILES_HOSTNAME.sh"
