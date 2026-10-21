return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        javascript = { "prettier" },
        javascriptreact = { "prettier" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
        json = { "prettier" },
        jsonc = { "prettier" },
        css = { "prettier" },
        html = { "prettier" },
        kotlin = { "ktlint" },
      },
      formatters = {
        ktlint = {
          args = { "--format", "--stdin", "--stdin-path=$FILENAME", "--log-level=none" },
        },
        prettier = {
          prepend_args = {
            "--tab-width",
            "2",
            "--use-tabs",
            "false",
          },
        },
      },
      format_on_save = function(bufnr)
        return {
          timeout_ms = vim.bo[bufnr].filetype == "kotlin" and 5000 or 2000,
          lsp_format = "fallback",
        }
      end,
    },
  },
}
