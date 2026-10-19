
return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "nvim-telescope/telescope.nvim",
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

          -- Go to definition using Telescope
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client and client:supports_method("textDocument/definition") then
            vim.keymap.set("n", "gd", function()
              require("telescope.builtin").lsp_definitions({
                reuse_win = false,
              })
            end, {
              buffer = args.buf,
              desc = "Goto Definition",
            })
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
      vim.lsp.config("cssls", {})

      -- Tailwind CSS
      vim.lsp.config("tailwindcss", {
        root_dir = git_root,
      })

      -- TypeScript / JavaScript
      vim.lsp.config("ts_ls", {
        root_dir = git_root,
        single_file_support = false,

        settings = {
          typescript = {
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
      vim.lsp.config("html", {})

      -- YAML
      vim.lsp.config("yamlls", {
        settings = {
          yaml = {
            keyOrdering = false,
          },
        },
      })

      -- Enable language servers
      vim.lsp.enable({
        "cssls",
        "tailwindcss",
        "ts_ls",
        "html",
        "yamlls",
      })
    end,
  },
}
