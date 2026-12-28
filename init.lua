-- ========================================================================== --
--                               BASIC OPTIONS                                --
-- ========================================================================== --

-- Line numbers
vim.opt.number = true           -- Show line numbers
vim.opt.relativenumber = true   -- Show relative line numbers for faster jumping

-- Tabs & Indentation
vim.opt.smartindent = true      -- Insert indents automatically

-- Search Behavior
vim.opt.hlsearch = false        -- Clear highlights after search finishes
vim.opt.incsearch = true        -- Show search matches while typing
vim.opt.ignorecase = true       -- Ignore case when searching...
vim.opt.smartcase = true        -- ...unless the query contains capital letters

-- UI & System Behavior
vim.opt.termguicolors = true    -- Enable 24-bit RGB colors
vim.opt.scrolloff = 8           -- Keep at least 8 lines visible above/below cursor
vim.opt.signcolumn = "yes"      -- Always show the sign column to prevent layout shifts
vim.opt.mouse = "a"             -- Enable mouse support
vim.opt.clipboard = "unnamedplus" -- Sync Neovim clipboard with system clipboard

-- Highlight on yank
vim.api.nvim_create_autocmd('TextYankPost', {
  group = vim.api.nvim_create_augroup('highlight_yank', { clear = true }),
  callback = function()
    vim.highlight.on_yank({ higroup = 'IncSearch', timeout = 200 })
  end,
})


-- ========================================================================== --
--                                KEYBINDINGS                                 --
-- ========================================================================== --

-- Set the leader key to Space
vim.g.mapleader = " "

-- Practical Shortcuts (Normal Mode)
local keymap = vim.keymap.set
keymap("n", "<leader>pv", vim.cmd.Ex, { desc = "Open file explorer" })
keymap("n", "<C-d>", "<C-d>zz", { desc = "Scroll down and center screen" })
keymap("n", "<C-u>", "<C-u>zz", { desc = "Scroll up and center screen" })


keymap("n", "K", "<cmd>bnext<CR>", { desc = "Next buffer" })
keymap("n", "J", "<cmd>bprevious<CR>", { desc = "Previous buffer" })

-- Clear search highlights easily
keymap("n", "<leader>nh", ":nohlsearch<CR>", { desc = "Clear search highlights" })



-- ========================================================================== --
--                                KEYBINDINGS                                 --
-- ========================================================================== --

vim.api.nvim_create_user_command('LN', 'Leet random difficulty=easy', {})
vim.api.nvim_create_user_command('LNM', 'Leet random difficulty=medium', {})




-- ========================================================================== --
--                             PLUGIN MANAGEMENT                              --
-- ========================================================================== --

-- Bootstrap lazy.nvim (automatically downloads it if missing)

  -- Configure any other settings here. See the documentation for more details.
  -- colorscheme that will be used when installing plugins.
require("config.lazy")

local file = vim.fn.expand("~/.local/state/quickshell/user/generated/nvim.lua")
local function matugen() pcall(dofile, file) end
matugen()
vim.api.nvim_create_autocmd("Signal", { pattern = "SIGUSR1", callback = matugen })
