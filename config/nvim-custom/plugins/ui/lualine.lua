
return {
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",

    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },

    init = function()
      vim.g.lualine_laststatus = vim.o.laststatus

      if vim.fn.argc(-1) > 0 then
        vim.o.statusline = " "
      end
    end,

    opts = function()
      local icons = {
        diagnostics = {
          Error = " ",
          Warn = " ",
          Info = " ",
          Hint = " ",
        },
        git = {
          added = " ",
          modified = " ",
          removed = " ",
        },
      }

      vim.o.laststatus = 3

      -- Project root from LSP, then Git, then cwd.
      local function root_dir()
        local clients = vim.lsp.get_clients({ bufnr = 0 })

        for _, client in ipairs(clients) do
          if client.config.root_dir then
            local root = client.config.root_dir
            if type(root) == "string" then
              return vim.fn.fnamemodify(root, ":t")
            end
          end
        end

        local git_root = vim.fs.root(0, ".git")
        local root = git_root or vim.fn.getcwd()

        return vim.fn.fnamemodify(root, ":t")
      end

      local function pretty_path()
        local path = vim.fn.expand("%:.")

        if path == "" then
          return "[No Name]"
        end

        return path
      end

      
        local function hl_color(group)
        local hl = vim.api.nvim_get_hl(0, {
            name = group,
            link = false,
        })

        if not hl.fg then
            return {}
        end

        return {
            fg = string.format("#%06x", hl.fg),
        }
        end


      local opts = {
        options = {
          theme = "auto",
          globalstatus = true,
          disabled_filetypes = {
            statusline = {
              "dashboard",
              "alpha",
              "ministarter",
              "snacks_dashboard",
            },
          },
        },

        sections = {
          lualine_a = { "mode" },
          lualine_b = { "branch" },

          lualine_c = {
            root_dir,

            {
              "diagnostics",
              symbols = {
                error = icons.diagnostics.Error,
                warn = icons.diagnostics.Warn,
                info = icons.diagnostics.Info,
                hint = icons.diagnostics.Hint,
              },
            },

            {
              "filetype",
              icon_only = true,
              separator = "",
              padding = { left = 1, right = 0 },
            },

            {
              pretty_path,
            },
          },

          lualine_x = {
            -- Noice command status
            {
              function()
                return require("noice").api.status.command.get()
              end,
              cond = function()
                return package.loaded["noice"]
                  and require("noice").api.status.command.has()
              end,
              color = function()
                return hl_color("Statement")
              end,
            },

            -- Noice mode status
            {
              function()
                return require("noice").api.status.mode.get()
              end,
              cond = function()
                return package.loaded["noice"]
                  and require("noice").api.status.mode.has()
              end,
              color = function()
                return hl_color("Constant")
              end,
            },

            -- DAP debugger
            {
              function()
                return "  " .. require("dap").status()
              end,
              cond = function()
                return package.loaded["dap"]
                  and require("dap").status() ~= ""
              end,
              color = function()
                return hl_color("Debug")
              end,
            },

            -- Lazy plugin updates
            {
              require("lazy.status").updates,
              cond = require("lazy.status").has_updates,
              color = function()
                return hl_color("Special")
              end,
            },

            -- Git diff via gitsigns
            {
              "diff",
              symbols = {
                added = icons.git.added,
                modified = icons.git.modified,
                removed = icons.git.removed,
              },
              source = function()
                local gitsigns = vim.b.gitsigns_status_dict

                if gitsigns then
                  return {
                    added = gitsigns.added,
                    modified = gitsigns.changed,
                    removed = gitsigns.removed,
                  }
                end
              end,
            },
          },

          lualine_y = {
            {
              "progress",
              separator = " ",
              padding = { left = 1, right = 0 },
            },
            {
              "location",
              padding = { left = 0, right = 1 },
            },
          },

          lualine_z = {
            function()
              return " " .. os.date("%R")
            end,
          },
        },

        extensions = { "lazy" },
      }

      -- Optional Trouble symbols integration
      if vim.g.trouble_lualine
        and package.loaded["trouble"]
      then
        local trouble = require("trouble")

        local symbols = trouble.statusline({
          mode = "symbols",
          groups = {},
          title = false,
          filter = { range = true },
          format = "{kind_icon}{symbol.name:Normal}",
          hl_group = "lualine_c_normal",
        })

        if symbols then
          table.insert(opts.sections.lualine_c, {
            symbols.get,
            cond = function()
              return vim.b.trouble_lualine ~= false
                and symbols.has()
            end,
          })
        end
      end

      return opts
    end,

    config = function(_, opts)
      require("lualine").setup(opts)
    end,
  },
}
