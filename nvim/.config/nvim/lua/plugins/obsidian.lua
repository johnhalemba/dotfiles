-- Obsidian notes (only when the vault exists)

-- Obsidian: only when the vault exists. Set OBSIDIAN_VAULT to your vault path,
-- e.g. in ~/.config/zsh/local.zsh:
--   export OBSIDIAN_VAULT="$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes"
local function setup_obsidian()
	local notes_path = vim.env.OBSIDIAN_VAULT or vim.fn.expand("~/Documents/Notes")
	if vim.fn.isdirectory(notes_path) == 0 then
		return
	end

	require("obsidian").setup({
		legacy_commands = false,
		workspaces = { { name = "Notes", path = notes_path } },
		picker = { name = "fzf-lua" },
	})

	vim.keymap.set("n", "<leader>nn", function()
		vim.cmd("Obsidian workspace")
		vim.defer_fn(function()
			vim.cmd("Obsidian new")
		end, 500)
	end, { desc = "New note" })
	vim.keymap.set("n", "<leader>nf", "<cmd>Obsidian quick_switch<cr>", { desc = "Find note" })
	vim.keymap.set("n", "<leader>ns", "<cmd>Obsidian search<cr>", { desc = "Search notes" })
	vim.keymap.set("n", "<leader>nt", "<cmd>Obsidian today<cr>", { desc = "Today's daily note" })
	vim.keymap.set("n", "<leader>nw", "<cmd>Obsidian workspace<cr>", { desc = "Switch workspace" })
end

setup_obsidian()
