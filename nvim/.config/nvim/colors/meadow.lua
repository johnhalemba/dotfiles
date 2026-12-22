-- meadow: the palette of ghostty/.config/ghostty/themes/meadow-{dark,light} (from
-- wallpapers/meadow-{night,day}.jpg), drawn by mini.base16 (part of mini.nvim, see
-- lua/plugins/init.lua). 'background' picks the variant, so it follows Ghostty's light:/dark:
-- theme like the rest of the setup.
--   base00-07: background → foreground   base08 red (variables)   base09 amber (constants)
--   base0A yellow (types)   base0B green (strings)   base0C cyan   base0D blue (functions)
--   base0E mint (keywords, the accent)   base0F lavender

local palettes = {
	dark = {
		base00 = "#0d1626", base01 = "#152238", base02 = "#1e3150", base03 = "#5f7896",
		base04 = "#a9bcd0", base05 = "#e4eef0", base06 = "#eef5f6", base07 = "#f8fcfc",
		base08 = "#f59a94", base09 = "#e0b35a", base0A = "#f0d27c", base0B = "#a8dc6e",
		base0C = "#72e2e8", base0D = "#8db8f7", base0E = "#3ee09a", base0F = "#b38ae0",
	},
	light = {
		base00 = "#f2f7f4", base01 = "#e2ece7", base02 = "#cde1d8", base03 = "#6c8780",
		base04 = "#4c665f", base05 = "#12302a", base06 = "#0d2621", base07 = "#081c18",
		base08 = "#9c2e28", base09 = "#8f6205", base0A = "#7f5400", base0B = "#22672c",
		base0C = "#066a73", base0D = "#08558c", base0E = "#007a52", base0F = "#8549ad",
	},
}

local ok, base16 = pcall(require, "mini.base16")
if not ok then
	vim.notify("meadow: mini.nvim is not installed yet", vim.log.levels.WARN)
	return
end

base16.setup({ palette = palettes[vim.o.background == "light" and "light" or "dark"], use_cterm = true })
vim.g.colors_name = "meadow"
