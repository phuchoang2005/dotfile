return {
  {
    "saghen/blink.cmp",

    -- Stable release
    version = "1.*",

    -- Snippet collection
    dependencies = {
      "rafamadriz/friendly-snippets",
    },

    -- Load when entering Insert or Command mode
    event = { "InsertEnter", "CmdlineEnter" },

    opts = {
      -- Default keybindings
      keymap = {
        preset = "default",
      },

      -- Completion sources
      sources = {
        default = {
          "lsp",
          "path",
          "snippets",
          "buffer",
        },
      },

      -- Completion interface
      completion = {
        menu = {
          border = "rounded",
        },

        documentation = {
          auto_show = true,
          window = {
            border = "rounded",
          },
        },
      },

      -- Function signature help
      signature = {
        enabled = true,
        window = {
          border = "rounded",
        },
      },

      -- Use prebuilt Rust fuzzy matcher
      fuzzy = {
        implementation = "rust",
      },
    },
  },
}
