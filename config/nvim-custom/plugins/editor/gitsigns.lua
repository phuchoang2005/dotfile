return {
  "lewis6991/gitsigns.nvim",
  event = { "BufReadPre", "BufNewFile" },
  opts = {
    on_attach = function(bufnr)
      local gs = require("gitsigns")
      local function map(mode, key, action, desc)
        vim.keymap.set(mode, key, action, { buffer = bufnr, desc = desc })
      end

      map("n", "]h", function()
        gs.nav_hunk("next")
      end, "Next Hunk")
      map("n", "[h", function()
        gs.nav_hunk("prev")
      end, "Previous Hunk")
      map("n", "<leader>hs", gs.stage_hunk, "Stage Hunk")
      map("v", "<leader>hs", function()
        gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
      end, "Stage Selected Hunk")
      map("n", "<leader>hS", gs.stage_buffer, "Stage Entire File")
      map("n", "<leader>hu", gs.undo_stage_hunk, "Undo Stage Hunk")
      map("n", "<leader>hr", gs.reset_hunk, "Reset Hunk")
      map("n", "<leader>hR", function()
        if vim.fn.confirm("Discard all unstaged changes in this buffer?", "&Yes\n&No", 2) == 1 then
          gs.reset_buffer()
        end
      end, "Reset Buffer")
      map("n", "<leader>hp", gs.preview_hunk, "Preview Hunk")
      map("n", "<leader>hi", gs.preview_hunk_inline, "Preview Hunk Inline")
      map("n", "<leader>hb", gs.toggle_current_line_blame, "Toggle Line Blame")
      map("n", "<leader>hd", function()
        gs.diffthis()
      end, "Diff Against Index")
      map("n", "<leader>hD", function()
        gs.diffthis("~")
      end, "Diff Against Parent Commit")
      map("n", "<leader>ht", gs.toggle_deleted, "Toggle Deleted Lines")
    end,
  },
}
