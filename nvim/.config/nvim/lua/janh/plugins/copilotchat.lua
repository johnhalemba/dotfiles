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
                user      = "  " .. user .. " ",
                assistant = "  Copilot ",
                tool      = "󰊳  Tool ",
            },
            window = {
                layout = "vertical",
                height = 0.5,
                width  = 0.4,
                border = "rounded",
                title  = " Copilot Chat ",
            },
            selection = function(source)
                local select = require("CopilotChat.select")
                return select.visual(source) or select.buffer(source)
            end,
        }
    end,
    keys = function()
        local chat   = require("CopilotChat")
        local select = require("CopilotChat.select")

        -- Visual-selection code actions: { key, prompt, desc }
        local actions = {
            { "e", "Explain how this code works step by step.",                      "Explain Code"    },
            { "r", "Review this code and suggest improvements.",                     "Review Code"     },
            { "f", "Fix any bugs or issues in this code.",                           "Fix Code"        },
            { "o", "Optimize this code for better performance and readability.",     "Optimize Code"   },
            { "d", "Add documentation comments to this code.",                       "Document Code"   },
            { "t", "Generate unit tests for this code.",                             "Generate Tests"  },
        }

        local keys = {
            { "<c-s>",      "<CR>",               ft = "copilot-chat", desc = "Submit Prompt", remap = true },
            { "<leader>c",  group = "Copilot",    mode = { "n", "x" } },
            { "<leader>cc", function() chat.toggle() end,              desc = "Toggle Chat",   mode = { "n", "x" } },
            { "<leader>cx", function() chat.reset() end,               desc = "Clear Chat"   },
            {
                "<leader>cq",
                function()
                    local input = vim.fn.input("Quick Chat: ")
                    if input ~= "" then chat.ask(input) end
                end,
                desc = "Quick Question",
            },
            {
                "<leader>cD",
                function() chat.ask("Help me fix this diagnostic issue.", { selection = select.diagnostics }) end,
                desc = "Fix Diagnostics",
            },
            {
                "<leader>cC",
                function() chat.ask("Write a conventional commit message for these changes.", { selection = select.gitdiff }) end,
                desc = "Commit Message",
            },
        }

        for _, action in ipairs(actions) do
            local key, prompt, desc = action[1], action[2], action[3]
            table.insert(keys, {
                "<leader>c" .. key,
                function() chat.ask(prompt, { selection = select.visual }) end,
                desc = desc,
                mode = "x",
            })
        end

        return keys
    end,
    config = function(_, opts)
        vim.api.nvim_create_autocmd("BufEnter", {
            pattern = "copilot-chat",
            callback = function()
                vim.opt_local.number = false
                vim.opt_local.relativenumber = false
            end,
        })
        require("CopilotChat").setup(opts)
    end,
}
