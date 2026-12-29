return {
	-- 1. Code Suggestions Engine (UI Popup)
	{
		'saghen/blink.cmp',
		version = '*', -- Uses pre-built release binaries
		opts = {
			keymap = { preset = 'super-tab' }, -- Tab accepts suggestions / jumps snippet placeholders
			sources = {
				default = { 'lsp', 'path', 'snippets', 'buffer' },
			},
		},
	},
	{
		'nvim-lualine/lualine.nvim',
		dependencies = { 'nvim-tree/nvim-web-devicons' }
	},
	{
		"ThePrimeagen/refactoring.nvim",
		dependencies = {
			"lewis6991/async.nvim",
		},
		config = function()
			require("refactoring").setup()
			local keymap = vim.keymap
			keymap.set({ "n", "x" }, "<c-a-m>", function()
				return require("refactoring").extract_func()
			end, { desc = "Extract Function", expr = true })

			keymap.set({ "n", "x" }, "<leader>rv", function()
				return require("refactoring").extract_var()
			end, { desc = "Extract Variable", expr = true })
		end,
	},
	{
		"folke/trouble.nvim",
		opts = {}, -- for default options, refer to the configuration section for custom setup.
		cmd = "Trouble",
		keys = {
			{
				"<leader>xx",
				"<cmd>Trouble diagnostics toggle<cr>",
				desc = "Diagnostics (Trouble)",
			},
			{
				"<leader>xX",
				"<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
				desc = "Buffer Diagnostics (Trouble)",
			},
			{
				"<leader>cs",
				"<cmd>Trouble symbols toggle focus=false<cr>",
				desc = "Symbols (Trouble)",
			},
			{
				"<leader>cl",
				"<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
				desc = "LSP Definitions / references / ... (Trouble)",
			},
			{
				"<leader>xL",
				"<cmd>Trouble loclist toggle<cr>",
				desc = "Location List (Trouble)",
			},
			{
				"<leader>xQ",
				"<cmd>Trouble qflist toggle<cr>",
				desc = "Quickfix List (Trouble)",
			},
		},
	},
	-- 2. LSP Core Configuration
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			"williamboman/mason.nvim",
			"williamboman/mason-lspconfig.nvim",
			"saghen/blink.cmp", 
		},
		config = function()
			-- Initialize Mason to download servers
			-- Roslyn isn't in Mason's core registry, so we add the community
			-- registry that publishes it, alongside the default one.
			require("mason").setup({
				registries = {
					"github:mason-org/mason-registry",
					"github:Crashdummyy/mason-registry",
				},
			})

			-- Automatically download pyright if missing
			-- (roslyn is installed separately below via :MasonInstall roslyn)
			require("mason-lspconfig").setup({
				-- ensure_installed = {
				-- 	"pyright",
				-- },
			})

			-- Shared modern configuration hook when an LSP activates
			vim.api.nvim_create_autocmd("LspAttach", {
				callback = function(args)
					local bufnr = args.buf
					local opts = { buffer = bufnr, remap = false }

					-- Essential LSP Keymaps
					vim.keymap.set("n", "gd", function() vim.lsp.buf.definition() end, opts)       -- Go to Definition
					vim.keymap.set("n", "gf", function() vim.lsp.buf.hover() end, opts)             -- Show Docs
					vim.keymap.set("n", "<leader>vws", function() vim.lsp.buf.workspace_symbol() end, opts)
					vim.keymap.set("n", "<leader>vd", function() vim.diagnostic.open_float() end, opts)  -- Error Popup
					vim.keymap.set("n", "[d", function() vim.diagnostic.goto_next() end, opts)     -- Next Error
					vim.keymap.set("n", "]d", function() vim.diagnostic.goto_prev() end, opts)     -- Prev Error
					vim.keymap.set("n", "<leader>vca", function() vim.lsp.buf.code_action() end, opts) -- Code Fixes
					vim.keymap.set("n", "<leader>vrr", function() vim.lsp.buf.references() end, opts)  -- Find References
					vim.keymap.set("n", "<leader>vrn", function() vim.lsp.buf.rename() end, opts)      -- Rename
				end,
			})

			-- Grab autocomplete pipeline capabilities from blink.cmp
			local capabilities = require('blink.cmp').get_lsp_capabilities()

			-- NATIVE API SETUP (No more lspconfig.*.setup warnings)

			-- 1. Configure Pyright (Python)
			vim.lsp.config("pyright", {
				capabilities = capabilities,
			})
			-- Instantly toggle it active using native engine rules
			vim.lsp.enable("pyright")

			-- 2. Configure Roslyn (C#)
			-- roslyn.nvim (the plugin below) registers the "roslyn" client name
			-- and its own root-dir/solution detection, so we just attach
			-- capabilities here the same way as the other servers.
			vim.lsp.config("roslyn", {
				capabilities = capabilities,
			})
			vim.lsp.enable("roslyn")
		end,
	},

	-- 3. Roslyn C# Language Server
	-- Requires Neovim 0.12+ and the .NET SDK (10+ recommended) on PATH.
	-- Install the server itself with :MasonInstall roslyn after this loads,
	-- since it comes from the custom registry above, not mason-lspconfig.
	{
		"seblyng/roslyn.nvim",
		ft = { "cs", "razor" },
		opts = {
			-- If your solution file lives in a parent directory above where you
			-- typically open nvim (e.g. a monorepo), roslyn otherwise won't find
			-- it and falls back to single-file mode, which is why cross-file
			-- symbols like IDamagable don't resolve.
			broad_search = true,
		},
	},
}
