return {
	{
		"williamboman/mason.nvim",
		lazy = false,
		config = function()
			require("mason").setup()
		end,
	},
	{
		"williamboman/mason-lspconfig.nvim",
		lazy = false,
		opts = {
			-- Los servidores se habilitan explícitamente abajo. Esto evita que
			-- Mason arranque RuboCop (o rust-analyzer) por segunda vez.
			automatic_enable = false,
		},
	},
	{
		"neovim/nvim-lspconfig",
		lazy = false,
		config = function()
			local capabilities = require("cmp_nvim_lsp").default_capabilities()

			vim.lsp.config("*", {
				capabilities = capabilities,
			})

			-- Ruby LSP ya integra el RuboCop declarado por el proyecto. Así los
			-- diagnósticos y el formato usan la misma versión que Bundler/CI.
			vim.lsp.config("ruby_lsp", {
				init_options = {
					formatter = "rubocop",
					linters = { "rubocop" },
				},
			})

			vim.lsp.enable({
				"ruby_lsp",
				"lua_ls",
				"pyright",
				"kotlin_language_server",
			})

			vim.keymap.set("n", "K", vim.lsp.buf.hover, {})
			vim.keymap.set("n", "<leader>gd", vim.lsp.buf.definition, {})
			vim.keymap.set("n", "<leader>gr", vim.lsp.buf.references, {})
			vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, {})
		end,
	},
}
