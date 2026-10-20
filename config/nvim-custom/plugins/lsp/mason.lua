return {
  {
    "mason-org/mason.nvim",
    opts = {},
  },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = {
        "eslint",
        "vtsls",
        "jsonls",
        "tailwindcss",
        "kotlin_language_server",
      },
      automatic_enable = { exclude = { "ts_ls" } },
    },
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = {
        "prettier",
        "jdtls",
        "ktlint",
      },
    },
  },
}
