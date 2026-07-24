-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Ép buộc Terminal luôn hiển thị dạng thả nổi (Float) và sửa lỗi sinh thêm cửa sổ

-- vim.keymap.set({ "n", "t" }, "<C-g>", function()
--   Snacks.terminal.toggle(nil, {
--     win = {
--       position = "float", -- Bắt buộc phải là cửa sổ nổi
--       border = "rounded", -- Bo góc cho đẹp
--       width = 0.8, -- Chiếm 80% chiều rộng màn hình
--       height = 0.8, -- Chiếm 80% chiều cao màn hình
--     },
--   })
-- end, { desc = "Toggle Floating Terminal chuẩn" })

-- Giúp Ctrl + C trong Terminal Mode hoạt động như Terminal thuần (ngắt tiến trình log)
vim.keymap.set("t", "<C-c>", "<C-\\><C-n>")
vim.keymap.set("t", "<C-c><C-c>", "<C-c>")

-- Bấm Ctrl + t để mở một Terminal cố định ở cạnh dưới (Bottom Split)
-- vim.keymap.set({ "n", "t" }, "<C-t>", function()
--   Snacks.terminal.toggle(nil, {
--     win = {
--       position = "bottom", -- Cố định ở cạnh dưới
--     },
--     height = 0.3, -- Chiếm 30% chiều cao màn hình (vừa đủ xem log, 70% còn lại để code)
--   })
-- end, { desc = "Mở Terminal theo dõi Log ở cạnh dưới" })

vim.keymap.set("n", "<M-S-k>", "<cmd>resize +3<cr>", { desc = "Tăng chiều cao" })
vim.keymap.set("n", "<M-S-j>", "<cmd>resize -3<cr>", { desc = "Giảm chiều cao" })
vim.keymap.set("n", "<M-S-h>", "<cmd>vertical resize -3<cr>", { desc = "Giảm chiều rộng (Thu hẹp Explorer)" })
vim.keymap.set("n", "<M-S-l>", "<cmd>vertical resize +3<cr>", { desc = "Tăng chiều rộng (Nới rộng Explorer)" })
