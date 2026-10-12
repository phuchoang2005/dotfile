-- telescope-file-browser currently makes willRenameFiles requests with a
-- zero-millisecond timeout. JDTLS needs time to calculate a package refactor,
-- so use a bounded synchronous request before changing files on disk.
local function configure_file_browser_lsp()
  local fb_lsp = require("telescope._extensions.file_browser.lsp")
  local methods = vim.lsp.protocol.Methods
  local timeout_ms = 10000

  local function rename_params(rename_map)
    return {
      files = vim.tbl_map(function(old_name)
        return {
          oldUri = vim.uri_from_fname(old_name),
          newUri = vim.uri_from_fname(rename_map[old_name]),
        }
      end, vim.tbl_keys(rename_map)),
    }
  end

  fb_lsp.will_rename_files = function(rename_map)
    local params = rename_params(rename_map)
    for _, client in ipairs(vim.lsp.get_clients({ method = methods.workspace_willRenameFiles })) do
      local response, reason = client.request_sync(methods.workspace_willRenameFiles, params, timeout_ms, 0)
      if response == nil then
        vim.notify(
          string.format("LSP rename refactor timed out or failed: %s", reason or "unknown error"),
          vim.log.levels.ERROR,
          { title = "Telescope file browser" }
        )
      elseif response.err ~= nil then
        vim.notify(
          string.format("LSP rename refactor failed: %s", response.err.message or vim.inspect(response.err)),
          vim.log.levels.ERROR,
          { title = "Telescope file browser" }
        )
      elseif response.result ~= nil then
        vim.lsp.util.apply_workspace_edit(response.result, client.offset_encoding)
      end
    end
  end

  fb_lsp.did_rename_files = function(rename_map)
    local params = rename_params(rename_map)
    for _, client in ipairs(vim.lsp.get_clients({ method = methods.workspace_didRenameFiles })) do
      if not client.notify(methods.workspace_didRenameFiles, params) then
        vim.notify("Could not notify LSP after moving files", vim.log.levels.WARN, { title = "Telescope file browser" })
      end
    end
  end
end

-- Telescope's built-in move action does not notify LSP clients. Keep its UI
-- behavior, but surround the filesystem move with file-operation requests so
-- JDTLS can update Java imports, package declarations, and usages.
local function move_with_lsp_refactor(prompt_bufnr)
  local action_state = require("telescope.actions.state")
  local fb_lsp = require("telescope._extensions.file_browser.lsp")
  local fb_utils = require("telescope._extensions.file_browser.utils")
  local Path = require("plenary.path")

  local picker = action_state.get_current_picker(prompt_bufnr)
  local finder = picker.finder
  local selections = fb_utils.get_selected_files(prompt_bufnr, false)
  if vim.tbl_isempty(selections) then
    fb_utils.notify("actions.move", { msg = "No selection to be moved!", level = "WARN", quiet = finder.quiet })
    return
  end

  local target = finder.files and finder.path or action_state.get_selected_entry().value
  local moves, skipped = {}, {}
  for _, selection in ipairs(selections) do
    local source = selection:absolute()
    local name = vim.fs.basename(source)
    local destination = Path:new({ target, name }):absolute()
    if Path:new(destination):exists() then
      table.insert(skipped, name)
    else
      table.insert(moves, { selection = selection, source = source, destination = destination, name = name })
    end
  end

  local rename_map = {}
  for _, move in ipairs(moves) do
    rename_map[move.source] = move.destination
  end
  if next(rename_map) then
    fb_lsp.will_rename_files(rename_map)
  end

  local moved = {}
  for _, move in ipairs(moves) do
    move.selection:rename({ new_name = move.destination })
    if move.selection:is_dir() then
      fb_utils.rename_dir_buf(move.source, move.destination)
    else
      fb_utils.rename_buf(move.source, move.destination)
    end
    table.insert(moved, move.name)
    if #moves == 1 then
      fb_utils.selection_callback(picker, move.destination)
    end
  end

  if next(rename_map) then
    fb_lsp.did_rename_files(rename_map)
  end

  local message = ""
  if not vim.tbl_isempty(moved) then
    message = "Moved: " .. table.concat(moved, ", ")
  end
  if not vim.tbl_isempty(skipped) then
    message = message ~= "" and (message .. "\n") or message
    message = message .. "Skipping existing: " .. table.concat(skipped, ", ")
  end
  fb_utils.notify("actions.move", { msg = message, level = "INFO", quiet = finder.quiet })
  picker:refresh(finder, { reset_prompt = true })
end

return {
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      {
        "nvim-telescope/telescope-fzf-native.nvim",
        build = "make",
      },
      "nvim-telescope/telescope-file-browser.nvim",
    },
    opts = function(_, opts)
      configure_file_browser_lsp()

      opts.extensions = opts.extensions or {}
      opts.extensions.file_browser = opts.extensions.file_browser or {}
      -- Snacks' vim.ui.input callback can be cancelled when it is opened from
      -- Telescope's normal-mode picker.  The file browser then interprets the
      -- missing "y" response as an aborted delete.  Its built-in confirm()
      -- prompt is synchronous and reliable for destructive operations.
      opts.extensions.file_browser.use_ui_input = false
      opts.extensions.file_browser.mappings = opts.extensions.file_browser.mappings or {}
      opts.extensions.file_browser.mappings.i = opts.extensions.file_browser.mappings.i or {}
      opts.extensions.file_browser.mappings.n = opts.extensions.file_browser.mappings.n or {}

      opts.extensions.file_browser.mappings.i["<A-m>"] = move_with_lsp_refactor
      opts.extensions.file_browser.mappings.n.m = move_with_lsp_refactor
    end,
    keys = {
      {
        ";f",
        function()
          require("telescope.builtin").find_files({
            no_ignore = false,
            hidden = true,
          })
        end,
        desc = "Find Files",
      },
      {
        "<leader>/",
        function()
          require("telescope.builtin").live_grep({
            additional_args = { "--hidden" },
          })
        end,
        desc = "Grep",
      },
      {
        "<leader>,",
        function()
          require("telescope.builtin").buffers()
        end,
        desc = "Switch Buffer",
      },
      {
        "<leader>sd",
        function()
          require("telescope.builtin").diagnostics()
        end,
        desc = "Diagnostics",
      },
      {
        ";s",
        function()
          require("telescope.builtin").treesitter()
        end,
        desc = "Treesitter Symbols",
      },
      {
        ";c",
        function()
          require("telescope.builtin").lsp_incoming_calls()
        end,
        desc = "LSP Incoming Calls",
      },
      {
        "sf",
        function()
          local telescope = require("telescope")
          local function telescope_buffer_dir()
            return vim.fn.expand("%:p:h")
          end

          telescope.extensions.file_browser.file_browser({
            path = "%:p:h",
            cwd = telescope_buffer_dir(),
            respect_gitignore = false,
            hidden = true,
            grouped = true,
            previewer = false,
            initial_mode = "normal",
            layout_config = {
              height = 40,
            },
          })
        end,
        desc = "File Browser (Current Buffer Directory)",
      },
    },
  },
  {
    "folke/snacks.nvim",
    opts = {
      explorer = {
        enabled = false,
      },
    },
  },
}
