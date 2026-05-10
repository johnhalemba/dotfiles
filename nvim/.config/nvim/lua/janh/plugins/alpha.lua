return {
    "goolord/alpha-nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    event = "VimEnter",
    config = function()
        local alpha = require("alpha")
        local dashboard = require("alpha.themes.dashboard")

        dashboard.section.header.val = {
            [[                                                    ]],
            [[ ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗]],
            [[ ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║]],
            [[ ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║]],
            [[ ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║]],
            [[ ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║]],
            [[ ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝]],
        }

        dashboard.section.buttons.val = {
            dashboard.button("f", "  Find file",       "<cmd>Telescope find_files<CR>"),
            dashboard.button("r", "  Recent files",    "<cmd>Telescope oldfiles<CR>"),
            dashboard.button("g", "  Grep text",       "<cmd>Telescope live_grep<CR>"),
            dashboard.button("e", "  New file",        "<cmd>ene <BAR> startinsert<CR>"),
            dashboard.button("c", "  Config",          "<cmd>e ~/.config/nvim/init.lua<CR>"),
            dashboard.button("s", "  Sessionizer",     "<cmd>silent !tmux neww tmux-sessionizer<CR>"),
            dashboard.button("l", "󰒲  Lazy",            "<cmd>Lazy<CR>"),
            dashboard.button("q", "  Quit",            "<cmd>qa<CR>"),
        }

        dashboard.section.header.opts.hl = "AlphaHeader"
        dashboard.section.buttons.opts.hl = "AlphaButtons"
        dashboard.section.footer.opts.hl = "AlphaFooter"

        -- Footer: show plugin count after lazy loads
        vim.api.nvim_create_autocmd("User", {
            pattern = "LazyVimStarted",
            callback = function()
                local stats = require("lazy").stats()
                dashboard.section.footer.val = "⚡ " .. stats.loaded .. "/" .. stats.count .. " plugins loaded in " .. string.format("%.1f", stats.startuptime) .. "ms"
                pcall(vim.cmd.AlphaRedraw)
            end,
        })

        alpha.setup(dashboard.opts)

        -- Disable folding on alpha buffer
        vim.cmd([[autocmd FileType alpha setlocal nofoldenable]])
    end,
}
