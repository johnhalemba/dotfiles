-- Colorscheme (melange) with a transparent background

vim.opt.termguicolors = true

-- installed here so it's available before colorscheme() runs below
-- (the rest of the plugins are in lua/plugins/init.lua)
vim.pack.add({ "https://github.com/savq/melange-nvim" })

-- 'background' is not set here: Neovim asks the terminal for its background color and
-- picks dark/light itself, so it follows Ghostty's light:/dark: theme (and macOS appearance).
-- Changing 'background' reloads the colorscheme, hence the ColorScheme autocmd below.

local function set_transparent() -- set UI component to transparent
	local groups = {
		"Normal",
		"NormalNC",
		"EndOfBuffer",
		"NormalFloat",
		"FloatBorder",
		"SignColumn",
		"StatusLine",
		"StatusLineNC",
		"TabLine",
		"TabLineFill",
		"TabLineSel",
		"ColorColumn",
	}
	for _, g in ipairs(groups) do
		vim.api.nvim_set_hl(0, g, { bg = "none" })
	end
	vim.api.nvim_set_hl(0, "TabLineFill", { bg = "none", fg = "#767676" })
end

vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("UserColors", { clear = true }),
	pattern = "melange",
	callback = set_transparent,
})

vim.cmd.colorscheme("melange")
