-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Help Ctrl + C in Terminal Mode work like a plain terminal (kill the log process)
vim.keymap.set("t", "<C-c>", "<C-\\><C-n>")
vim.keymap.set("t", "<C-c><C-c>", "<C-c>")

vim.keymap.set("n", "<M-S-k>", "<cmd>resize +3<cr>", { desc = "Increase height" })
vim.keymap.set("n", "<M-S-j>", "<cmd>resize -3<cr>", { desc = "Decrease height" })
vim.keymap.set("n", "<M-S-h>", "<cmd>vertical resize -3<cr>", { desc = "Decrease width (Collapse Explorer)" })
vim.keymap.set("n", "<M-S-l>", "<cmd>vertical resize +3<cr>", { desc = "Increase width (Expand Explorer)" })

vim.keymap.set("n", "<leader>e", function()
  Snacks.explorer()
end, { desc = "Explorer" })
