# Kitty Terminal Configuration

A modern terminal emulator config using Catppuccin Macchiato theme with vim-inspired keybindings for a smooth transition from tmux.

## Features

- **Catppuccin Macchiato** color scheme - matches your other dotfiles
- **Vim-style navigation** - Cmd+H/J/K/L to move between windows
- **Split windows** - Cmd+D (horizontal) and Cmd+Shift+Alt+D (vertical)
- **Tab management** - Cmd+1-9 to jump to tabs, Cmd+] / Cmd+[ to navigate
- **Beautiful powerline tabs** with rounded style
- **System clipboard integration** for copy/paste
- **Scrollback search** with Cmd+F
- **Remote control enabled** for scripting

## Key Bindings

### Window Management
| Shortcut | Action |
|----------|--------|
| Cmd+N | New window |
| Cmd+W | Close window |
| Cmd+Enter | Toggle fullscreen |
| Cmd+Z | Maximize/restore current pane |

### Tabs
| Shortcut | Action |
|----------|--------|
| Cmd+T | New tab |
| Cmd+] | Next tab |
| Cmd+[ | Previous tab |
| Cmd+1-9 | Jump to tab 1-9 |

### Panes (Split Windows)
| Shortcut | Action |
|----------|--------|
| Cmd+D | Split horizontally |
| Cmd+Shift+Alt+D | Split vertically |
| Cmd+H/J/K/L | Navigate panes (vim style) |
| Cmd+Alt+H/J/K/L | Resize panes |

### Other
| Shortcut | Action |
|----------|--------|
| Cmd+K | Clear screen |
| Cmd+F | Open scrollback search |
| Cmd+, | Edit kitty config |
| Cmd+C/V | Copy/paste |
| Cmd+Shift+D | Open new window in current directory |

## Installation

1. Install Kitty: `brew install kitty`
2. The config will be automatically loaded from `~/.config/kitty/kitty.conf`
3. Optional: Set Kitty as default terminal in System Preferences
4. Reload config: Cmd+, then reload your shell

## Font Setup

This config uses **Meslo LG M Nerd Font**. Install it:
```bash
brew tap homebrew/cask-fonts
brew install font-meslo-lg-nerd-font
```

Or change `font_family` in the config to your preferred font.

## Comparison with Tmux

| Feature | Tmux | Kitty |
|---------|------|-------|
| Multiplexing | Full (windows survive terminal close) | Native windowing |
| Simple split windows | Ctrl+Space \| / - | Cmd+D / Cmd+Shift+Alt+D |
| Navigation | Ctrl+Space hjkl | Cmd+hjkl |
| Copy to clipboard | Ctrl+Space [ then v then y | Native or Cmd+C |
| Config reload | Ctrl+Space r | Cmd+, |

Kitty is simpler if you don't need persistent sessions, but you can still use tmux inside Kitty if needed.

## Tips

- **Multiple windows**: Use Cmd+N to open separate windows (not tabs) for different projects
- **Full search**: Cmd+F opens scrollback search - great for finding output
- **Integrate with shell**: Kitty's shell integration gives you better prompt info and jump-to-prompt features
- **Remote control**: Enable SSH with Kitty for synced sessions across machines

## Customization

Edit `~/.config/kitty/kitty.conf` to customize:
- Font size: change `font_size`
- Colors: Catppuccin themes available at [catppuccin/kitty](https://github.com/catppuccin/kitty)
- Keybindings: add/modify `map` commands

Use Cmd+, to quickly open and edit the config!
