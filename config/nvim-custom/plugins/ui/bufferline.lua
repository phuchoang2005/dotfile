return {
  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
      "craftzdog/solarized-osaka.nvim",
    },
    keys = {
		{ "<S-l>", "<Cmd>BufferLineCycleNext<CR>", desc = "Next tab" },
		{ "<S-h>", "<Cmd>BufferLineCyclePrev<CR>", desc = "Prev tab" },
	},
    opts = function()
      local colors = require("solarized-osaka.colors").setup()

      local bg = colors.base03
      local selected_bg = colors.base02
      local fg = colors.base0
      local muted_fg = colors.base01

      return {
        options = {
          mode = "buffers",
          always_show_bufferline = true,
          separator_style = "slant",
          show_buffer_close_icons = false,
          show_close_icon = false,
          color_icons = true,
        },

        highlights = {
          fill = {
            bg = bg,
          },

          background = {
            fg = muted_fg,
            bg = bg,
          },

          buffer_visible = {
            fg = muted_fg,
            bg = bg,
            bold = false,
            italic = false,
          },

          buffer_selected = {
            fg = fg,
            bg = selected_bg,
            bold = false,
            italic = false,
          },

          separator = {
            fg = bg,
            bg = bg,
          },

          separator_visible = {
            fg = bg,
            bg = bg,
          },

          separator_selected = {
            fg = bg,
            bg = selected_bg,
          },

          modified_selected = {
            fg = colors.orange,
            bg = selected_bg,
          },

          modified = {
            fg = muted_fg,
            bg = bg,
          },

          modified_visible = {
            fg = muted_fg,
            bg = bg,
          },
        },
      }
    end,
  },
}
