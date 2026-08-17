return {
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    branch = "main",
    config = function()
      -- FIX: Changed from 'configs' to 'config' to match the new API
      local ts_config = require("nvim-treesitter.config")
      
      -- In the new branch, setup takes no global arguments.
      -- Instead, we interact with the system using Neovim's native hooks.
	vim.api.nvim_create_autocmd("FileType", {
	  pattern = { "cs", "python", "lua" },
	  callback = function()
	    vim.treesitter.start()
	  end,
	})
      
      -- To install parsers now, you call the install function directly:
      require("nvim-treesitter").install({ "c_sharp", "python", "lua" })
    end,
  },
}
