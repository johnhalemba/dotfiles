-- Colorscheme (THEME from prefs/<hostname>: meadow, dusk or melange) with a transparent background

vim.opt.termguicolors = true

-- installed here so they're available before colorscheme() runs below
-- (the rest of the plugins are in lua/plugins/init.lua). meadow and dusk are drawn by mini.base16
-- (mini.nvim); melange stays installed for `:colorscheme melange`.
vim.pack.add({ "https://github.com/savq/melange-nvim", "https://www.github.com/echasnovski/mini.nvim" })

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
	pattern = { "meadow", "dusk", "melange" },
	callback = set_transparent,
})

-- THEME from this machine's ~/dotfiles/prefs/<hostname> (set with `theme <name>`), meadow if
-- unset. The config dir is linked into the repo, so the repo is found from it.
local function pref_theme()
	local repo = vim.fn.fnamemodify(vim.fn.resolve(vim.fn.stdpath("config")), ":h:h:h")
	local host = (vim.uv.os_gethostname() or ""):match("^[^.]+") or ""
	for _, f in ipairs({ repo .. "/prefs/" .. host, repo .. "/prefs/default" }) do
		if vim.uv.fs_stat(f) then
			for _, line in ipairs(vim.fn.readfile(f)) do
				local v = line:match("^%s*THEME%s*=%s*([%w_-]+)")
				if v then
					return v
				end
			end
		end
	end
	return "meadow"
end

if not pcall(vim.cmd.colorscheme, pref_theme()) then
	vim.cmd.colorscheme("meadow")
end
