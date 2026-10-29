# ~/.zshenv  (bootstrap — copy this file to your HOME as ~/.zshenv)
#
# macOS has no /etc/zsh/zshenv and editing /etc/zshenv needs sudo and can be
# overwritten by system updates, so we point zsh at ~/.config/zsh from here.
#
# zsh has already picked ~/.zshenv by the time ZDOTDIR is set, so
# $ZDOTDIR/.zshenv must be sourced explicitly. Every later file
# (.zprofile, .zshrc) is read from $ZDOTDIR automatically.

export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"

# Turn off Terminal.app per-window history (~/.zsh_sessions); it fights with SHARE_HISTORY
export SHELL_SESSIONS_DISABLE=1

[[ -r "$ZDOTDIR/.zshenv" ]] && source "$ZDOTDIR/.zshenv"
