-- Colorscheme (melange) with a transparent background

vim.opt.termguicolors = true

-- installed here so it's available before colorscheme() runs below
-- (the rest of the plugins are in lua/plugins/init.lua)
vim.pack.add({ "https://github.com/savq/melange-nvim" })

vim.opt.background = "dark" -- set to "light" for the light variant
vim.cmd.colorscheme("melange")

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

set_transparent()
