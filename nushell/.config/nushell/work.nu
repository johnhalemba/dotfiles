# Work-specific configuration.
# NOTE: nushell `source` is parse-time, so this file is always loaded (even on
# the personal machine). The runtime env/PATH changes below are guarded by
# username; the aliases and commands are harmless to define everywhere.

if $env.USER? == "halemba.jj" {
    $env.PG_REPOS = $"($env.HOME)/PG_Repositories"
    $env.TMUX_SESSIONIZER_DIRS = $"($env.PG_REPOS):($env.HOME)/personal:($env.HOME)/repos:($env.HOME)/dotfiles"
    $env.SSH_AUTH_SOCK = $"($env.HOME)/Library/Containers/com.bitwarden.desktop/Data/.bitwarden-ssh-agent.sock"
    $env.PATH = ($env.PATH | prepend [
        $"($env.HOME)/.antigravity/antigravity/bin",
        "/opt/homebrew/opt/libpq/bin"
    ])
}

# Work aliases
alias repos = cd $"($env.HOME)/PG_Repositories"
alias kgy = kubectl get -o yaml
alias kaf = kubectl apply -f
alias kdf = kubectl delete -f
alias klogs = kubectl logs -f
alias kctx = kubectx
alias kns = kubens
alias kyq = yq eval

# Fuzzy cd into a work repo
def repo [] {
    let dir = (
        ls $env.PG_REPOS
        | where type == dir
        | get name
        | str join "\n"
        | ^fzf --header "Pick a repo" --preview 'eza --color=always --icons=always --git --tree --level=1 {}'
        | str trim
    )
    if ($dir | is-not-empty) {
        cd $dir
    }
}

# Fuzzy-pick a running pod
def kpod [] {
    kubectl get pods --no-headers
    | ^fzf --preview 'kubectl describe pod {1}'
    | awk '{print $1}'
    | str trim
}

# Exec into a fuzzy-picked pod
def kexec [shell: string = "sh"] {
    let pod = (kpod)
    if ($pod | is-not-empty) {
        kubectl exec -it $pod -- $shell
    }
}

# Tail logs of a fuzzy-picked pod
def klogf [] {
    let pod = (kpod)
    if ($pod | is-not-empty) {
        kubectl logs -f $pod
    }
}

# Validate YAML syntax
def yaml-lint [file: path] {
    try {
        yq eval '.' $file | ignore
        print $"✓ Valid YAML: ($file)"
    } catch {
        print $"✗ Invalid YAML: ($file)"
    }
}

# Completions for kubectl / terraform / helm / gcloud / az / docker come from
# carapace (set up in env.nu + config.nu). kubectl has no native nushell
# completion, and nushell can't conditionally `source` (it's parse-time), so the
# old per-tool source stubs were removed.
