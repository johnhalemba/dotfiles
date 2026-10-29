-- LSP: diagnostics, keymaps, servers, efm linters/formatters

local augroup = vim.api.nvim_create_augroup("UserLsp", { clear = true })

local diagnostic_signs = {
	Error = "\u{f057} ",
	Warn = "\u{f071} ",
	Hint = "\u{ea61}",
	Info = "\u{f05a}",
}

vim.diagnostic.config({
	virtual_text = { prefix = "●", spacing = 4 },
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = diagnostic_signs.Error,
			[vim.diagnostic.severity.WARN] = diagnostic_signs.Warn,
			[vim.diagnostic.severity.INFO] = diagnostic_signs.Info,
			[vim.diagnostic.severity.HINT] = diagnostic_signs.Hint,
		},
	},
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	float = {
		border = "rounded",
		source = true,
		header = "",
		prefix = "",
		focusable = false,
		style = "minimal",
	},
})

do
	local orig = vim.lsp.util.open_floating_preview
	function vim.lsp.util.open_floating_preview(contents, syntax, opts, ...)
		opts = opts or {}
		opts.border = opts.border or "rounded"
		return orig(contents, syntax, opts, ...)
	end
end

local function lsp_on_attach(ev)
	local client = vim.lsp.get_client_by_id(ev.data.client_id)
	if not client then
		return
	end

	local bufnr = ev.buf
	local opts = { noremap = true, silent = true, buffer = bufnr }

	vim.keymap.set("n", "<leader>gd", function()
		require("fzf-lua").lsp_definitions({ jump_to_single_result = true })
	end, opts)

	vim.keymap.set("n", "<leader>gD", vim.lsp.buf.definition, opts)

	vim.keymap.set("n", "<leader>gS", function()
		vim.cmd("vsplit")
		vim.lsp.buf.definition()
	end, opts)

	vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
	vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
	vim.keymap.set("n", "<leader>cf", function()
		vim.lsp.buf.format({ bufnr = bufnr, timeout_ms = 3000 })
	end, vim.tbl_extend("force", opts, { desc = "Format buffer" }))

	vim.keymap.set("n", "<leader>D", function()
		vim.diagnostic.open_float({ scope = "line" })
	end, opts)
	vim.keymap.set("n", "<leader>d", function()
		vim.diagnostic.open_float({ scope = "cursor" })
	end, opts)
	vim.keymap.set("n", "<leader>nd", function()
		vim.diagnostic.jump({ count = 1 })
	end, opts)

	vim.keymap.set("n", "<leader>pd", function()
		vim.diagnostic.jump({ count = -1 })
	end, opts)

	vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)

	vim.keymap.set("n", "<leader>fr", function()
		require("fzf-lua").lsp_references()
	end, opts)
	vim.keymap.set("n", "<leader>ft", function()
		require("fzf-lua").lsp_typedefs()
	end, opts)
	vim.keymap.set("n", "<leader>fs", function()
		require("fzf-lua").lsp_document_symbols()
	end, opts)
	vim.keymap.set("n", "<leader>fw", function()
		require("fzf-lua").lsp_workspace_symbols()
	end, opts)
	vim.keymap.set("n", "<leader>fi", function()
		require("fzf-lua").lsp_implementations()
	end, opts)
end

vim.api.nvim_create_autocmd("LspAttach", { group = augroup, callback = lsp_on_attach })

vim.keymap.set("n", "<leader>q", function()
	vim.diagnostic.setloclist({ open = true })
end, { desc = "Open diagnostic list" })

vim.lsp.config["*"] = {
	capabilities = require("blink.cmp").get_lsp_capabilities(),
}

vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			diagnostics = { globals = { "vim", "MiniIcons" } },
			telemetry = { enable = false },
		},
	},
})
vim.lsp.config("bashls", {})
vim.lsp.config("terraformls", {})
vim.lsp.config("tflint", {}) -- `tflint --langserver` (tflint from Homebrew)
vim.lsp.config("dockerls", {})
vim.lsp.config("docker_compose_language_service", {})
vim.lsp.config("helm_ls", {
	settings = {
		["helm-ls"] = { yamlls = { path = "yaml-language-server" } },
	},
})
vim.lsp.config("jsonls", {
	settings = {
		json = {
			schemas = require("schemastore").json.schemas(),
			validate = { enable = true },
		},
	},
})

-- YAML: SchemaStore covers GitHub Actions, Azure Pipelines, docker-compose,
-- kustomization.yaml, Helm Chart.yaml/values, ... Plain Kubernetes manifests get
-- the Kubernetes schema in the usual GitOps folders. Flux/other CRDs: add a modeline
-- at the top of the file, e.g.
--   # yaml-language-server: $schema=https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/kustomize.toolkit.fluxcd.io/kustomization_v1.json
vim.lsp.config("yamlls", {
	settings = {
		redhat = { telemetry = { enabled = false } },
		yaml = {
			keyOrdering = false,
			format = { enable = true },
			validate = true,
			schemaStore = { enable = false, url = "" }, -- use SchemaStore.nvim instead
			schemas = require("schemastore").yaml.schemas({
				extra = {
					{
						name = "Kubernetes",
						description = "Kubernetes manifests",
						url = "kubernetes",
						fileMatch = {
							"k8s/**/*.yaml",
							"kubernetes/**/*.yaml",
							"manifests/**/*.yaml",
							"deploy/**/*.yaml",
							"apps/**/*.yaml",
							"infrastructure/**/*.yaml",
							"clusters/**/*.yaml",
						},
					},
				},
			}),
		},
	},
})

do
	local stylua = require("efmls-configs.formatters.stylua")
	local shfmt = require("efmls-configs.formatters.shfmt")
	local prettier_d = require("efmls-configs.formatters.prettier_d")
	-- linters run on open too, not only after the first :w
	local shellcheck = vim.tbl_extend("force", require("efmls-configs.linters.shellcheck"), { lintAfterOpen = true })
	local hadolint = vim.tbl_extend("force", require("efmls-configs.linters.hadolint"), { lintAfterOpen = true })

	vim.lsp.config("efm", {
		filetypes = { "lua", "sh", "bash", "json", "jsonc", "markdown", "yaml", "dockerfile" },
		init_options = { documentFormatting = true },
		settings = {
			languages = {
				lua = { stylua },
				sh = { shellcheck, shfmt },
				bash = { shellcheck, shfmt },
				json = { prettier_d },
				jsonc = { prettier_d },
				markdown = { prettier_d },
				yaml = { prettier_d }, -- manual only (<leader>cf), see format_on_save
				dockerfile = { hadolint },
			},
		},
	})
end

vim.lsp.enable({
	"lua_ls",
	"bashls",
	"terraformls",
	"tflint",
	"yamlls",
	"helm_ls",
	"jsonls",
	"dockerls",
	"docker_compose_language_service",
	"efm",
})
