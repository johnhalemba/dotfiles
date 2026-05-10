# Neovim + Tmux Cheatsheet — VSCode Migration Guide

> **Leader key** = `Space`
> **Tmux prefix** = `Ctrl+Space`
> Press `Space` in Neovim and wait — **which-key** will show all available keybinds.

---

## 🚀 Getting Started (Day 1 Muscle Memory)

| VSCode                  | Neovim                        | Keys                     |
|-------------------------|-------------------------------|--------------------------|
| Open file (Cmd+P)       | Find files                    | `Space p f`              |
| Search in files (Cmd+Shift+F) | Grep string              | `Space p s`              |
| Go to definition (F12)  | Go to definition              | `g d`                    |
| Peek hover (Cmd+K Cmd+I)| Hover docs                    | `K`                      |
| Quick fix (Cmd+.)       | Code action                   | `Space v c a`            |
| Rename symbol (F2)      | Rename                        | `Space v r n`            |
| Find references         | References                    | `Space v r r`            |
| Format file (Shift+Alt+F)| Format buffer                | `Space f`                |
| Toggle sidebar          | File explorer (Oil)           | `Space p v`              |
| Toggle terminal         | Floating terminal             | `Ctrl+\`                 |
| Command palette (Cmd+Shift+P) | Which-key (just press)  | `Space` (and wait)       |
| Open Copilot Chat       | Toggle Copilot Chat           | `Space c c`              |

---

## 📂 Navigation

### File Navigation
| Action                  | Keys                          |
|-------------------------|-------------------------------|
| Find files              | `Space p f`                   |
| Git files only          | `Ctrl+P`                      |
| Grep text               | `Space p s`                   |
| Grep word under cursor  | `Space p w s`                 |
| Recent files             | `:Telescope oldfiles`         |
| Help tags               | `Space v h`                   |
| File explorer (Oil)     | `Space p v`  or  `-` in Oil   |

### Harpoon (Pin Favorite Files)
| Action                  | Keys                          |
|-------------------------|-------------------------------|
| Add file to harpoon     | `Space a`                     |
| Open harpoon menu       | `Ctrl+E`                      |
| Jump to file 1–4        | `Space 1` / `2` / `3` / `4`  |

### In-File Movement
| Action                  | Keys                          |
|-------------------------|-------------------------------|
| Half-page down (centered)| `Ctrl+D`                     |
| Half-page up (centered) | `Ctrl+U`                      |
| Next search match       | `n` (centered)                |
| Previous search match   | `N` (centered)                |
| Jump to line            | `:{number}`                   |

---

## ✏️ Editing

| Action                  | Keys                          |
|-------------------------|-------------------------------|
| Move selection down     | `J` (visual mode)             |
| Move selection up       | `K` (visual mode)             |
| Join lines              | `J` (normal mode)             |
| Paste without yanking   | `Space p` (visual mode)       |
| Yank to system clipboard| `Space y`                     |
| Yank line to clipboard  | `Space Y`                     |
| Delete to void register | `Space d`                     |
| Search & replace word   | `Space s`                     |
| Undo tree               | `Space u`                     |
| Source current file      | `Space Space`                 |
| Go: `if err != nil`     | `Space e e`                   |

---

## 🔍 Diagnostics & Quickfix

| Action                  | Keys                          |
|-------------------------|-------------------------------|
| Diagnostic float        | `Space v d`                   |
| Next diagnostic         | `] d`                         |
| Previous diagnostic     | `[ d`                         |
| Next quickfix           | `] q`                         |
| Previous quickfix       | `[ q`                         |
| Next loclist            | `] l`                         |
| Previous loclist        | `[ l`                         |
| Toggle Trouble panel    | `Space t t`                   |
| Next Trouble item       | `[ t`                         |
| Previous Trouble item   | `] t`                         |

---

## 🤖 Copilot Chat (`Space c`)

| Action                  | Keys        | Mode     |
|-------------------------|-------------|----------|
| Toggle Chat             | `Space c c` | n / x    |
| Quick Question          | `Space c q` | n        |
| Clear Chat              | `Space c x` | n        |
| Explain Code            | `Space c e` | visual   |
| Review Code             | `Space c r` | visual   |
| Fix Code                | `Space c f` | visual   |
| Optimize Code           | `Space c o` | visual   |
| Document Code           | `Space c d` | visual   |
| Generate Tests          | `Space c t` | visual   |
| Fix Diagnostics         | `Space c D` | n        |
| Commit Message          | `Space c C` | n        |
| Submit prompt in chat   | `Ctrl+S`    | chat buf |

---

## 🌿 Git

| Action                  | Keys                          |
|-------------------------|-------------------------------|
| Git status (Fugitive)   | `Space g s`                   |
| Git push                | `Space p` (in fugitive buf)   |
| Git pull --rebase        | `Space P` (in fugitive buf)   |
| Next hunk               | `] h`                         |
| Previous hunk           | `[ h`                         |
| Preview hunk            | `Space h p`                   |
| Stage hunk              | `Space h s`                   |
| Reset hunk              | `Space h r`                   |
| Blame line              | `Space h b`                   |
| LazyGit (shell)         | `lg` (zsh alias)              |

---

## 🪟 Tmux (prefix = `Ctrl+Space`)

| Action                  | Keys                          |
|-------------------------|-------------------------------|
| **Sessionizer** (pick project) | `prefix f` or `Ctrl+F` in nvim |
| Split horizontal        | `prefix -`                    |
| Split vertical          | `prefix \|`                   |
| New window              | `prefix c`                    |
| Navigate panes          | `Ctrl+H/J/K/L` (seamless with nvim) |
| Resize pane             | `prefix H/J/K/L`             |
| Next window             | `prefix n`                    |
| Previous window         | `prefix p`                    |
| Reload config           | `prefix r`                    |
| Detach                  | `prefix d`                    |
| List sessions           | `prefix s`                    |
| Rename window           | `prefix ,`                    |
| Kill pane               | `prefix x`                    |

---

## 🐚 Shell Helpers (zsh)

| Command/Alias           | What it does                                    |
|-------------------------|-------------------------------------------------|
| `vim`                   | Opens nvim (aliased)                            |
| `lg`                    | LazyGit                                         |
| `glog`                  | Pretty git log graph                            |
| `gwip`                  | Quick `git add -A && commit "wip"`              |
| `gcof`                  | Fuzzy checkout branch                           |
| `gfl`                   | Fuzzy git log → copy commit hash                |
| `repo`                  | Fuzzy cd into a work repo (work user only)      |
| `repos`                 | cd to ~/PG_Repositories (work user only)        |
| `c`                     | Clear terminal                                  |
| `ls` / `ll` / `lt`     | eza with icons (list / long / tree)             |
| `cat`                   | bat (syntax-highlighted)                        |

---

## 💡 VSCode → Neovim Mindset Shifts

1. **No tabs, use buffers + harpoon.** Pin 4 key files with `Space a`, switch with `Space 1-4`. Way faster than tabs.

2. **No sidebar, use Telescope.** `Space p f` to find files, `Space p s` to grep. Oil (`Space p v`) when you need a tree.

3. **No integrated terminal pane, use tmux.** `Ctrl+\` for quick floating terminal. `prefix -` / `prefix |` for persistent splits. `prefix f` to switch entire project sessions.

4. **Think in motions.** Instead of click-drag-select, do `viw` (select word), `vi"` (select inside quotes), `vip` (select paragraph), then operate.

5. **`:w` to save, `:q` to quit, `:wq` both.** Or `ZZ` to save+quit fast.

6. **Search with `/pattern`, replace with `Space s`.** No find-replace dialog needed.

7. **tmux sessions = VSCode workspaces.** Each project gets its own tmux session via sessionizer. `prefix s` to see all, `prefix f` to fuzzy-pick.

---

## 📋 First Week Practice Routine

- **Day 1–2:** Navigate files (`Space p f`, `g d`, `Ctrl+P`), edit with motions (`ciw`, `dd`, `yy`, `p`)
- **Day 3–4:** Use harpoon (`Space a`, `Space 1-4`), tmux panes (`prefix -`, `prefix |`, `Ctrl+H/J/K/L`)
- **Day 5–6:** Git workflow (`Space g s`, `]h`/`[h`, `Space h s`), Copilot Chat (`Space c c`, `Space c q`)
- **Day 7:** Sessionizer (`Ctrl+F` / `prefix f`), try working full day without VSCode

> **Tip:** Whenever you're stuck, just press `Space` and wait. Which-key will show you everything.
