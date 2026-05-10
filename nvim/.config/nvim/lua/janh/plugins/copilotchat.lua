return {
	"CopilotC-Nvim/CopilotChat.nvim",
	branch = "main",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-telescope/telescope.nvim",
	},
	cmd = "CopilotChat",
	opts = function()
		local user = vim.env.USER or "User"
		user = user:sub(1, 1):upper() .. user:sub(2)
		return {
			auto_insert_mode = true,
			headers = {
				user = "  " .. user .. " ",
				assistant = "  Copilot ",
				tool = "󰊳  Tool ",
			},
			window = {
				layout = "vertical",
				height = 0.5,
				width = 0.4,
				border = "rounded",
				title = " Copilot Chat ",
			},
			selection = function(source)
				local select = require("CopilotChat.select")
				return select.visual(source) or select.buffer(source)
			end,
		}
	end,
	keys = {
		{ "<c-s>", "<CR>", ft = "copilot-chat", desc = "Submit Prompt", remap = true },
		{ "<leader>c", group = "Copilot", mode = { "n", "x" } },
		{
			"<leader>cc",
			function()
				require("CopilotChat").toggle()
			end,
			desc = "Toggle Chat",
			mode = { "n", "x" },
		},
		{
			"<leader>cx",
			function()
				require("CopilotChat").reset()
			end,
			desc = "Clear Chat",
		},
		{
			"<leader>cq",
			function()
				local input = vim.fn.input("Quick Chat: ")
				if input ~= "" then
					require("CopilotChat").ask(input)
				end
			end,
			desc = "Quick Question",
		},
		-- Code-specific actions
		{
			"<leader>ce",
			function()
				require("CopilotChat").ask("Explain how this code works step by step.", {
					selection = require("CopilotChat.select").visual,
				})
			end,
			desc = "Explain Code",
			mode = "x",
		},
		{
			"<leader>cr",
			function()
				require("CopilotChat").ask("Review this code and suggest improvements.", {
					selection = require("CopilotChat.select").visual,
				})
			end,
			desc = "Review Code",
			mode = "x",
		},
		{
			"<leader>cf",
			function()
				require("CopilotChat").ask("Fix any bugs or issues in this code.", {
					selection = require("CopilotChat.select").visual,
				})
			end,
			desc = "Fix Code",
			mode = "x",
		},
		{
			"<leader>co",
			function()
				require("CopilotChat").ask("Optimize this code for better performance and readability.", {
					selection = require("CopilotChat.select").visual,
				})
			end,
			desc = "Optimize Code",
			mode = "x",
		},
		{
			"<leader>cd",
			function()
				require("CopilotChat").ask("Add documentation comments to this code.", {
					selection = require("CopilotChat.select").visual,
				})
			end,
			desc = "Document Code",
			mode = "x",
		},
		{
			"<leader>ct",
			function()
				require("CopilotChat").ask("Generate unit tests for this code.", {
					selection = require("CopilotChat.select").visual,
				})
			end,
			desc = "Generate Tests",
			mode = "x",
		},
		{
			"<leader>cD",
			function()
				require("CopilotChat").ask("Help me fix this diagnostic issue.", {
					selection = require("CopilotChat.select").diagnostics,
				})
			end,
			desc = "Fix Diagnostics",
		},
		{
			"<leader>cC",
			function()
				require("CopilotChat").ask("Write a conventional commit message for these changes.", {
					selection = require("CopilotChat.select").gitdiff,
				})
			end,
			desc = "Commit Message",
		},
	},
	config = function(_, opts)
		local chat = require("CopilotChat")

		vim.api.nvim_create_autocmd("BufEnter", {
			pattern = "copilot-chat",
			callback = function()
				vim.opt_local.number = false
				vim.opt_local.relativenumber = false
			end,
		})

		chat.setup(opts)
	end,
}
