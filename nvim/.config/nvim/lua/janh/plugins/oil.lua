return {
    "stevearc/oil.nvim",
    lazy = false,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
        columns = { "icon" },
        view_options = {
            show_hidden = false,
        },
        keymaps = {
            ["<C-h>"] = false, -- free up horizontal-split key (conflicts with tmux nav)
        },
    },
    keys = {
        { "-", "<CMD>Oil<CR>", desc = "Open parent directory" },
    },
}
