# nvim (macOS + DevOps)

Na bazie [radleylewis/nvim-lite](https://github.com/radleylewis/nvim-lite), podzielone na moduły,
bez menedżera wtyczek (natywny `vim.pack`, Neovim ≥ 0.12).

## Struktura plików

```
init.lua                 leader + kolejność ładowania modułów
lua/config/
  colors.lua             motyw meadow (colors/meadow.lua), przezroczyste tło
  options.lua            ustawienia edytora
  filetypes.lua          Terraform, Helm, docker-compose, .envrc
  keymaps.lua            ogólne skróty (base64, okna, wyszukiwanie)
  autocmds.lua           formatowanie przy zapisie, podświetlanie kopiowania
  devops.lua             kubectl diff, kustomize build, terraform validate/plan
  terminal.lua           pływający terminal
lua/plugins/
  init.lua               lista wtyczek (vim.pack) i kolejność ich konfiguracji
  mini.lua  treesitter.lua  obsidian.lua  oil.lua  fzf.lua  lualine.lua
  mason.lua  completion.lua  lsp.lua  claude.lua
```

Nowa wtyczka: dopisz adres do listy w `lua/plugins/init.lua`, utwórz `lua/plugins/<nazwa>.lua`
z jej konfiguracją i dodaj `require("plugins.<nazwa>")` na końcu tego pliku.
Skróty konkretnej wtyczki są w jej pliku.

## Zmiany względem oryginału

| Obszar | Zmiana |
|---|---|
| Pliki | **oil.nvim** pod `-` zamiast nvim-tree; `nvim .` też otwiera Oil; usuwanie trafia do Kosza |
| LSP | terraform-ls + tflint, yamlls (SchemaStore + Kubernetes), helm-ls, dockerls, docker-compose, jsonls, bashls, lua_ls |
| Mason | Serwery i narzędzia instalują się same przy pierwszym starcie |
| Formatowanie przy zapisie | Terraform (`terraform fmt`), Lua, shell, JSON. YAML/Helm tylko ręcznie (`<leader>cf`), żeby nie robić szumu w repo GitOps |
| Lintery | shellcheck, hadolint (Dockerfile), tflint |
| Usunięte | Rust, C/C++, C#, JS/TS, nvim-tree; Obsidian włącza się tylko, gdy istnieje vault |
| macOS | Ścieżka notatek nie zależy od `/etc/os-release` (oryginał wywalał się na macOS) |

## Instalacja

```sh
brew install neovim node tree-sitter-cli   # są w ~/dotfiles/Brewfile
nvim                                       # pierwszy start: wtyczki, parsery, Mason
```

Obsidian (opcjonalnie), w `~/.config/zsh/local.zsh`:

```sh
export OBSIDIAN_VAULT="$HOME/ścieżka/do/vaulta"
```

## Kubernetes / Flux w YAML

Manifesty w katalogach `k8s/`, `kubernetes/`, `manifests/`, `deploy/`, `apps/`, `infrastructure/`,
`clusters/` są walidowane schematem Kubernetes. Dla CRD (Flux, cert-manager, …) dodaj na górze pliku:

```yaml
# yaml-language-server: $schema=https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/kustomize.toolkit.fluxcd.io/kustomization_v1.json
```

## Skróty (leader = Spacja)

| Skrót | Akcja |
|---|---|
| `-` | Oil: katalog bieżącego pliku (w Oil: katalog wyżej) |
| `<leader>e` | Oil w pływającym oknie |
| Oil: `<CR>` / `<C-s>` / `<C-p>` / `g.` / `gr` / `q` | otwórz / w pionowym podziale / podgląd / ukryte pliki / odśwież / zamknij |
| Oil: edycja linii + `:w` | zmiana nazwy, przeniesienie, usunięcie, nowy plik (`nazwa`) lub katalog (`nazwa/`) |
| `<leader>ff` / `fg` / `fb` | pliki / grep / bufory (fzf-lua) |
| `<leader>gd` / `K` / `<leader>ca` / `<leader>rn` | definicja / dokumentacja / code action / zmiana nazwy |
| `<leader>cf` | formatuj plik |
| `<leader>d` / `<leader>nd` / `<leader>pd` | diagnostyka pod kursorem / następna / poprzednia |
| `<leader>kd` | `kubectl diff -f` bieżącego pliku |
| `<leader>kk` | `kustomize build` bieżącego katalogu |
| `<leader>Tv` / `<leader>Tp` | `terraform validate` / `plan` w katalogu pliku |
| zaznaczenie + `<leader>bd` / `<leader>be` | base64 dekoduj / koduj (np. dane z Secret) |
| `<leader>t` | pływający terminal (`<C-q>` zamyka) |
| `Esc` (tryb normalny) | czyści podświetlenie wyszukiwania |
| `<leader>ud` | włącz / wyłącz diagnostykę |
| `]h` / `[h` / `<leader>hs` / `<leader>hb` | git: następny / poprzedni fragment / stage / blame |

## Claude Code (panel jak w VS Code)

[claudecode.nvim](https://github.com/coder/claudecode.nvim) uruchamia CLI `claude` w panelu po prawej
(40% szerokości) i łączy go z Neovimem tym samym protokołem co rozszerzenie do VS Code:
Claude widzi zaznaczenie i otwarte pliki, a proponowane zmiany otwierają się jako diff.

**Pierwsze uruchomienie:** w terminalu wpisz `claude` i zaloguj się (konto Claude Pro/Max lub API).
Potem w Neovimie `<leader>aa`.

| Skrót | Akcja |
|---|---|
| `<leader>aa` | pokaż / ukryj Claude |
| `<leader>af` | przejdź do panelu Claude |
| zaznaczenie + `<leader>as` | wyślij zaznaczony kod |
| `<leader>ab` | dodaj bieżący plik do kontekstu |
| w Oil: `<leader>as` | dodaj plik / katalog pod kursorem |
| `<leader>ay` / `<leader>an` | przyjmij / odrzuć zmianę zaproponowaną przez Claude (w oknie diff) |
| `<leader>ar` / `<leader>aC` | wznów wybraną / ostatnią sesję |
| `<leader>am` | wybór modelu |

W panelu Claude:

| Klawisz | Akcja |
|---|---|
| `Esc` | przerywa Claude (jak w zwykłym terminalu) |
| `Ctrl+q` | wraca do okna z kodem |
| `@plik` | dodaje plik do wiadomości |
| `/` | polecenia Claude Code (`/clear`, `/model`, `/review`, ...) |
