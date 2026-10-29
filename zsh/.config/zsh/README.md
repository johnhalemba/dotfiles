# zsh (macOS + DevOps)

Na bazie [radleylewis/zsh](https://github.com/radleylewis/zsh), przerobione pod macOS
i pracę z kubectl, Flux, Helm, Terraform i Azure CLI.

## Co zmieniłem względem oryginału

| Obszar | Zmiana |
|---|---|
| Start na macOS | `~/.zshenv` w HOME zamiast `/etc/zsh/zshenv` (tego pliku nie ma na macOS) |
| PATH | Przeniesiony do `.zprofile` — macOS `path_helper` psuł kolejność z `.zshenv` |
| Homebrew | `brew shellenv` + jego katalog z uzupełnianiem w `fpath` |
| Uzupełnianie | kubectl, flux, helm, k9s, kustomize generowane do cache (odświeżają się po aktualizacji narzędzia); terraform i az przez `bashcompinit`; `compinit` z cache (start ~0,1 s) |
| Prompt | Kontekst k8s + namespace i subskrypcja Azure po prawej, **kontekst `prod` na czerwono**, workspace Terraform, czas długich komend |
| Historia | Komendy z `password=`, `secret=`, `token=` itd. nie trafiają do historii; spacja na początku = nie zapisuj |
| Klawisze | Option+←/→ (Ctrl+strzałki zajmuje Mission Control), fzf Ctrl+T/Alt+C działają też z vi-mode, vi-mode można wyłączyć (`ZSH_VI_MODE=0` w `.zshrc`) |
| Usunięte | `grep=rg` (inne flagi — psuło wklejane komendy), alias `stream` (tylko Linux) |
| Nowe | `devops.zsh` (aliasy i funkcje), `guard.zsh`, `secrets.zsh`, `Brewfile`, `local.zsh.example` |

## Instalacja

Całość instaluje `~/dotfiles/install.sh` (Brewfile, symlinki przez stow, w tym
`~/.zshenv` i `~/.config/direnv`). Potem jednorazowo:

```sh
krew-sync                              # pluginy kubectl z pliku krew-plugins
tenv tf install latest && tenv tf use latest
```

Delta i reszta ustawień gita są w pakiecie `git` (`~/.config/git/config`).

Potem w terminalu ustaw czcionkę **JetBrainsMono Nerd Font** i otwórz nowe okno.
Wtyczki pobiorą się same przy pierwszym starcie. Aktualizacja: `zplugin-update`.

## Bezpieczeństwo

**Osobny kubeconfig w każdym oknie.** Każde okno dostaje własną kopię kubeconfig
(w `$TMPDIR/zsh-kube`, usuwaną przy zamknięciu), więc `kc`/`kn` w jednym oknie
nie zmienia klastra w innym. Prawdziwy plik jest w `$KUBE_ORIG_CONFIG`.
`kreload` wczytuje go ponownie (np. po dodaniu klastra w innym oknie);
`aksget` zapisuje nowy klaster do prawdziwego pliku i przełącza tylko bieżące okno.
Wyłączenie: `KUBE_ISOLATE=0`.

**Potwierdzanie zmian na produkcji** (`guard.zsh`). Gdy kontekst, workspace albo
katalog ma w nazwie słowo `prod`, `prd` lub `production` (ale nie np. `product`),
trzeba wpisać jego nazwę przed:

- `kubectl delete/apply/replace/patch/scale/drain/cordon/edit/create/...`
- `helm install/upgrade/uninstall/rollback`
- `flux delete/suspend/install/uninstall/bootstrap/create`
- `terraform apply/destroy/import/taint/force-unlock`, `terraform state rm/mv/push`

Ominięcie jednorazowe: `command kubectl ...`. Wyłączenie: `KUBE_GUARD=0` / `TF_GUARD=0`.
Własny wzorzec: `PROD_PATTERN` w `local.zsh` (i `[[kubernetes.contexts]]` w `starship.toml`).

**Sekrety w Keychain** (`secrets.zsh`), wartość nigdy nie trafia do historii ani plików:

```sh
secret-set ARM_CLIENT_SECRET                      # pyta o wartość
secret ARM_CLIENT_SECRET                          # export w tym oknie
withsecret ARM_CLIENT_SECRET -- terraform plan    # tylko dla jednej komendy
secret-ls ; secret-rm ARM_CLIENT_SECRET
```

## direnv

`.envrc` w katalogu projektu ładuje się po wejściu i znika po wyjściu
(za pierwszym razem: `direnv allow`). Dodatkowe funkcje z `~/.config/direnv/direnvrc`:

```sh
# .envrc
use_az_subscription "My Dev Subscription"   # ARM_SUBSCRIPTION_ID dla Terraform
use_kube_context aks-dev-weu                 # przełącza kontekst w tym oknie
use_secret ARM_CLIENT_SECRET                 # z Keychain
export TF_WORKSPACE=dev
```

## Terraform przez tenv

`terraform` pochodzi z `tenv`: wersja wybiera się sama na podstawie `.terraform-version`
lub `required_version` w repo i pobiera przy pierwszym użyciu (`TENV_AUTO_INSTALL=true`).
Ręcznie: `tenv tf list`, `tenv tf install 1.9.8`, `tenv tf use 1.9.8`.

## Skróty DevOps

**Kubernetes**: `k`, `kg`, `kgp`, `kgpa`, `kd`, `kl`, `kex`, `kaf`, `kdf`, `kev`, `kgy`,
`kc` (kubectx), `kn` (kubens), `kwho`, `ksh [ns]` (shell w podzie przez fzf),
`klf [ns]` (logi poda przez fzf), `ksecret <name> [ns]` (zdekodowany Secret),
`kreload [ctx]` (ponowne wczytanie kubeconfig)

**Pluginy krew**: `kneat` / `kgyn <typ> <nazwa>` (czysty YAML), `ktree <typ> <nazwa>`
(co z czego powstało), `kalloc` (zasoby na węzłach). Nowy plugin: dopisz do `krew-plugins`, uruchom `krew-sync`.

**Git**: `gd` (diff przez delta), `gds` (diff obok siebie), `glog`, `gadog`

**Flux**: `fga`, `fgk`, `fgh`, `fgs`, `fev`, `flg`, `fck`, `frk <name>`, `frh <name>`,
`ftree`, `fsync` (git pull + reconcile flux-system)

**Terraform**: `tf`, `tfi`, `tfiu`, `tfv`, `tff`, `tfp`, `tfpo` → `tfat`, `tfa`, `tfo`, `tfs`, `tfw`
(cache providerów w `~/.cache/terraform/plugin-cache`; `tfa` nadal pyta o potwierdzenie)

**Azure**: `azwho`, `azsub` (wybór subskrypcji przez fzf), `aksget` (wybór klastra AKS +
`get-credentials` + `kubelogin`)

**Helm**: `h`, `hl`

## Klawisze

| Klawisz | Akcja |
|---|---|
| `Tab` | Uzupełnianie przez fzf (fzf-tab), `<` / `>` przełącza grupy |
| `Ctrl+R` | Historia przez fzf |
| `Ctrl+T` | Plik przez fzf (z ukrytymi) |
| `Ctrl+F` | Plik przez fzf (bez ukrytych) |
| `Alt+C` | cd do katalogu przez fzf |
| `↑` / `↓` | Szukanie w historii po wpisanym fragmencie |
| `Option+←/→` | Skok o słowo |
| `Ctrl+\` | Włącz/wyłącz podpowiedzi |
