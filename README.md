# Starship Configuration (Catppuccin Edition)

Minimal [Starship](https://starship.rs) prompt configuration using the [Catppuccin](https://github.com/catppuccin/starship) color palette (default: `catppuccin_mocha`).

## One-Line Install

Installs Starship (if missing), deploys `starship.toml` to `~/.config/starship.toml`, and enables Starship in `~/.bashrc` / `~/.zshrc`:

```bash
curl -fsSL https://raw.githubusercontent.com/osiic/starship/main/install.sh | bash
```

Config-only deploy (skip installing the `starship` binary):

```bash
curl -fsSL https://raw.githubusercontent.com/osiic/starship/main/install.sh | bash -s -- --config-only
```

## Structure

```text
.
├── starship.toml    # Prompt config + all 4 Catppuccin palettes
├── install.sh       # Standalone installer & shell init helper
└── README.md
```

## Switching Catppuccin Flavor

`starship.toml` includes all four Catppuccin palettes (`catppuccin_mocha`, `catppuccin_macchiato`, `catppuccin_frappe`, `catppuccin_latte`). To switch, change line 2 in `starship.toml`:

```toml
palette = "catppuccin_mocha"
```

## Manual Install / GNU Stow

```bash
# 1. Install Starship (Arch Linux)
sudo pacman -S --needed starship

# 2. Link or copy starship.toml to ~/.config/starship.toml
mkdir -p ~/.config
cp starship.toml ~/.config/starship.toml

# 3. Enable in your shell
echo 'eval "$(starship init bash)"' >> ~/.bashrc   # for Bash
echo 'eval "$(starship init zsh)"'  >> ~/.zshrc    # for Zsh
```

> Requires a Nerd Font (such as **JetBrainsMono Nerd Font**) for the prompt glyph (`󰄛`).

## Credits

- [Starship](https://starship.rs)
- [Catppuccin for Starship](https://github.com/catppuccin/starship)
