# Environment configuration — loaded before config.nu

# Homebrew (Apple Silicon macOS)
if ("/opt/homebrew" | path exists) {
    $env.HOMEBREW_PREFIX = "/opt/homebrew"
    $env.HOMEBREW_CELLAR = "/opt/homebrew/Cellar"
    $env.HOMEBREW_REPOSITORY = "/opt/homebrew"
    $env.PATH = ($env.PATH | prepend ["/opt/homebrew/sbin", "/opt/homebrew/bin"])
}

# XDG base dirs
$env.XDG_CONFIG_HOME = $"($env.HOME)/.config"
$env.XDG_DATA_HOME = $"($env.HOME)/.local/share"
$env.XDG_CACHE_HOME = $"($env.HOME)/.cache"

$env.EDITOR = "nvim"
$env.VISUAL = "nvim"
$env.BAT_THEME = "Catppuccin Macchiato"
$env.BAT_STYLE = "numbers,changes"
$env.LESS = "-R --mouse"
$env.MANPAGER = "sh -c 'sed -u -e \"s/\\x1B\\[[0-9;]*m//g; s/.\\x08//g\" | bat -p -l man'"

$env.PATH = ($env.PATH | prepend $"($env.HOME)/.local/bin")
$env.PATH = ($env.PATH | append $"($env.HOME)/.lmstudio/bin")

# Git pager
if (which delta | is-not-empty) {
    $env.GIT_PAGER = "delta"
} else {
    $env.GIT_PAGER = "bat --plain --language=diff"
}

# fzf options (Catppuccin Macchiato)
$env.FZF_DEFAULT_OPTS = "--height=40% --layout=reverse --border --info=inline --prompt='  ' --pointer='>' --marker='*' --color=fg:#cad3f5,bg:#24273a,hl:#ed8796 --color=fg+:#cad3f5,bg+:#363a4f,hl+:#ed8796 --color=info:#c6a0f6,prompt:#f5bde6,pointer:#f4dbd6 --color=marker:#f4dbd6,spinner:#f5a97f,header:#8bd5ca,border:#6e738d --bind='ctrl-j:down,ctrl-k:up,ctrl-d:half-page-down,ctrl-u:half-page-up'"
$env.FZF_CTRL_T_OPTS = "--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
$env.FZF_ALT_C_OPTS = "--preview 'eza --color=always --icons=always --git --tree --level=1 {}'"

# Generate integration files once (only if missing). env.nu is evaluated before
# config.nu is parsed, so these exist by the time config.nu sources them.
# Delete the cache file to force a refresh after upgrading the underlying tool.
let cache_dir = $"($env.HOME)/.cache/nushell"
mkdir $cache_dir

let zoxide_cache = $"($cache_dir)/zoxide.nu"
if not ($zoxide_cache | path exists) {
    zoxide init nushell | save --force $zoxide_cache
}

# carapace: one completer for kubectl, terraform, helm, aws, gcloud, az, docker, …
# Falls back to zsh/fish/bash completion definitions for tools it doesn't cover.
$env.CARAPACE_BRIDGES = "zsh,fish,bash"
let carapace_cache = $"($cache_dir)/carapace.nu"
if not ($carapace_cache | path exists) {
    if (which carapace | is-not-empty) {
        carapace _carapace nushell | save --force $carapace_cache
    } else {
        # empty stub so config.nu can `source` it unconditionally without erroring
        "" | save --force $carapace_cache
    }
}
