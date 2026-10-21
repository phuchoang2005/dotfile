return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "nvim-telescope/telescope.nvim",
      "b0o/schemastore.nvim",
    },

    config = function()
      -- Disable inlay hints
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          if vim.lsp.inlay_hint then
            vim.lsp.inlay_hint.enable(false, {
              bufnr = args.buf,
            })
          end

          -- Let nvim-highlight-colors render Tailwind swatches without
          -- Neovim's document-color backgrounds covering the class names.
          vim.lsp.document_color.enable(false, { bufnr = args.buf })

          -- Use Telescope for LSP navigation.
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client then
            if client:supports_method("textDocument/hover") then
              vim.keymap.set("n", "K", vim.lsp.buf.hover, { buffer = args.buf, desc = "Hover" })
            end
            local mappings = {
              { "gd", "textDocument/definition", "lsp_definitions", "Goto Definition" },
              { "gr", "textDocument/references", "lsp_references", "References" },
              { "gI", "textDocument/implementation", "lsp_implementations", "Goto Implementation" },
              { "gy", "textDocument/typeDefinition", "lsp_type_definitions", "Goto Type Definition" },
              { "gD", "textDocument/declaration", "lsp_declarations", "Goto Declaration" },
            }
            for _, mapping in ipairs(mappings) do
              if client:supports_method(mapping[2]) then
                local picker = mapping[3]
                vim.keymap.set("n", mapping[1], function()
                  require("telescope.builtin")[picker]({ reuse_win = false })
                end, { buffer = args.buf, desc = mapping[4] })
              end
            end
          end
        end,
      })

      local git_root = function(bufnr, on_dir)
        local root = vim.fs.root(bufnr, { ".git" })
        if root then
          on_dir(root)
        end
      end

      -- CSS
      vim.lsp.config("cssls", { root_dir = git_root })

      -- Tailwind CSS
      vim.lsp.config("tailwindcss", {
        root_dir = git_root,
        settings = {
          tailwindCSS = {
            validate = true,
          },
        },
      })

      -- TypeScript / JavaScript
      vim.lsp.config("vtsls", {
        root_dir = git_root,
        settings = {
          typescript = {
            suggest = {
              completeFunctionCalls = true,
            },
            inlayHints = {
              includeInlayParameterNameHints = "literal",
              includeInlayParameterNameHintsWhenArgumentMatchesName = false,
              includeInlayFunctionParameterTypeHints = true,
              includeInlayVariableTypeHints = false,
              includeInlayPropertyDeclarationTypeHints = true,
              includeInlayFunctionLikeReturnTypeHints = true,
              includeInlayEnumMemberValueHints = true,
            },
          },

          javascript = {
            inlayHints = {
              includeInlayParameterNameHints = "all",
              includeInlayParameterNameHintsWhenArgumentMatchesName = false,
              includeInlayFunctionParameterTypeHints = true,
              includeInlayVariableTypeHints = true,
              includeInlayPropertyDeclarationTypeHints = true,
              includeInlayFunctionLikeReturnTypeHints = true,
              includeInlayEnumMemberValueHints = true,
            },
          },
        },
      })

      -- HTML
      vim.lsp.config("html", { root_dir = git_root })

      -- JSON
      vim.lsp.config("jsonls", {
        root_dir = git_root,
        settings = {
          json = {
            schemas = require("schemastore").json.schemas(),
            validate = { enable = true },
          },
        },
      })

      -- Start ESLint only when the Git project has a config for this file.
      local eslint_configs = {
        "eslint.config.js",
        "eslint.config.mjs",
        "eslint.config.cjs",
        "eslint.config.ts",
        "eslint.config.mts",
        "eslint.config.cts",
        ".eslintrc",
        ".eslintrc.js",
        ".eslintrc.cjs",
        ".eslintrc.json",
        ".eslintrc.yaml",
        ".eslintrc.yml",
      }
      vim.lsp.config("eslint", {
        root_dir = function(bufnr, on_dir)
          local root = vim.fs.root(bufnr, { ".git" })
          if not root then
            return
          end

          local config = vim.fs.find(eslint_configs, {
            path = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)),
            upward = true,
            stop = vim.fs.dirname(root),
            limit = 1,
          })[1]
          if config then
            on_dir(root)
          end
        end,
      })

      -- YAML
      vim.lsp.config("yamlls", {
        root_dir = git_root,
        settings = {
          yaml = {
            keyOrdering = false,
          },
        },
      })

      -- Kotlin sources and Gradle Kotlin DSL scripts share the Kotlin filetype.
      vim.lsp.config("kotlin_language_server", {
        root_dir = function(bufnr, on_dir)
          local file = vim.api.nvim_buf_get_name(bufnr)
          if file == "" then
            return
          end

          local settings = vim.fs.find({ "settings.gradle.kts", "settings.gradle" }, {
            path = vim.fs.dirname(file),
            upward = true,
          })[1]
          local root = settings and vim.fs.dirname(settings)
            or vim.fs.root(bufnr, { "build.gradle.kts", "build.gradle", "pom.xml", ".git" })
            or vim.fs.dirname(file)
          on_dir(root)
        end,
        settings = {
          kotlin = {
            scripts = {
              enabled = true,
              buildScriptsEnabled = true,
            },
          },
        },
      })

      -- Enable language servers
      vim.lsp.enable({
        "cssls",
        "tailwindcss",
        "vtsls",
        "html",
        "jsonls",
        "eslint",
        "yamlls",
        "kotlin_language_server",
      })
    end,
  },
}
