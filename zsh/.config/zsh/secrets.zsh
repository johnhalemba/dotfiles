# =========================================================
# Secrets from the macOS Keychain / Linux Secret Service (libsecret)
# =========================================================
# Keep tokens and passwords out of files, .envrc and shell history:
#
#   secret-set ARM_CLIENT_SECRET                      # asks for the value, stores it in the keyring
#   secret ARM_CLIENT_SECRET                          # export it in this shell
#   withsecret ARM_CLIENT_SECRET -- terraform plan    # only for a single command
#   secret-ls / secret-rm NAME
#
# In an .envrc (direnv):  use_secret ARM_CLIENT_SECRET   (see direnv/direnvrc)

_SECRET_PREFIX="zsh-secret:"

# Backends. macOS: Keychain (`security`). Linux: Secret Service via `secret-tool`
# (libsecret; needs a running keyring such as gnome-keyring, started in ~/.xinitrc).
# Linux items carry the attributes  service=zsh-secret  name=NAME.
if [[ $OSTYPE == darwin* ]]; then
  _secret_lookup() { security find-generic-password -a "$USER" -s "$_SECRET_PREFIX$1" -w 2>/dev/null }
  # -w as the LAST argument makes `security` prompt for the value,
  # so it never appears on the command line or in history
  _secret_store()  { security add-generic-password -U -a "$USER" -s "$_SECRET_PREFIX$1" -l "$1 (zsh)" -w }
  _secret_delete() { security delete-generic-password -a "$USER" -s "$_SECRET_PREFIX$1" >/dev/null }
  _secret_list()   {
    security dump-keychain 2>/dev/null \
      | sed -n "s/.*\"svce\"<blob>=\"$_SECRET_PREFIX\(.*\)\"$/\1/p"
  }
else
  _secret_lookup() { secret-tool lookup service zsh-secret name "$1" 2>/dev/null }
  # secret-tool reads the value from the terminal, so it never lands in history
  _secret_store()  { secret-tool store --label="$1 (zsh)" service zsh-secret name "$1" }
  _secret_delete() { secret-tool clear service zsh-secret name "$1" }
  _secret_list()   {
    # only the attribute lines are kept, the secret values are dropped
    secret-tool search --all service zsh-secret 2>&1 | sed -n 's/^attribute\.name = //p'
  }
fi

_secret_get() {
  _secret_lookup "$1" \
    || { print -u2 "secret: '$1' not in the keyring (add it with: secret-set $1)"; return 1 }
}

secret-set() {
  [[ -n $1 ]] || { print -u2 "usage: secret-set NAME"; return 1 }
  _secret_store "$1"
}

secret() {
  (( $# )) || { print -u2 "usage: secret NAME..."; return 1 }
  local name value
  for name in "$@"; do
    value=$(_secret_get "$name") || return 1
    export "$name=$value"
  done
}

withsecret() {
  local -a names
  while (( $# )) && [[ $1 != -- ]]; do names+=("$1"); shift; done
  [[ $1 == -- ]] && shift
  (( $# && ${#names} )) || { print -u2 "usage: withsecret NAME... -- command"; return 1 }
  ( secret "${names[@]}" || exit 1; "$@" )
}

secret-rm() {
  [[ -n $1 ]] || { print -u2 "usage: secret-rm NAME"; return 1 }
  _secret_delete "$1" && print "removed $1"
}

secret-ls() {
  _secret_list | sort -u
}

_secret_names() {
  local -a names
  names=(${(f)"$(secret-ls)"})
  _describe 'secret' names
}
compdef _secret_names secret secret-rm
