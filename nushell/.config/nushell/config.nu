# Main Nushell configuration

# Aliases
alias cat = bat
alias vim = nvim
alias c = clear
alias glog = git log --oneline --graph --decorate --all
alias lg = lazygit

# Multi-step git commands (aliases can't chain, use def)
def gwip [] {
    git add -A
    git commit -m "wip"
}

# Fuzzy checkout a git branch
def gcof [] {
    let branch = (
        git branch --all --sort=-committerdate
        | lines
        | where {|b| not ($b | str contains "HEAD") }
        | each {|b| $b | str trim }
        | str join "\n"
        | ^fzf
        | str trim
        | str replace --regex '^remotes/origin/' ''
    )
    if ($branch | is-not-empty) {
        git checkout $branch
    }
}

# Fuzzy search git log and copy commit hash to clipboard
def gfl [] {
    let line = (
        git log --oneline --graph --color=always --all
        | ^fzf --ansi
        | str trim
    )
    if ($line | is-not-empty) {
        let hash = ($line | awk '{print $2}' | str trim)
        if ($hash | is-not-empty) {
            $hash | pbcopy
            print "Commit hash copied to clipboard"
        }
    }
}

# Shell integrations
source ~/.cache/nushell/zoxide.nu
# Completions for kubectl, terraform, helm, aws, gcloud, az, docker, …
# (empty stub if carapace isn't installed — see env.nu)
source ~/.cache/nushell/carapace.nu

# Minimal native prompt: cwd + git branch (no external prompt process)
def create_left_prompt [] {
    let dir = ($env.PWD | str replace $env.HOME "~")
    # `complete` captures git's output (and swallows its stderr in non-repos)
    let branch = (git branch --show-current | complete | get stdout | str trim)
    let git = if ($branch | is-empty) { "" } else { $" (ansi magenta)($branch)(ansi reset)" }
    $"(ansi blue)($dir)(ansi reset)($git)"
}
$env.PROMPT_COMMAND = {|| create_left_prompt }
$env.PROMPT_COMMAND_RIGHT = ""
$env.PROMPT_INDICATOR = $"\n(ansi green)❯ (ansi reset)"

# Work config — `source` is parse-time in nushell, so this always loads.
# work.nu guards its own runtime effects (paths/env) by username internally.
source ~/.config/nushell/work.nu

# tmux auto-attach (skip in nested tmux, VS Code, or non-interactive)
if $nu.is-interactive and (which tmux | is-not-empty) and (not ("TMUX" in $env)) and (not ("VSCODE_PID" in $env)) and (($env.TERM_PROGRAM? | default "") != "vscode") {
    try {
        tmux attach -t default
    } catch {
        tmux new-session -s default
    }
}

# Fastfetch
if $nu.is-interactive and (which fastfetch | is-not-empty) {
    fastfetch
}
