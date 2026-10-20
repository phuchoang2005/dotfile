vim.keymap.set("n", "<M-S-k>", "<cmd>resize +3<cr>", { desc = "Increase height" })
vim.keymap.set("n", "<M-S-j>", "<cmd>resize -3<cr>", { desc = "Decrease height" })
vim.keymap.set("n", "<M-S-h>", "<cmd>vertical resize -3<cr>", { desc = "Decrease width" })
vim.keymap.set("n", "<M-S-l>", "<cmd>vertical resize +3<cr>", { desc = "Increase width" })

vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

vim.keymap.set("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Delete buffer" })
vim.keymap.set("n", "<leader>bo", function()
  local current = vim.api.nvim_get_current_buf()
  for _, buffer in ipairs(vim.api.nvim_list_bufs()) do
    if buffer ~= current and vim.bo[buffer].buflisted then
      pcall(vim.api.nvim_buf_delete, buffer, {})
    end
  end
end, { desc = "Delete other buffers" })
vim.keymap.set("n", "<leader>l", "<cmd>Lazy<cr>", { desc = "Lazy" })

vim.keymap.set("n", "<C-a>", "gg<S-v>G", { desc = "Select all" })

vim.keymap.set("n", "<leader>gg", function()
  vim.cmd.terminal("lazygit")
  vim.cmd.startinsert()
end, { desc = "Open lazygit" })
