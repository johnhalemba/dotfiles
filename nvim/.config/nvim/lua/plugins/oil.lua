-- oil.nvim file explorer on "-"

-- oil.nvim: edit the filesystem like a buffer.
--   -        open parent directory (also inside oil: go up)
--   <CR>     open file / directory      g.   toggle hidden files
--   <C-s>    open in vertical split     <C-p> preview
--   gr       refresh                    g?   help
-- Rename/move/delete by editing lines, then :w to apply.
require("oil").setup({
	default_file_explorer = true, -- `nvim .` opens oil instead of netrw
	columns = { "icon" },
	delete_to_trash = true, -- deleted files go to the macOS Trash
	skip_confirm_for_simple_edits = true,
	watch_for_changes = true,
	view_options = {
		show_hidden = true, -- .envrc, .terraform-version, .github, ...
		is_always_hidden = function(name)
			return name == ".DS_Store" or name == ".."
		end,
	},
	keymaps = {
		-- keep <C-h>/<C-l> for window navigation (oil maps them to split/refresh by default)
		["<C-h>"] = false,
		["<C-l>"] = false,
		["gr"] = "actions.refresh",
		["q"] = { "actions.close", mode = "n" },
	},
	float = { padding = 4, max_width = 120, border = "rounded" },
})
vim.keymap.set("n", "-", "<cmd>Oil<CR>", { desc = "Open parent directory (oil)" })
vim.keymap.set("n", "<leader>e", function()
	require("oil").toggle_float()
end, { desc = "Toggle oil (float)" })
