# =========================================================
# Keybindings
# =========================================================

# Cursor shape per vi mode
ZVM_INSERT_MODE_CURSOR=$ZVM_CURSOR_BEAM
ZVM_NORMAL_MODE_CURSOR=$ZVM_CURSOR_BLOCK
ZVM_VISUAL_MODE_CURSOR=$ZVM_CURSOR_BLOCK

# Disable command mode line highlight
ZVM_VI_HIGHLIGHT_BACKGROUND=none
ZVM_VI_HIGHLIGHT_FOREGROUND=none
ZVM_VI_HIGHLIGHT_EXTRASTYLE=none

_custom_bindings() {
  # Ctrl+Right / Ctrl+Left -> word jumps (Ctrl+arrows are taken by Mission
  # Control by default on macOS, so Option+arrows are bound as well)
  bindkey '^[[1;5C' forward-word    # Ctrl+Right
  bindkey '^[[1;5D' backward-word   # Ctrl+Left
  bindkey '^[[1;3C' forward-word    # Option+Right (iTerm2 / Ghostty)
  bindkey '^[[1;3D' backward-word   # Option+Left
  bindkey '^[f'     forward-word    # Option+Right (Terminal.app, "Use Option as Meta")
  bindkey '^[b'     backward-word   # Option+Left

  # Ctrl+F -> fzf file picker (no hidden files)
  bindkey '^F' _fzf_file_no_hidden

  # Ctrl+\ -> toggle autosuggestions (useful for screen recordings)
  bindkey '^\' autosuggest-toggle

  # Up/Down -> history search by substring (normal and application cursor mode)
  bindkey '^[[A' history-substring-search-up
  bindkey '^[[B' history-substring-search-down
  bindkey '^[OA' history-substring-search-up
  bindkey '^[OB' history-substring-search-down

  # Tab -> fzf-tab
  zle -l fzf-tab-complete >/dev/null && bindkey '^I' fzf-tab-complete

  # Re-apply fzf widgets (zsh-vi-mode resets bindings on init)
  if zle -l fzf-history-widget >/dev/null; then
    bindkey '^R' fzf-history-widget
    bindkey '^T' fzf-file-widget
    bindkey '\ec' fzf-cd-widget     # Alt+C
  fi
}

# zsh-vi-mode resets all bindings on init, so custom bindings
# must be registered via this hook to survive.
zvm_after_init() { _custom_bindings }
