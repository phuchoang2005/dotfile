return {

  -- JSON: config, REST body, OpenAPI, package metadata
  { import = "lazyvim.plugins.extras.lang.json" },

  -- Dockerfile / docker-compose support
  { import = "lazyvim.plugins.extras.lang.docker" },

  -- .env support
  {
    "ellisonleao/dotenv.nvim",
    lazy = false,
    opts = {},
  },

  -- Hiển thị lỗi đẹp hơn
  {
    "folke/trouble.nvim",
    opts = {},
  },

  -- Todo comments: TODO, FIXME, NOTE
  {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
  },

  -- Git signs trong editor
  {
    "lewis6991/gitsigns.nvim",
    opts = {},
  },

  -- Cấu hình thêm cho Java LSP
  {
    "mfussenegger/nvim-jdtls",
    opts = function(_, opts)
      opts = opts or {}

      opts.settings = vim.tbl_deep_extend("force", opts.settings or {}, {
        java = {
          configuration = {
            updateBuildConfiguration = "interactive",

            -- Sửa path này đúng với máy của bạn
            runtimes = {
              {
                name = "JavaSE-21",
                path = os.getenv("JAVA_HOME"),
                default = true,
              },
            },
          },

          maven = {
            downloadSources = true,
          },

          referencesCodeLens = {
            enabled = true,
          },

          implementationsCodeLens = {
            enabled = true,
          },

          signatureHelp = {
            enabled = true,
          },

          completion = {
            importOrder = {
              "java",
              "javax",
              "jakarta",
              "org",
              "com",
            },

            favoriteStaticMembers = {
              "org.junit.jupiter.api.Assertions.*",
              "org.mockito.Mockito.*",
              "org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*",
              "org.springframework.test.web.servlet.result.MockMvcResultMatchers.*",
            },
          },

          sources = {
            organizeImports = {
              starThreshold = 9999,
              staticStarThreshold = 9999,
            },
          },

          codeGeneration = {
            useBlocks = true,
          },
        },
      })

      return opts
    end,
  },
}
