"""
Personal xonsh configuration.

xonsh is Python-first: every line is either a shell command or valid Python.
Use $VAR for env vars, aliases['x'] = '...' for aliases, and regular Python
for anything complex. Shell commands run inline — no quoting ceremony needed.
"""

import importlib.util
import os
import subprocess

# ── Homebrew ────────────────────────────────────────────────────────────────
if os.path.exists('/opt/homebrew/bin/brew'):
    # Inject brew env vars into xonsh's environment
    _brew_out = subprocess.run(
        ['/opt/homebrew/bin/brew', 'shellenv'],
        capture_output=True, text=True
    ).stdout
    for _brew_line in _brew_out.splitlines():
        if _brew_line.startswith('export '):
            _brew_k, _, _brew_v = _brew_line[7:].partition('=')
            # strip surrounding quotes and trailing semicolon
            _brew_v = _brew_v.strip().strip('"').rstrip(';')
            os.environ[_brew_k] = _brew_v.replace('${PATH}', os.environ.get('PATH', ''))

# ── XDG ─────────────────────────────────────────────────────────────────────
$XDG_CONFIG_HOME = $HOME + '/.config'
$XDG_DATA_HOME   = $HOME + '/.local/share'
$XDG_CACHE_HOME  = $HOME + '/.cache'

# ── Environment ─────────────────────────────────────────────────────────────
$EDITOR  = 'nvim'
$VISUAL  = 'nvim'
$LESS    = '-R --mouse'
$MANPAGER = "sh -c 'sed -u -e \"s/\\x1B\\[[0-9;]*m//g; s/.\\x08//g\" | bat -p -l man'"

$BAT_THEME = 'Catppuccin Macchiato'
$BAT_STYLE = 'numbers,changes'

$PATH.insert(0, $HOME + '/.local/bin')
$PATH.append($HOME + '/.lmstudio/bin')

if !(which delta).returncode == 0:
    $GIT_PAGER = 'delta'
else:
    $GIT_PAGER = 'bat --plain --language=diff'

# fzf (Catppuccin Macchiato)
$FZF_DEFAULT_OPTS = (
    "--height=40% --layout=reverse --border --info=inline "
    "--prompt='  ' --pointer='>' --marker='*' "
    "--color=fg:#cad3f5,bg:#24273a,hl:#ed8796 "
    "--color=fg+:#cad3f5,bg+:#363a4f,hl+:#ed8796 "
    "--color=info:#c6a0f6,prompt:#f5bde6,pointer:#f4dbd6 "
    "--color=marker:#f4dbd6,spinner:#f5a97f,header:#8bd5ca,border:#6e738d "
    "--bind='ctrl-j:down,ctrl-k:up,ctrl-d:half-page-down,ctrl-u:half-page-up'"
)
$FZF_CTRL_T_OPTS = "--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
$FZF_ALT_C_OPTS  = "--preview 'eza --color=always --icons=always --git --tree --level=1 {}'"

# ── Aliases ──────────────────────────────────────────────────────────────────
aliases['ls']   = 'eza --color=always --icons=always --git --group-directories-first'
aliases['ll']   = 'eza -la --icons=always --git --header --group-directories-first'
aliases['lt']   = 'eza --tree --icons=always --git --level=2 --group-directories-first'
aliases['lr']   = 'eza -la --icons=always --git --sort=modified'
aliases['cat']  = 'bat'
aliases['vim']  = 'nvim'
aliases['c']    = 'clear'
aliases['glog'] = 'git log --oneline --graph --decorate --all'
aliases['lg']   = 'lazygit'

# ── Python-backed commands ───────────────────────────────────────────────────
# These need Python because they're multi-step or interactive.

def _gwip(args, stdin=None):
    git add -A
    git commit -m "wip"
aliases['gwip'] = _gwip

def _gcof(args, stdin=None):
    """Fuzzy checkout a git branch."""
    raw = $(git branch --all --sort=-committerdate).strip().splitlines()
    branches = [b.strip().lstrip('* ') for b in raw if 'HEAD' not in b]
    result = subprocess.run(['fzf'], input='\n'.join(branches),
                            capture_output=True, text=True)
    branch = result.stdout.strip().replace('remotes/origin/', '')
    if branch:
        git checkout @(branch)
aliases['gcof'] = _gcof

def _gfl(args, stdin=None):
    """Fuzzy search git log and copy commit hash to clipboard."""
    log = $(git log --oneline --graph --color=always --all)
    result = subprocess.run(['fzf', '--ansi'], input=log,
                            capture_output=True, text=True)
    line = result.stdout.strip()
    if line:
        # strip graph decoration — hash is first word-like token
        parts = [p for p in line.split() if p and p not in ('*', '|', '\\', '/')]
        if parts:
            subprocess.run(['pbcopy'], input=parts[0], text=True)
            print("Commit hash copied to clipboard")
aliases['gfl'] = _gfl

# ── Prompt ───────────────────────────────────────────────────────────────────
# Color tokens ({BOLD_BLUE} etc.) only work directly in $PROMPT, not in field
# return values. So we define branch_part as plain text (" main" or ""), and
# color it by wrapping {branch_part} with color tokens in the $PROMPT string.
def _branch_part():
    try:
        b = $(git branch --show-current 2>/dev/null).strip()
        return (' ' + b) if b else ''
    except:
        return ''

$PROMPT_FIELDS['branch_part'] = _branch_part
$PROMPT = '{BLUE}{cwd}{INTENSE_PURPLE}{branch_part}{RESET} {GREEN}❯{RESET} '
$RIGHT_PROMPT = ''

# ── Xontribs ─────────────────────────────────────────────────────────────────
# Install with: pip install xontrib-zoxide xontrib-fzf-widgets
if importlib.util.find_spec('xontrib.zoxide'):
    xontrib load zoxide
else:
    # Fallback: plain zoxide alias so `z` still works without the xontrib
    def _z(args, stdin=None):
        dest = $(zoxide query --exclude $PWD @(args)).strip()
        if dest:
            cd @(dest)
    aliases['z'] = _z
    aliases['zi'] = 'zoxide query -i'

if importlib.util.find_spec('xontrib.fzf-widgets') or any(
    os.path.exists(os.path.join(p, 'xontrib', 'fzf-widgets.xsh'))
    for p in __import__('site').getsitepackages()
):
    xontrib load fzf-widgets

# ── VS Code integration ───────────────────────────────────────────────────────
if os.environ.get('TERM_PROGRAM') == 'vscode':
    for _code_bin in ('code-insiders', 'code'):
        _int = subprocess.run(
            [_code_bin, '--locate-shell-integration-path', 'bash'],
            capture_output=True, text=True
        )
        if _int.returncode == 0 and _int.stdout.strip():
            source-bash @(_int.stdout.strip())
            break
    del _code_bin, _int

# ── tmux auto-attach ──────────────────────────────────────────────────────────
if ($XONSH_INTERACTIVE and
        not 'TMUX' in ${...} and
        not 'VSCODE_PID' in ${...} and
        os.environ.get('TERM_PROGRAM') != 'vscode'):
    if !(which tmux).returncode == 0:
        if !(tmux attach -t default).returncode != 0:
            tmux new-session -s default

# ── Work config ───────────────────────────────────────────────────────────────
_work_rc = $XDG_CONFIG_HOME + '/xonsh/work.xsh'
if os.path.exists(_work_rc) and os.environ.get('USER') == 'halemba.jj':
    source @(_work_rc)
del _work_rc

# ── Fastfetch ─────────────────────────────────────────────────────────────────
if $XONSH_INTERACTIVE:
    fastfetch
