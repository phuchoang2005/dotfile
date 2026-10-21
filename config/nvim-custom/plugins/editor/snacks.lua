return {
  "folke/snacks.nvim",
  keys = {
    {
      "<leader>gg",
      function()
        Snacks.lazygit()
      end,
      desc = "Open LazyGit",
    },
    {
      "<leader>gs",
      function()
        Snacks.picker.git_status()
      end,
      desc = "Git Status",
    },
    {
      "<leader>gL",
      function()
        Snacks.picker.git_log({ cwd = vim.fn.getcwd() })
      end,
      desc = "Git Log (cwd)",
    },
    {
      "<leader>gl",
      function()
        Snacks.picker.git_log()
      end,
      desc = "Git Log",
    },
    {
      "<leader>gf",
      function()
        Snacks.picker.git_log_file()
      end,
      desc = "Git File History",
    },
    {
      "<leader>gS",
      function()
        Snacks.picker.git_stash()
      end,
      desc = "Git Stash",
    },
    {
      "<leader>gY",
      function()
        Snacks.gitbrowse({
          notify = false,
          open = function(url)
            vim.fn.setreg("+", url)
          end,
        })
      end,
      desc = "Git Browser Copy",
      mode = { "n", "v" },
    },
    {
      "<leader>gB",
      function()
        Snacks.gitbrowse()
      end,
      desc = "Git Browse",
      mode = { "n", "v" },
    },
  },
  opts = {
    picker = { enabled = true },
    gitbrowse = { enabled = true },
    lazygit = { enabled = true },
  },
}
