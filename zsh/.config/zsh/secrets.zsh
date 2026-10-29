# =========================================================
# Secrets from the macOS Keychain
# =========================================================
# Keep tokens and passwords out of files, .envrc and shell history:
#
#   secret-set ARM_CLIENT_SECRET                      # asks for the value, stores it in Keychain
#   secret ARM_CLIENT_SECRET                          # export it in this shell
#   withsecret ARM_CLIENT_SECRET -- terraform plan    # only for a single command
#   secret-ls / secret-rm NAME
#
# In an .envrc (direnv):  use_secret ARM_CLIENT_SECRET   (see direnv/direnvrc)

_SECRET_PREFIX="zsh-secret:"

_secret_get() {
  security find-generic-password -a "$USER" -s "$_SECRET_PREFIX$1" -w 2>/dev/null \
    || { print -u2 "secret: '$1' not in Keychain (add it with: secret-set $1)"; return 1 }
}

secret-set() {
  [[ -n $1 ]] || { print -u2 "usage: secret-set NAME"; return 1 }
  # -w as the LAST argument makes `security` prompt for the value,
  # so it never appears on the command line or in history
  security add-generic-password -U -a "$USER" -s "$_SECRET_PREFIX$1" -l "$1 (zsh)" -w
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
  security delete-generic-password -a "$USER" -s "$_SECRET_PREFIX$1" >/dev/null && print "removed $1"
}

secret-ls() {
  security dump-keychain 2>/dev/null \
    | sed -n "s/.*\"svce\"<blob>=\"$_SECRET_PREFIX\(.*\)\"$/\1/p" | sort -u
}

_secret_names() {
  local -a names
  names=(${(f)"$(secret-ls)"})
  _describe 'secret' names
}
compdef _secret_names secret secret-rm
