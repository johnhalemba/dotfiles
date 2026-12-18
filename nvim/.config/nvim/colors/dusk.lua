-- dusk: the palette of ghostty/.config/ghostty/themes/dusk-{dark,light}, drawn by mini.base16
-- (part of mini.nvim, see lua/plugins/init.lua). 'background' picks the variant, so it follows
-- Ghostty's light:/dark: theme like the rest of the setup.
--   base00-07: background → foreground   base08 red (variables)   base09 amber (constants)
--   base0A yellow (types)   base0B green (strings)   base0C cyan   base0D blue (functions)
--   base0E pink (keywords, the accent)   base0F lavender

local palettes = {
	dark = {
		base00 = "#1d1b33", base01 = "#26243f", base02 = "#322f52", base03 = "#7d76a8",
		base04 = "#b6acd8", base05 = "#ece6f7", base06 = "#f3eefb", base07 = "#fbf8ff",
		base08 = "#f2788a", base09 = "#e8a25c", base0A = "#f1c77a", base0B = "#95d1b2",
		base0C = "#9fd0e0", base0D = "#a3b1f2", base0E = "#eeaab4", base0F = "#b48ad8",
	},
	light = {
		base00 = "#f6f3fb", base01 = "#ebe6f5", base02 = "#ddd5ee", base03 = "#8a82ad",
		base04 = "#5d5585", base05 = "#2e2a4a", base06 = "#24203d", base07 = "#1a1730",
		base08 = "#b3324e", base09 = "#b86a1e", base0A = "#a0700a", base0B = "#2f6b55",
		base0C = "#24697d", base0D = "#3a4aa6", base0E = "#b8457a", base0F = "#8a5cc0",
	},
}

local ok, base16 = pcall(require, "mini.base16")
if not ok then
	vim.notify("dusk: mini.nvim is not installed yet", vim.log.levels.WARN)
	return
end

base16.setup({ palette = palettes[vim.o.background == "light" and "light" or "dark"], use_cterm = true })
vim.g.colors_name = "dusk"
