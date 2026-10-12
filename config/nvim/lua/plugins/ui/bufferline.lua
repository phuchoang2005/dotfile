return {
  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    opts = {
      options = {
        -- Show open buffers. `tabs` only displays Neovim tabpages, so the line
        -- stays empty during normal buffer navigation.
        mode = "buffers",
        always_show_bufferline = true,
        separator_style = "slant",
        show_buffer_close_icons = false,
        show_close_icon = false,
      },
    },
  },
}
