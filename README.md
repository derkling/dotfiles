# Dotfiles

Personal configuration files for Linux, Vim/Neovim, Git, and various shell tools.
Designed for **Fedora Sway Atomic** (Sericea) and **Debian/Ubuntu** systems.

## Why this setup?
- **Symlink-Free**: Managed as a **bare Git repository** (`~/.dotfiles`),
  avoiding the clutter of symlink managers.
- **Atomic-Ready**: Optimized for Fedora's immutable variants with automated
  host enrichment via **systemd-sysexts** and toolbox provisioning.
- **Privacy-First**: A **Layered Profile Strategy** keeps private tokens and
  identities out of the public Git history.
- **Single Source of Truth**: Shared shell logic and binaries ensure a consistent
  experience across Bash, Zsh, and Fish. Seamless host/toolbox integration via
  automatic wrapper scripts.

---

## Quick Start (Bootstrap)

Replicate this entire environment on a fresh installation with one command. It
configures `systemd-sysexts` for `git`, clones the repo, provisions system
packages via sysexts, and initializes the default toolbox.

```bash
curl -sL https://raw.githubusercontent.com/derkling/dotfiles/master/bootstrap.sh | bash
```

### Manual Installation
1. **Clone**: `git clone --no-checkout https://github.com/derkling/dotfiles.git $HOME/.dotfiles`
2. **Checkout**: `/usr/bin/git --git-dir=$HOME/.dotfiles --work-tree=$HOME checkout -f`
3. **Provision**: `make -C ~/.config bootstrap` (Detects OS and installs deps).

---

## Key Features

### 1. Layered Profile Strategy
Load different identities (e.g., `work`, `lab`) and hostname-specific settings
on top of the generic configuration.

- **Profiles**: Managed via `~/.dotfiles_profile`.
- **Hostnames**: Derived from the short hostname (first part of `hostname -f`).

| Subsystem | Tracked (Generic) | Profile-Specific | Hostname-Specific |
| :--- | :--- | :--- | :--- |
| **Git Config** | `~/.config/git/config` | `.../config.{profile}` | `.../config.{hostname}` |
| **Shell Vars** | `~/.config/shell/vars.sh` | `.../vars.{profile}.sh` | `.../vars.{hostname}.sh` |
| **Shell Aliases**| `~/.config/shell/aliases.sh` | N/A | `.../aliases.{hostname}.sh` |
| **SSH Config** | `~/.ssh/config` | `.../config.d/{profile}` | N/A |
| **Binaries** | `~/.local/bin/` | `~/.local/bin/{profile}/` | N/A |

### 2. Dependency Management (`Fedfiles`, `Debfile`, `Cargofile`)
Dependencies are tracked in specialized files in `~/.config/`. All files support
an optional `.{hostname}` suffix for machine-specific overrides:
- `Fedfile.system`: Host packages via `systemd-sysexts`.
- `Fedfile.toolbox`: Development tools for the default container.
- `Debfile` / `Pacfile`: Core packages for Debian/Ubuntu or Arch systems.
- `Cargofile`: Rust-based programs installed via `cargo`.


### 3. Automatic Toolbox & Host Integration
On Atomic systems:
- **Host -> Toolbox**: Running a command that is only in the toolbox (e.g.,
  `alacritty`, `yazi`) automatically executes `toolbox run <cmd>`.
- **Toolbox -> Host**: Running a command that is only on the host (e.g., `gh`,
  `tmux`) from within a toolbox container automatically executes
  `flatpak-spawn --host <cmd>`.
- **System Extensions Management**: Custom commands to manage `systemd-sysexts`:
  - `sysext_status`: Show active extensions and images.
  - `sysext_search [term]`: Search for available extensions (Official & Community).
  - `sysext_install <pkg>`: Download and activate a new extension.
  - `sysext_update [pkg]`: Update one or all extensions.
  - `sysext_uninstall <pkg>`: Remove an extension.
- **Teleport**: Spawning an interactive shell on the host automatically
  teleports you into the default `fedora-toolbox-44` (or current version). Use
  `exit` to return to the host shell.

---

## Customization & Extension

### 1. Adding New Packages
1. Add the tool name and an inline comment to the appropriate `Fedfile.*`,
   `Debfile`, or `Cargofile`.
2. Run `make -C ~/.config bootstrap` to apply changes.

### 2. Known Issues & Workarounds

#### NordVPN on Fedora Atomic
**Warning:** Version 4.5.0+ currently suffers from a packaging bug ("Invalid mode
2147500525") that prevents `rpm-ostree` from importing the RPM. You must use
version **4.3.1** or **3.18.5**.

1. **Install the Repository:**
   ```bash
   sudo rpm-ostree install \
       https://repo.nordvpn.com/yum/nordvpn/centos/noarch/Packages/n/nordvpn-release-1.0.0-1.noarch.rpm
   ```
2. **Install the Client (Pinned Version):**
   ```bash
   sudo rpm-ostree install \
       https://repo.nordvpn.com/yum/nordvpn/centos/x86_64/Packages/n/nordvpn-4.3.1-1.x86_64.rpm \
       https://repo.nordvpn.com/yum/nordvpn/centos/x86_64/Packages/n/nordvpn-gui-4.3.1-1.x86_64.rpm
   ```
3. **Post-Install Setup:**
   After rebooting, add your user to the group and enable the service:
   ```bash
   sudo usermod -aG nordvpn $USER
   sudo systemctl enable --now nordvpnd
   ```

### 3. Adding Shell Aliases
- **Global**: Add to `~/.config/shell/aliases.sh` (Shared by all shells).
- **Fish Specific**: Add a function to `~/.config/fish/functions/`.

### Profile-Specific Secrets
To add a private API key for the `work` profile:
1. Create `~/.config/shell/vars.work.sh`.
2. Add `export API_KEY="secret_value"`.
3. It will be sourced automatically but never committed.

---

## Subsystems

### Terminal & Editor
- **Alacritty**: GPU-accelerated terminal with Wayland support.
- **Neovim**: Modern setup using `lazy.nvim`. Features include a discoverable
  menu system via `which-key`, project-wide search, and modern LSP support.
  The first launch auto-installs all plugins.
- **Tmux**: Advanced terminal multiplexer with session persistence (via
  `tmux-resurrect`) and a discoverable
  [cheatsheet](.config/tmux/tmux-cheatsheet.md).
- **Yazi & Zathura**: Integrated CLI file management with PDF previews and
  lightweight viewing.

### SSH & Native `ssh-agent`

Public SSH client defaults live in `~/.ssh/config` (with local host overrides
in untracked `~/.ssh/config.d/*.conf`). Timed key caching (`AddKeysToAgent`)
uses a native OpenSSH user service (`~/.config/systemd/user/ssh-agent.service`)
and `~/.config/environment.d/ssh-agent.conf`.

On Fedora hosts (run outside `toolbx`), mask GNOME's `gcr-ssh-agent` and enable
the native service once:

```bash
systemctl --user mask gcr-ssh-agent.socket gcr-ssh-agent.service
systemctl --user daemon-reload
systemctl --user enable --now ssh-agent.service
```

### Power Management & Appearance (Sway)
- Use `$mod+Escape` to enter the system mode:
  - `l`: Lock screen
  - `s`: Suspend (Locks before suspending)
  - `h`: Hibernate (Locks before hibernating)
- **Wallpaper**: The lock screen background is refreshed from Picsum on every
  unlock (`refresh-lock-bg`). If you like a wallpaper, run `lock-bg-keep` to save
  it to `~/Pictures/Wallpapers/`.
- **Window Properties**: To find properties for `for_window` rules, run:
  `sleep 2; swaymsg -t get_tree | jq '.. | select(.type?) | select(.focused==true)'`

---

## Management

Use the `config` alias to manage your dotfiles:
```bash
config status
config add .bashrc
config commit -m "[Shell] Update bashrc"
config push
```

---
**Author:** Patrick Bellasi ([github.com/derkling](https://github.com/derkling))
