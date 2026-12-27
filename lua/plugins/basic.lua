-- C# convention: 4-space indents, spaces instead of tabs.
-- Scoped to filetype so it doesn't affect Python/Lua defaults elsewhere.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "cs",
  callback = function()
    vim.bo.tabstop = 4
    vim.bo.shiftwidth = 4
    vim.bo.softtabstop = 4
    vim.bo.expandtab = true
  end,
})

return {
  {
    "echasnovski/mini.surround",
    version = false,
    config = function()
      require("mini.surround").setup({
        mappings = {
	    add = 'Sa',
	    delete = 'Sd',
	    find = 'Sf',
	    find_left = 'SF',
	    highlight = 'Sh',
	    replace = 'Sr',
	    update_n_lines = 'Sn',
        },
        -- Define custom surrounds
        custom_surrounds = {
          -- Overwrite 'b' to mean markdown bold instead of brackets
          b = {
            output = { left = "**", right = "**" }
          },
        },
      })
    end,
  },
  {
    "Crysthamus/nvim-file-operations",
    dependencies = {
      -- Uncomment whichever supported plugin(s) you use
      -- "nvim-tree/nvim-tree.lua",
      "nvim-neo-tree/neo-tree.nvim",
      -- "simonmclean/triptych.nvim"
    },
    config = function()
      require("nvim-file-operations").setup()
    end,
  },
{
    's1n7ax/nvim-window-picker',
    name = 'window-picker',
    event = 'VeryLazy',
    version = '2.*',
    config = function()
        require'window-picker'.setup()
    end,
},
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-tree/nvim-web-devicons", -- optional, but recommended
      "s1n7ax/nvim-window-picker"
    },

    config = function ()
    	 window = {
    		position = "left",
    		width = 24,
  		}
    end,
    lazy = false, -- neo-tree will lazily load itself
  },
{
  "windwp/nvim-autopairs",
  event = "InsertEnter",
  config = function()
    require("nvim-autopairs").setup({
	    map_cr = true,
    })
  end,
},
  {
    'nvim-telescope/telescope.nvim', version = '*',

    dependencies = {
        'nvim-lua/plenary.nvim',
        -- optional but recommended
        { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
    },

    config = function ()
	local builtin = require('telescope.builtin')
	vim.keymap.set('n', '<leader>f', builtin.find_files, { desc = 'Telescope find files' })
	vim.keymap.set('n', '<leader>g', builtin.live_grep, { desc = 'Telescope live grep' })
	vim.keymap.set('n', '<leader>b', builtin.buffers, { desc = 'Telescope buffers' })
	-- vim.keymap.set('n', '<leader>f', builtin.help_tags, { desc = 'Telescope help tags' })
    end
  },
{
    "jake-stewart/multicursor.nvim",
    branch = "1.0",
    config = function()
        local mc = require("multicursor-nvim")
        mc.setup()

        local set = vim.keymap.set

        -- Add or skip cursor above/below the main cursor.
        set({"n", "x"}, "<up>", function() mc.lineAddCursor(-1) end)
        set({"n", "x"}, "<down>", function() mc.lineAddCursor(1) end)
        set({"n", "x"}, "<leader><up>", function() mc.lineSkipCursor(-1) end)
        set({"n", "x"}, "<leader><down>", function() mc.lineSkipCursor(1) end)

        -- Add or skip adding a new cursor by matching word/selection
        set({"n", "x"}, "mc", function() mc.matchAddCursor(1) end)
        set({"n", "x"}, "<leader>s", function() mc.matchSkipCursor(1) end)
        set({"n", "x"}, "<leader>N", function() mc.matchAddCursor(-1) end)
        set({"n", "x"}, "md", function() mc.matchSkipCursor(-1) end)

        -- Add and remove cursors with control + left click.
        set("n", "<c-leftmouse>", mc.handleMouse)
        set("n", "<c-leftdrag>", mc.handleMouseDrag)
        set("n", "<c-leftrelease>", mc.handleMouseRelease)

        -- Disable and enable cursors.
        set({"n", "x"}, "<c-q>", mc.toggleCursor)

        -- Mappings defined in a keymap layer only apply when there are
        -- multiple cursors. This lets you have overlapping mappings.
        mc.addKeymapLayer(function(layerSet)

            -- Select a different cursor as the main one.
            layerSet({"n", "x"}, "<left>", mc.prevCursor)
            layerSet({"n", "x"}, "<right>", mc.nextCursor)

            -- Delete the main cursor.
            layerSet({"n", "x"}, "<leader>x", mc.deleteCursor)

            -- Enable and clear cursors using escape.
            layerSet("n", "<esc>", function()
                if not mc.cursorsEnabled() then
                    mc.enableCursors()
                else
                    mc.clearCursors()
                end
            end)
        end)

        -- Customize how cursors look.
        local hl = vim.api.nvim_set_hl
        hl(0, "MultiCursorCursor", { reverse = true })
        hl(0, "MultiCursorVisual", { link = "Visual" })
        hl(0, "MultiCursorSign", { link = "SignColumn"})
        hl(0, "MultiCursorMatchPreview", { link = "Search" })
        hl(0, "MultiCursorDisabledCursor", { reverse = true })
        hl(0, "MultiCursorDisabledVisual", { link = "Visual" })
        hl(0, "MultiCursorDisabledSign", { link = "SignColumn"})
    end
},
{
	"ThePrimeagen/vim-be-good",
},
{
  "akhutsishvili/vim-dojo.nvim",
  cmd = { "VimDojo", "VimDojoStats" },
  keys = {
    { "<leader>vd", "<cmd>VimDojo<cr>", desc = "Vim Dojo" },
    { "<leader>vs", "<cmd>VimDojoStats<cr>", desc = "Vim Dojo Stats" },
  },
  opts = {},
}
}
