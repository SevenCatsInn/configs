#!/bin/bash

# Define backup directory
backup_dir="$HOME/configs/linux"

# Create backup directory if it doesn't exist

backup_item() {
    local source=$1
    local dest=$2
    if [ -e "$source" ]; then
        echo "Backing up $source to $dest"
		mkdir -p "$dest"
        if [ -d "$source" ] && [ -L "$source" ]; then
            echo "$source is a symlink, skipping backup."
        else
            cp -rf "$source" "$dest"
        fi
    else
        echo "Warning: $source does not exist, skipping..."
    fi
}

# Dump a dconf directory to a file.
# Restore with: dconf load <dconf_dir> < <file>
backup_dconf() {
    local dconf_dir=$1
    local dest=$2
    local data
    if ! command -v dconf >/dev/null || ! data=$(dconf dump "$dconf_dir"); then
        echo "Warning: could not read $dconf_dir, skipping..."
        return
    fi
    # For /org/gnome/shell/ keep only its own keys, not app grid layout, history, etc.
    if [ "$dconf_dir" = "/org/gnome/shell/" ]; then
        data=$(sed -n '/^\[\/\]$/,/^$/p' <<< "$data")
    fi
    # An empty dump means nothing was customised, or GNOME is not set up here
    if [ -n "$data" ]; then
        echo "Backing up $dconf_dir to $dest"
        mkdir -p "$(dirname "$dest")"
        printf '%s\n' "$data" > "$dest"
    fi
}

# Backup configurations
backup_item "$HOME/.oh-my-zsh/custom/aliases.zsh" "$backup_dir"
backup_item "$HOME/.oh-my-zsh/custom/themes/agnoster_custom.zsh-theme" "$backup_dir"
backup_item "$HOME/.config/nvim/init.lua" "$backup_dir"
backup_item "$HOME/.tmux.conf" "$backup_dir"
backup_item "$HOME/.zshrc" "$backup_dir"
backup_item "/etc/keyd/default.conf" "$backup_dir"
backup_item "$HOME/.vimrc" "$backup_dir"
backup_item "$HOME/.config/alacritty/alacritty.toml" "$backup_dir"
backup_item "$HOME/.config/kitty/kitty.conf" "$backup_dir"
backup_item "$HOME/.config/kitty/venv_launch.py" "$backup_dir"
backup_item "$HOME/.config/helix/config.toml" "$backup_dir/helix/"
backup_item "$HOME/.config/helix/languages.toml" "$backup_dir/helix/"
backup_item "$HOME/.config/sway" "$backup_dir/sway/"
backup_item "$HOME/.config/waybar" "$backup_dir/sway/"
backup_item "$HOME/.config/fuzzel" "$backup_dir/sway/"

# GNOME (Tiling Shell and other extensions, keybindings, desktop settings)
backup_dconf "/org/gnome/shell/" "$backup_dir/gnome/shell.ini"
backup_dconf "/org/gnome/shell/extensions/" "$backup_dir/gnome/extensions.ini"
backup_dconf "/org/gnome/shell/keybindings/" "$backup_dir/gnome/shell-keybindings.ini"
backup_dconf "/org/gnome/mutter/" "$backup_dir/gnome/mutter.ini"
backup_dconf "/org/gnome/desktop/wm/" "$backup_dir/gnome/wm.ini"
backup_dconf "/org/gnome/desktop/interface/" "$backup_dir/gnome/interface.ini"
backup_dconf "/org/gnome/desktop/input-sources/" "$backup_dir/gnome/input-sources.ini"
backup_dconf "/org/gnome/settings-daemon/plugins/media-keys/" "$backup_dir/gnome/media-keys.ini"


# Backup this script itself
script_path=$(readlink -f "$0")
backup_item "$script_path" "$backup_dir"

echo "Backup completed to $backup_dir"
