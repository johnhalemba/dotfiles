-- Plugins (native vim.pack) and their configs, in load order

vim.pack.add({
	"https://www.github.com/echasnovski/mini.nvim",
	"https://github.com/nvim-lualine/lualine.nvim",
	"https://www.github.com/ibhagwan/fzf-lua",
	"https://github.com/stevearc/oil.nvim",
	{
		src = "https://github.com/nvim-treesitter/nvim-treesitter",
		branch = "main",
		build = ":TSUpdate",
	},
	"https://github.com/JoosepAlviste/nvim-ts-context-commentstring",
	-- Language Server Protocols
	"https://www.github.com/neovim/nvim-lspconfig",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/creativenull/efmls-configs-nvim",
	"https://github.com/b0o/SchemaStore.nvim", -- JSON/YAML schemas (GitHub Actions, compose, kustomization, ...)
	{
		-- NOTE: blink.cmp v2 is now the actively developed branch (breaking
		-- changes vs v1). Staying pinned to v1 here deliberately for stability.
		-- Revisit this pin when ready to migrate — v2 requires installing
		-- blink.lib as a native dependency outside vim.pack.
		src = "https://github.com/saghen/blink.cmp",
		version = vim.version.range("1.*"),
	},
	"https://github.com/obsidian-nvim/obsidian.nvim",
	"https://github.com/christoomey/vim-tmux-navigator",
	-- AI
	"https://github.com/coder/claudecode.nvim",
})

require("plugins.mini") -- first: mini.icons is used by oil, fzf-lua and lualine
require("plugins.treesitter")
require("plugins.obsidian")
require("plugins.oil")
require("plugins.fzf")
require("plugins.lualine")
require("plugins.mason")
require("plugins.completion") -- before lsp: provides LSP capabilities
require("plugins.lsp")
require("plugins.claude")
