# =========================================================
# Completion
# =========================================================

# Homebrew ships completions for most formulae (helm, flux, kubectx, ...)
if [[ -n "$HOMEBREW_PREFIX" ]]; then
  fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)
fi

# ---------- Generated completions ----------
# Tools installed outside Homebrew (e.g. kubectl from Docker Desktop) have no
# completion file. Generate one into the cache instead of running
# `source <(kubectl completion zsh)` on every shell start (slow).
# It is regenerated automatically when the binary is updated.

_zcomp_dir="$XDG_CACHE_HOME/zsh/completions"
[[ -d "$_zcomp_dir" ]] || mkdir -p "$_zcomp_dir"
_zcomp_changed=0

_zcomp_gen() {  # _zcomp_gen <cmd> <args to print zsh completion...>
  local name=$1; shift
  local out="$_zcomp_dir/_$name"
  (( $+commands[$name] )) || { rm -f "$out"; return 0 }

  # Already provided by Homebrew or the system -> don't shadow it
  local -a existing=( ${^fpath}/_$name(N) )
  (( ${#existing} )) && { rm -f "$out"; return 0 }

  if [[ ! -s "$out" || "${commands[$name]}" -nt "$out" ]]; then
    "$name" "$@" >| "$out" 2>/dev/null && _zcomp_changed=1
  fi
}

_zcomp_gen kubectl  completion zsh
_zcomp_gen flux     completion zsh
_zcomp_gen helm     completion zsh
_zcomp_gen k9s      completion zsh
_zcomp_gen kustomize completion zsh

fpath=("$_zcomp_dir" $fpath)
unfunction _zcomp_gen

# ---------- compinit ----------
# Full security check at most once a day (or when a completion changed),
# otherwise use the cached dump — saves ~100ms per shell.
autoload -Uz compinit
_zcompdump="$XDG_CACHE_HOME/zsh/zcompdump"
_zcomp_stale=( $_zcompdump(N.mh+24) )  # non-empty if the dump is older than 24h
if (( _zcomp_changed )) || [[ ! -s "$_zcompdump" ]] || (( ${#_zcomp_stale} )); then
  compinit -d "$_zcompdump"
else
  compinit -C -d "$_zcompdump"
fi
unset _zcomp_changed _zcomp_dir _zcomp_stale

# Byte-compile the dump in the background for faster loading
{ [[ "$_zcompdump.zwc" -nt "$_zcompdump" ]] || zcompile "$_zcompdump" } &!

# ---------- bash-style completions ----------
# terraform only ships bash completion (az too, if not from the cask); zsh can load those via bashcompinit
autoload -Uz bashcompinit && bashcompinit

(( $+commands[terraform] )) && complete -o nospace -C "${commands[terraform]}" terraform

# The azure-cli cask ships a native _az; fall back to bash completion otherwise
if (( ! $+_comps[az] )); then
  for _az_comp in \
    "$HOMEBREW_PREFIX/etc/bash_completion.d/az" \
    "$HOMEBREW_PREFIX/etc/bash_completion.d/az.completion"; do
    [[ -r "$_az_comp" ]] && { source "$_az_comp"; break }
  done
fi
unset _az_comp _zcompdump

# ---------- Styles ----------

# Enable interactive completion menu selection
zstyle ':completion:*' menu select

# Make completion case-insensitive
# Example: "doc" can complete to "Documents"
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'  # lowercase input matches upper and lower

# Cache slow completers (kubectl resource lists, brew, ...)
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME/zsh/zcompcache"

# Colour file completions like ls
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
