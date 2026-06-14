"""
Work-specific xonsh configuration.
Sourced from rc.xsh only when USER == halemba.jj.
"""

import os
import subprocess

# ── Work paths ────────────────────────────────────────────────────────────────
$PG_REPOS              = $HOME + '/PG_Repositories'
$TMUX_SESSIONIZER_DIRS = f"{$PG_REPOS}:{$HOME}/personal:{$HOME}/repos:{$HOME}/dotfiles"
$SSH_AUTH_SOCK         = $HOME + '/Library/Containers/com.bitwarden.desktop/Data/.bitwarden-ssh-agent.sock'

$PATH.insert(0, $HOME + '/.antigravity/antigravity/bin')
$PATH.insert(0, '/opt/homebrew/opt/libpq/bin')

# ── Work aliases ──────────────────────────────────────────────────────────────
aliases['repos'] = 'cd $PG_REPOS'
aliases['kgy']   = 'kubectl get -o yaml'
aliases['kaf']   = 'kubectl apply -f'
aliases['kdf']   = 'kubectl delete -f'
aliases['klogs'] = 'kubectl logs -f'
aliases['kctx']  = 'kubectx'
aliases['kns']   = 'kubens'
aliases['kyq']   = 'yq eval'

# ── Fuzzy repo picker ─────────────────────────────────────────────────────────
def _repo(args, stdin=None):
    dirs = [d for d in os.listdir($PG_REPOS)
            if os.path.isdir(os.path.join($PG_REPOS, d))]
    result = subprocess.run(
        ['fzf', '--header', 'Pick a repo',
         '--preview', 'eza --color=always --icons=always --git --tree --level=1 {}'],
        input='\n'.join(sorted(dirs)), capture_output=True, text=True
    )
    chosen = result.stdout.strip()
    if chosen:
        cd @(os.path.join($PG_REPOS, chosen))
aliases['repo'] = _repo

# ── kubectl helpers ───────────────────────────────────────────────────────────
def _kpod(namespace=None):
    """Return a pod name chosen interactively via fzf."""
    ns_flag = ['-n', namespace] if namespace else []
    pods = $(kubectl get pods @(ns_flag) --no-headers)
    result = subprocess.run(
        ['fzf', '--preview', 'kubectl describe pod {1}'],
        input=pods, capture_output=True, text=True
    )
    line = result.stdout.strip()
    return line.split()[0] if line else None

def _kexec(args, stdin=None):
    """Exec into a fuzzy-picked pod."""
    shell = args[0] if args else 'sh'
    pod = _kpod()
    if pod:
        kubectl exec -it @(pod) -- @(shell)
aliases['kexec'] = _kexec

def _klogf(args, stdin=None):
    """Tail logs of a fuzzy-picked pod."""
    pod = _kpod()
    if pod:
        kubectl logs -f @(pod)
aliases['klogf'] = _klogf

# ── YAML lint ─────────────────────────────────────────────────────────────────
def _yaml_lint(args, stdin=None):
    if not args:
        print("Usage: yaml-lint <file>")
        return 1
    result = !(yq eval '.' @(args[0]))
    if result.returncode == 0:
        print(f"✓ Valid YAML: {args[0]}")
    else:
        print(f"✗ Invalid YAML: {args[0]}")
        return 1
aliases['yaml-lint'] = _yaml_lint

# ── kubectl completions ───────────────────────────────────────────────────────
# xonsh completion for kubectl via carapace (installed globally).
# carapace bridges kubectl completions automatically — nothing to configure.

# ── Google Cloud SDK ──────────────────────────────────────────────────────────
_gcloud_path = f"/Users/halemba.jj/google-cloud-sdk/path.bash.inc"
if os.path.exists(_gcloud_path):
    source-bash @(_gcloud_path)
del _gcloud_path

# ── conda ─────────────────────────────────────────────────────────────────────
# Run `conda init xonsh` once on the work machine.
# It will write an activation block into this file (or create
# ~/.config/xonsh/conda_init.xsh which you can source here).
