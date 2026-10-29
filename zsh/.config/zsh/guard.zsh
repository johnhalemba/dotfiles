# =========================================================
# Production guards
# =========================================================
# Changing commands (kubectl delete/apply, helm upgrade, flux suspend,
# terraform apply/destroy, ...) against a context, workspace or directory
# whose name matches PROD_PATTERN must be confirmed by typing that name.
#
# Bypass for one command:  command kubectl ...   /   KUBE_GUARD=0 kubectl ...
# Turn off:                KUBE_GUARD=0 / TF_GUARD=0 in local.zsh

# "prod", "prd" or "production" as a separate word: aks-prod-weu, envs/prod, prd
# (but not "product"). Keep in sync with [[kubernetes.contexts]] in starship.toml.
: ${PROD_PATTERN:='(#i)(*[^a-z]|)(prod|prd|production)([^a-z]*|)'}

_prod_match() {
  setopt localoptions extendedglob
  [[ $1 == ${~PROD_PATTERN} ]]
}

_prod_confirm() {  # _prod_confirm <what> <name>
  local ans
  print -u2 -P "%F{red}%B!! $1 on PRODUCTION: ${2//\%/%%}%b%f"
  { : </dev/tty } 2>/dev/null || { print -u2 "Aborted: no terminal to confirm (use: command ${1%% *} ...)."; return 1 }
  read -r "ans?Type '$2' to continue: " </dev/tty
  [[ $ans == "$2" ]] || { print -u2 "Aborted."; return 1 }
}

# ---------- Kubernetes (kubectl, helm, flux) ----------

_kube_guard() {  # _kube_guard <context-flag> <verb-pattern> <args...>
  local ctxflag=$1 verbs=$2; shift 2
  (( ${KUBE_GUARD:-1} )) || return 0

  local a verb ctx skip
  for a in "$@"; do
    if [[ -n $skip ]]; then
      [[ $skip == ctx ]] && ctx=$a
      skip=
      continue
    fi
    case $a in
      $ctxflag)   skip=ctx ;;
      $ctxflag=*) ctx=${a#*=} ;;
      -n|--namespace|--kubeconfig|--cluster|--user|-s|--server|--as) skip=1 ;;
      -*) ;;
      *) [[ -z $verb ]] && verb=$a ;;
    esac
  done

  [[ $verb == ${~verbs} ]] || return 0
  : ${ctx:=$(command kubectl config current-context 2>/dev/null)}
  [[ -n $ctx ]] && _prod_match "$ctx" || return 0
  _prod_confirm "${funcstack[2]} $verb" "$ctx"
}

kubectl() {
  _kube_guard --context '(delete|apply|replace|patch|scale|drain|cordon|uncordon|edit|create|taint|run|expose|autoscale)' "$@" \
    && command kubectl "$@"
}

helm() {
  _kube_guard --kube-context '(install|upgrade|uninstall|delete|rollback)' "$@" \
    && command helm "$@"
}

flux() {
  _kube_guard --context '(delete|suspend|install|uninstall|bootstrap|create)' "$@" \
    && command flux "$@"
}

# ---------- Terraform ----------

terraform() {
  local a verb sub chdir=.
  for a in "$@"; do
    case $a in
      -chdir=*) chdir=${a#-chdir=} ;;
      -*) ;;
      *) if [[ -z $verb ]]; then verb=$a; elif [[ -z $sub ]]; then sub=$a; fi ;;
    esac
  done

  if (( ${TF_GUARD:-1} )) && {
       [[ $verb == (apply|destroy|import|taint|force-unlock) ]] ||
       [[ $verb == state && $sub == (rm|mv|push|replace-provider) ]]
     }; then
    local ws=$TF_WORKSPACE dir=${chdir:A}
    [[ -z $ws && -r $chdir/.terraform/environment ]] && ws=$(<"$chdir/.terraform/environment")
    : ${ws:=default}

    if _prod_match "$ws"; then
      _prod_confirm "terraform $verb (workspace)" "$ws" || return 1
    elif _prod_match "$dir"; then
      _prod_confirm "terraform $verb (directory ${dir/#$HOME/~})" "${dir:t}" || return 1
    fi
  fi

  command terraform "$@"
}
