return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  init = function()
    vim.api.nvim_create_autocmd("UIEnter", {
      once = true,
      callback = function()
        if vim.fn.argc(-1) ~= 1 then
          return
        end

        local arg = vim.fn.argv(0)
        if vim.fn.isdirectory(arg) ~= 1 then
          return
        end

        local directory = vim.fn.fnamemodify(arg, ":p")
        local buffer = vim.api.nvim_get_current_buf()
        vim.api.nvim_set_current_dir(directory)
        vim.cmd.argdelete()
        vim.bo[buffer].swapfile = false
        vim.api.nvim_buf_set_name(buffer, "")
        if vim.api.nvim_buf_line_count(buffer) > 1 or vim.api.nvim_buf_get_lines(buffer, 0, 1, false)[1] ~= "" then
          vim.bo[buffer].modifiable = true
          vim.api.nvim_buf_set_lines(buffer, 0, -1, false, { "" })
          vim.bo[buffer].modified = false
        end
      end,
    })
  end,
  opts = {
    dashboard = {
      enabled = true,
      preset = {
        keys = {
          { icon = "💁 ", key = "f", desc = "Find File", action = "<leader> " },
          { icon = "👌", key = "n", desc = "New File", action = ":ene | startinsert" },
          { icon = "🙈", key = "g", desc = "Find Text", action = "<leader>/" },
          { icon = "😴", key = "l", desc = "Lazy", action = ":Lazy", enabled = package.loaded.lazy ~= nil },
          { icon = "🫷", key = "q", desc = "Quit", action = ":qa" },
        },
        header = [[
██████╗ ███████╗██╗  ██╗ ██████╗ ██╗     ██████╗     ██╗   ██╗ ██████╗ ██╗   ██╗██████╗     ██████╗  ██████╗ ███████╗███████╗
██╔══██╗██╔════╝██║  ██║██╔═══██╗██║     ██╔══██╗    ╚██╗ ██╔╝██╔═══██╗██║   ██║██╔══██╗    ██╔══██╗██╔═══██╗██╔════╝██╔════╝
██████╔╝█████╗  ███████║██║   ██║██║     ██║  ██║     ╚████╔╝ ██║   ██║██║   ██║██████╔╝    ██████╔╝██║   ██║███████╗███████╗
██╔══██╗██╔══╝  ██╔══██║██║   ██║██║     ██║  ██║      ╚██╔╝  ██║   ██║██║   ██║██╔══██╗    ██╔══██╗██║   ██║╚════██║╚════██║
██████╔╝███████╗██║  ██║╚██████╔╝███████╗██████╔╝       ██║   ╚██████╔╝╚██████╔╝██║  ██║    ██████╔╝╚██████╔╝███████║███████║
╚═════╝ ╚══════╝╚═╝  ╚═╝ ╚═════╝ ╚══════╝╚═════╝        ╚═╝    ╚═════╝  ╚═════╝ ╚═╝  ╚═════╝ ╚══════╝╚══════╝╚══════╝
]],
      },
    },
    explorer = { enabled = false },
  },
}
