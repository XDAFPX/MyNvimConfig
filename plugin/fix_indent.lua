-- fix_indent.lua
--
-- A tiny Neovim plugin that reindents the entire buffer using Neovim's
-- own indentation rules (filetype indentexpr / indentkeys / cindent /
-- whatever your ftplugin sets up) when you press a key.
--
-- Install:
--   Drop this file at ~/.config/nvim/plugin/fix_indent.lua
--   (anything under plugin/ is auto-loaded by Neovim on startup)
--
-- Default keymap: <leader>=  in normal mode
-- Change MAP below to whatever you want, e.g. "<F5>" or "<C-i>".

local MAP = "<c-a-L>"

local function fix_indentation()
  -- Save cursor + view so we don't get yanked to the top of the file.
  local view = vim.fn.winsaveview()

  -- gg=G reindents from the first to the last line using Neovim's
  -- normal indent engine for the current filetype.
  vim.cmd("normal! gg=G")

  vim.fn.winrestview(view)
end

vim.keymap.set("n", MAP, fix_indentation, {
  desc = "Fix indentation for the whole buffer",
  silent = true,
})

-- Also expose it as a command, so you can run :FixIndent
-- or map something else to it later without touching this file.
vim.api.nvim_create_user_command("FixIndent", fix_indentation, {
  desc = "Reindent the entire current buffer",
})
