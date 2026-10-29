-- Claude Code side panel (claudecode.nvim)

local augroup = vim.api.nvim_create_augroup("UserClaude", { clear = true })

-- Runs the `claude` CLI in a split on the right and connects it to Neovim
-- (same protocol as the VS Code / JetBrains extensions): Claude sees your
-- selection and open files, and proposed edits open as diffs here.
-- First use: run `claude` once in a terminal and log in.
require("claudecode").setup({
	focus_after_send = true, -- jump to Claude after sending a selection/file
	terminal = {
		provider = "native",
		split_side = "right",
		split_width_percentage = 0.40,
	},
	diff_opts = { layout = "vertical", open_in_new_tab = false },
})

vim.keymap.set("n", "<leader>aa", "<cmd>ClaudeCode<CR>", { desc = "Claude Code toggle" })
vim.keymap.set("n", "<leader>af", "<cmd>ClaudeCodeFocus<CR>", { desc = "Focus Claude" })
vim.keymap.set("n", "<leader>ar", "<cmd>ClaudeCode --resume<CR>", { desc = "Resume a previous session" })
vim.keymap.set("n", "<leader>aC", "<cmd>ClaudeCode --continue<CR>", { desc = "Continue last session" })
vim.keymap.set("n", "<leader>am", "<cmd>ClaudeCodeSelectModel<CR>", { desc = "Select Claude model" })
vim.keymap.set("n", "<leader>ab", "<cmd>ClaudeCodeAdd %<CR>", { desc = "Add current file to Claude" })
vim.keymap.set("x", "<leader>as", "<cmd>ClaudeCodeSend<CR>", { desc = "Send selection to Claude" })
vim.keymap.set("n", "<leader>ay", "<cmd>ClaudeCodeDiffAccept<CR>", { desc = "Accept Claude's diff" })
vim.keymap.set("n", "<leader>an", "<cmd>ClaudeCodeDiffDeny<CR>", { desc = "Reject Claude's diff" })

vim.api.nvim_create_autocmd("FileType", {
	group = augroup,
	pattern = "oil",
	callback = function(args)
		vim.keymap.set("n", "<leader>as", "<cmd>ClaudeCodeTreeAdd<CR>", { buffer = args.buf, desc = "Add file to Claude" })
	end,
})

-- In the Claude terminal <Esc> must reach Claude (it interrupts / cancels there),
-- so override the global terminal <Esc> mapping; <C-q> jumps back to the editor.
vim.api.nvim_create_autocmd("TermOpen", {
	group = augroup,
	callback = function(args)
		if not vim.api.nvim_buf_get_name(args.buf):match("claude") then
			return
		end
		vim.keymap.set("t", "<Esc>", "<Esc>", { buffer = args.buf, desc = "Esc to Claude" })
		vim.keymap.set("t", "<C-q>", "<C-\\><C-n><C-w>p", { buffer = args.buf, desc = "Back to editor" })
	end,
})
