-- Autocommands: format on save, yank highlight, cursor restore, prose filetypes

local augroup = vim.api.nvim_create_augroup("UserAutocmds", { clear = true })

-- Format on save: only real file buffers, and only through the LSP client that
-- owns formatting for that language (terraform fmt via terraformls, the rest via efm).
-- YAML / Helm are deliberately not formatted on save (noisy diffs in GitOps repos);
-- use <leader>cf to format them by hand.
local format_on_save = {
	terraform = "terraformls",
	["terraform-vars"] = "terraformls",
	lua = "efm",
	sh = "efm",
	bash = "efm",
	json = "efm",
	jsonc = "efm",
}

vim.api.nvim_create_autocmd("BufWritePre", {
	group = augroup,
	callback = function(args)
		local client_name = format_on_save[vim.bo[args.buf].filetype]
		if not client_name then
			return
		end
		-- avoid formatting non-file buffers (helps prevent weird write prompts)
		if vim.bo[args.buf].buftype ~= "" or not vim.bo[args.buf].modifiable then
			return
		end
		if vim.api.nvim_buf_get_name(args.buf) == "" then
			return
		end
		if #vim.lsp.get_clients({ bufnr = args.buf, name = client_name }) == 0 then
			return
		end

		pcall(vim.lsp.buf.format, {
			bufnr = args.buf,
			timeout_ms = 2000,
			filter = function(c)
				return c.name == client_name
			end,
		})
	end,
})

-- highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
	group = augroup,
	callback = function()
		vim.hl.on_yank()
	end,
})

-- return to last cursor position
vim.api.nvim_create_autocmd("BufReadPost", {
	group = augroup,
	desc = "Restore last cursor position",
	callback = function()
		if vim.o.diff then -- except in diff mode
			return
		end

		local last_pos = vim.api.nvim_buf_get_mark(0, '"') -- {line, col}
		local last_line = vim.api.nvim_buf_line_count(0)

		local row = last_pos[1]
		if row < 1 or row > last_line then
			return
		end

		pcall(vim.api.nvim_win_set_cursor, 0, last_pos)
	end,
})

-- wrap, linebreak and spellcheck on markdown and text files
vim.api.nvim_create_autocmd("FileType", {
	group = augroup,
	pattern = { "markdown", "text", "gitcommit" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
		vim.opt_local.spell = true
	end,
})
