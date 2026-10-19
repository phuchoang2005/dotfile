vim.keymap.set("n", "<M-S-k>", "<cmd>resize +3<cr>", { desc = "Increase height" })
vim.keymap.set("n", "<M-S-j>", "<cmd>resize -3<cr>", { desc = "Decrease height" })
vim.keymap.set("n", "<M-S-h>", "<cmd>vertical resize -3<cr>", { desc = "Decrease width" })
vim.keymap.set("n", "<M-S-l>", "<cmd>vertical resize +3<cr>", { desc = "Increase width" })
