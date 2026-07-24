local modes = { "n", "i", "v", "x", "s", "o", "t", "c" }

local alt_keys = {
  "<M-h>",
  "<M-j>",
  "<M-k>",
  "<M-l>",
  "<M-H>",
  "<M-J>",
  "<M-K>",
  "<M-L>",
  "<M-1>",
  "<M-2>",
  "<M-3>",
  "<M-4>",
  "<M-5>",
  "<M-6>",
  "<M-7>",
  "<M-8>",
  "<M-9>",
  "<M-0>",
  "<M-Tab>",
  "<M-CR>",
  "<M-/>",
  "<M-,>",
  "<M-.>",
  "<M-Left>",
  "<M-Right>",
  "<M-Up>",
  "<M-Down>",
}

vim.schedule(function()
  for _, mode in ipairs(modes) do
    for _, lhs in ipairs(alt_keys) do
      pcall(vim.keymap.del, mode, lhs)
    end
  end
end)
