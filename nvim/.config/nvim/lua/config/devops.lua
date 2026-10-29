-- DevOps helpers: kubectl / kustomize / terraform for the current file

-- Run a command for the current file in a split terminal at the bottom
local function run_in_split(cmd)
	vim.cmd("botright 15split")
	vim.cmd.terminal(cmd)
end

vim.keymap.set("n", "<leader>kd", function()
	run_in_split("kubectl diff -f " .. vim.fn.shellescape(vim.fn.expand("%:p")))
end, { desc = "kubectl diff current file" })
vim.keymap.set("n", "<leader>kk", function()
	run_in_split("kustomize build " .. vim.fn.shellescape(vim.fn.expand("%:p:h")))
end, { desc = "kustomize build current dir" })
vim.keymap.set("n", "<leader>Tv", function()
	run_in_split("terraform -chdir=" .. vim.fn.shellescape(vim.fn.expand("%:p:h")) .. " validate")
end, { desc = "terraform validate current dir" })
vim.keymap.set("n", "<leader>Tp", function()
	run_in_split("terraform -chdir=" .. vim.fn.shellescape(vim.fn.expand("%:p:h")) .. " plan")
end, { desc = "terraform plan current dir" })
