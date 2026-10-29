-- nvim-lite, adapted for macOS + DevOps (Terraform, Kubernetes/Flux, Helm, Azure)
-- Based on: https://github.com/radleylewis/nvim-lite (Radley E. Sidwell-Lewis)
--
-- Changes vs upstream:
--   * oil.nvim on "-" instead of nvim-tree
--   * LSP for terraform, tflint, yaml (+ SchemaStore, Kubernetes), helm, docker, json, bash, lua
--   * Mason installs the servers/tools automatically on first start
--   * Rust/C/C#/JS tooling removed, Obsidian optional (only if the vault exists)
--
-- Layout:
--   lua/config/   editor settings (options, keymaps, autocmds, filetypes, terminal, devops helpers)
--   lua/plugins/  vim.pack plugin list (init.lua) and one file per plugin

vim.g.mapleader = " " -- space for leader (before any keymap is defined)
vim.g.maplocalleader = " " -- space for localleader

require("config.colors")
require("config.options")
require("config.filetypes")
require("config.keymaps")
require("config.autocmds")
require("plugins")
require("config.devops")
require("config.terminal")
