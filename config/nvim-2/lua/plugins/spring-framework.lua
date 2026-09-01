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

  -- Java LSP: nvim-jdtls không có require('jdtls').setup(), nên được
  -- attach thủ công trong ftplugin/java.lua thay vì dùng opts/config ở đây.
  {
    "mfussenegger/nvim-jdtls",
    ft = "java",
  },
}