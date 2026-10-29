-- Mason: LSP servers and tools, installed automatically on first start

require("mason").setup({})

local mason_packages = {
	-- LSP servers
	"lua-language-server",
	"bash-language-server",
	"yaml-language-server",
	"json-lsp",
	"terraform-ls",
	"helm-ls",
	"dockerfile-language-server",
	"docker-compose-language-service",
	"efm",
	-- linters / formatters used through efm
	"stylua",
	"shellcheck",
	"shfmt",
	"prettierd",
	"hadolint",
}

do
	local registry = require("mason-registry")
	registry.refresh(function()
		for _, name in ipairs(mason_packages) do
			local ok, pkg = pcall(registry.get_package, name)
			if ok and not pkg:is_installed() and not pkg:is_installing() then
				vim.notify("Mason: installing " .. name)
				pkg:install()
			end
		end
	end)
end
