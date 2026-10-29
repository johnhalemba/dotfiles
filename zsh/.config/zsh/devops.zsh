# =========================================================
# Kubernetes
# =========================================================

alias k='kubectl'
alias kg='kubectl get'
alias kgp='kubectl get pods'
alias kgpa='kubectl get pods -A'
alias kgs='kubectl get svc'
alias kgn='kubectl get nodes -o wide'
alias kga='kubectl get all'
alias kd='kubectl describe'
alias kl='kubectl logs -f --tail=200'
alias kex='kubectl exec -it'
alias kaf='kubectl apply -f'
alias kdf='kubectl diff -f'
alias kev='kubectl get events --sort-by=.lastTimestamp'
alias kgy='kubectl get -o yaml'

# Context / namespace switching (kubectx + kubens, interactive with fzf)
alias kc='kubectx'
alias kn='kubens'

# ---------- Per-window kubeconfig ----------
# Every shell works on its own copy of the kubeconfig, so `kc`/`kn` in one
# window never changes the cluster another window talks to.
# KUBE_ORIG_CONFIG points at the real file(s); `kreload` re-reads them,
# e.g. after a cluster was added in another window.
# Disable with KUBE_ISOLATE=0 in .zshenv.

_kube_tmpdir="${TMPDIR:-/tmp}/zsh-kube"

_kube_isolate() {
  (( ${KUBE_ISOLATE:-1} )) || return 0
  : ${KUBE_ORIG_CONFIG:=${KUBECONFIG:-$HOME/.kube/config}}
  export KUBE_ORIG_CONFIG

  # Copy from the parent shell's copy (keeps its context) if it still exists
  local src=$KUBE_ORIG_CONFIG
  [[ -n $KUBECONFIG && -r ${KUBECONFIG%%:*} ]] && src=$KUBECONFIG
  [[ -r ${src%%:*} ]] || { [[ $KUBECONFIG == $_kube_tmpdir/* ]] && unset KUBECONFIG; return 0 }

  mkdir -p -m 700 "$_kube_tmpdir"
  rm -f "$_kube_tmpdir"/config.*(N.mh+168)  # copies left by crashed shells

  _kube_file=$(mktemp "$_kube_tmpdir/config.XXXXXX") || return 0
  if [[ $src == *:* ]]; then
    KUBECONFIG=$src command kubectl config view --flatten --raw >| "$_kube_file" 2>/dev/null
  else
    command cp -f "$src" "$_kube_file"
  fi || { rm -f "$_kube_file"; _kube_file=; return 0 }

  export KUBECONFIG=$_kube_file
  autoload -Uz add-zsh-hook
  add-zsh-hook zshexit _kube_cleanup
}

_kube_cleanup() { [[ -n $_kube_file ]] && rm -f "$_kube_file" }

# Re-read the real kubeconfig: kreload [context-to-switch-to]
kreload() {
  local ctx=${1:-$(command kubectl config current-context 2>/dev/null)}
  _kube_cleanup
  _kube_file=
  export KUBECONFIG=$KUBE_ORIG_CONFIG
  _kube_isolate
  [[ -n $ctx ]] && command kubectl config use-context "$ctx" >/dev/null 2>&1
  kwho
}

# Show current context and namespace
kwho() {
  echo "context:   $(kubectl config current-context 2>/dev/null)"
  echo "namespace: $(kubectl config view --minify -o jsonpath='{..namespace}' 2>/dev/null || echo default)"
}

# Pick a pod with fzf and open a shell in it: ksh [namespace]
ksh() {
  local ns=${1:+-n $1}
  local pod
  pod=$(kubectl get pods ${=ns} --no-headers -o custom-columns=:metadata.name | fzf --prompt='pod> ') || return
  kubectl exec -it ${=ns} "$pod" -- sh -c 'command -v bash >/dev/null && exec bash || exec sh'
}

# Pick a pod with fzf and follow its logs: klf [namespace]
klf() {
  local ns=${1:+-n $1}
  local pod
  pod=$(kubectl get pods ${=ns} --no-headers -o custom-columns=:metadata.name | fzf --prompt='logs> ') || return
  kubectl logs -f --tail=200 --all-containers ${=ns} "$pod"
}

# Decode all keys of a Secret: ksecret <name> [namespace]
ksecret() {
  kubectl get secret "$1" ${2:+-n $2} -o json | jq -r '.data | map_values(@base64d)'
}

# ---------- krew plugins (list in $ZDOTDIR/krew-plugins) ----------
alias kneat='kubectl neat'
alias ktree='kubectl tree'
alias kalloc='kubectl view-allocations'

# YAML without managedFields, status, uid, ...: kgyn deploy my-app
kgyn() { kubectl get -o yaml "$@" | kubectl neat }

# Install every plugin listed in krew-plugins
krew-sync() {
  command kubectl krew update && command kubectl krew install ${(f)"$(grep -v '^#' "$ZDOTDIR/krew-plugins")"}
}

# =========================================================
# Helm
# =========================================================

alias h='helm'
alias hl='helm list -A'

# =========================================================
# Flux
# =========================================================

alias fga='flux get all -A'
alias fgk='flux get kustomizations -A'
alias fgh='flux get helmreleases -A'
alias fgs='flux get sources all -A'
alias fev='flux events -A'
alias flg='flux logs -A --follow --tail=50'
alias fck='flux check'
alias frk='flux reconcile kustomization --with-source'
alias frh='flux reconcile helmrelease --with-source'
alias ftree='flux tree kustomization flux-system'

# Pull latest from git and reconcile the root kustomization
fsync() {
  flux reconcile source git flux-system && flux reconcile kustomization flux-system
}

# =========================================================
# Terraform
# =========================================================

# Providers are cached here (TF_PLUGIN_CACHE_DIR is set in .zshenv)
[[ -d "$TF_PLUGIN_CACHE_DIR" ]] || mkdir -p "$TF_PLUGIN_CACHE_DIR"

alias tf='terraform'
alias tfi='terraform init'
alias tfiu='terraform init -upgrade'
alias tfv='terraform validate'
alias tff='terraform fmt -recursive'
alias tfp='terraform plan'
alias tfpo='terraform plan -out=tfplan'  # then: tfat
alias tfa='terraform apply'               # still asks for confirmation
alias tfat='terraform apply tfplan'
alias tfo='terraform output'
alias tfs='terraform state list'
alias tfw='terraform workspace'

# terraform completion also for the tf alias
(( $+commands[terraform] )) && complete -o nospace -C "${commands[terraform]}" tf

# =========================================================
# Azure
# =========================================================

# Show the active subscription and identity
azwho() {
  az account show --query '{subscription:name, id:id, tenant:tenantId, user:user.name}' -o table
}

# Pick a subscription with fzf
azsub() {
  local sub
  sub=$(az account list --query '[].[name, id]' -o tsv | fzf --prompt='subscription> ' --with-nth=1 --delimiter=$'\t') || return
  az account set --subscription "${sub##*$'\t'}" && azwho
}

# Pick an AKS cluster with fzf and fetch its kubeconfig (+ kubelogin for Entra ID clusters).
# Writes to the real kubeconfig (so every new window sees the cluster) and
# switches only this window to it.
aksget() {
  local row name rg ctx
  local real=${${KUBE_ORIG_CONFIG:-$HOME/.kube/config}%%:*}
  row=$(az aks list --query '[].[name, resourceGroup]' -o tsv | fzf --prompt='aks> ') || return
  name=${row%%$'\t'*}
  rg=${row##*$'\t'}
  mkdir -p "${real:h}"
  az aks get-credentials --name "$name" --resource-group "$rg" --file "$real" --overwrite-existing || return
  (( $+commands[kubelogin] )) && kubelogin convert-kubeconfig -l azurecli --kubeconfig "$real"
  ctx=$(KUBECONFIG=$real command kubectl config current-context 2>/dev/null)
  kreload "$ctx"
}
