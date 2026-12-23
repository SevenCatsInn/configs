require("paq")({
	-- Paq manager
	"savq/paq-nvim",

	-- LSP, Mason, Treesitter
	"neovim/nvim-lspconfig",
	"williamboman/mason.nvim",
	"williamboman/mason-lspconfig.nvim",
	"nvim-treesitter/nvim-treesitter",
	"folke/todo-comments.nvim",

	-- Git
	"tpope/vim-fugitive",
	"lewis6991/gitsigns.nvim",
	"sindrets/diffview.nvim",

	-- LaTeX 
	"lervag/vimtex", 

	-- Search tools
	"nvim-telescope/telescope.nvim",
	"nvim-lua/plenary.nvim", -- telescope dep

	-- Autocompletion
	{"saghen/blink.cmp", branch='v1'},

	-- Theming
	"projekt0n/github-nvim-theme",
	"slugbyte/lackluster.nvim",
	"xiyaowong/transparent.nvim",

	-- Miscellaneous
	"tpope/vim-surround",       -- surround commands
	"petertriho/nvim-scrollbar", -- Add scollbar
	"nvim-tree/nvim-web-devicons", -- Icons
	"stevearc/oil.nvim",        -- Explorer
	"stevearc/aerial.nvim", -- Outline
})



-- *** GENERAL OPTIONS
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.relativenumber = true
vim.opt.clipboard = "unnamedplus"
vim.opt.wrap = false
vim.opt.number = true
vim.opt.smartindent = true
vim.opt.ignorecase = true
vim.opt.laststatus = 3       -- Lines between windows
vim.opt.signcolumn = "yes:2" -- Left gutter size
vim.g.have_nerd_font = true
vim.g.vimtex_quickfix_mode = 0
-- Shell / build options
vim.env.CC = 'gcc' -- Use gcc for compiling treesitter
vim.opt.shell = "zsh" -- Default shellcmdflag (-c) and quoting work for zsh

-- *** THEMING
vim.cmd.colorscheme("github_dark_dimmed")
require("transparent").setup({
	exclude_groups = { 'StatusLine', 'StatusLineNC', 'Todo' },
	extra_groups = {
		'TelescopeNormal',
		'TelescopeBorder',
		'TelescopePromptBorder',
		'TelescopeResultsNormal', 
	},
}) 
-- Custom highlights
-- > Parameters
vim.api.nvim_set_hl(0, '@lsp.type.parameter.python', { fg = '#e8bc76', italic=true }) 
-- > Docstrings
vim.api.nvim_set_hl(0, '@lsp.mod.documentation.python', { fg = '#999999', italic=true}) 
-- > Strings
vim.api.nvim_set_hl(0, 'String', { fg='#669999', italic=true}) 
vim.api.nvim_set_hl(0, 'StatusLine', { bg = '#550055'}) 

-- *** KEYMAPS
vim.g.mapleader = " "
-- Telescope
vim.keymap.set("n", "<leader>f", ":Telescope find_files<cr>")
vim.keymap.set("n", "<leader>b", ":Telescope buffers<cr><esc>")
vim.keymap.set("n", "<leader>g", ":Telescope live_grep<cr>")
vim.keymap.set("n", "<leader>w", ":Telescope grep_string<cr>") --search word under cursor
vim.keymap.set("n", "<leader>s", ":Telescope aerial<cr>") -- search symbols
vim.keymap.set("n", "<leader>'", ":Telescope resume<cr>")
vim.keymap.set("n", "<leader>/", ":Telescope current_buffer_fuzzy_find<cr>")
vim.keymap.set('n', '<leader>d', ":Telescope diagnostics<cr>")
vim.keymap.set('n', '<leader>t', ":Telescope<cr>")

-- LSP
vim.diagnostic.config({
	virtual_text = true,
	jump = {
		on_jump = function(_, bufnr)
			vim.diagnostic.open_float({
				bufnr = bufnr,
				scope = 'cursor',
				focus = false,
			})
		end,
	},
})
vim.keymap.set("n", "gd", vim.lsp.buf.definition)
vim.keymap.set("n", "gD", vim.lsp.buf.declaration)
vim.keymap.set("n", "gi", vim.lsp.buf.implementation)
vim.keymap.set("n", "gr", ":Telescope lsp_references<cr>")
vim.keymap.set("n", "<leader>k", vim.lsp.buf.hover)

vim.keymap.set("n", "<leader>mp", function() vim.diagnostic.jump({ count = -1 }) end)
vim.keymap.set("n", "<leader>mn", function() vim.diagnostic.jump({ count = 1 }) end)
vim.keymap.set("n", "<leader>mm", vim.diagnostic.setloclist) -- open diagnostics pane
vim.cmd [[autocmd BufWritePre * lua vim.lsp.buf.format()]] -- format on save

-- Gitsigns, hunk navigation
vim.keymap.set("n", "<leader>hs", ":Gitsigns stage_hunk<cr>")
vim.keymap.set("n", "<leader>hr", ":Gitsigns reset_hunk<cr>")
vim.keymap.set("n", "<leader>hn", ":Gitsigns next_hunk<cr>")
vim.keymap.set("n", "<leader>hp", ":Gitsigns prev_hunk<cr>")
vim.keymap.set("n", "<leader>hv", ":Gitsigns preview_hunk_inline<cr>")

-- General
vim.keymap.set("n", "<leader>e", ":Oil<cr>") -- Open explorer (Oil)
vim.keymap.set("n", "<esc>", ":noh<cr>") -- esc removes search highlights
vim.keymap.set("n", "yA", "ggyG<C-o>") -- yank all lines
vim.keymap.set("i", "jk", "<esc>:w<cr>l") -- insert mode save by pressing jk

-- Terminal
vim.keymap.set("t", "<esc><esc>", "<C-\\><C-N>") -- exit terminal insert mode w/ 2*esc
vim.keymap.set("t", "<C-l>",  "<C-l>")

-- *** LANGUAGE SPECIFIC BINDS
-- Python string utils
vim.keymap.set("n", "<leader>id", "o\"\"\"<esc>yypO") -- [i]nsert [d]ocstring
vim.keymap.set("n", "<leader>cs", "i\'\'<esc>ha<cr><esc>ll") -- [c]ut [s]tring in two lines
vim.keymap.set("n", "<leader>cf", "i\'f\'<esc>hha<cr><esc>ll") -- [c]ut [f]-string in two lines

-- vimtex
vim.keymap.set("n", "<leader>vv", ":VimtexView<cr>")
vim.keymap.set("n", "<leader>vc", ":VimtexCompile<cr>")

-- *** SETUPS
-- Mason, LSP, Tresitter
require("mason").setup() -- LSP & formatter package manager
require("mason-lspconfig").setup({automatic_enable = true}) -- Autoenable LS from mason
local ts_langs = {"cpp", "python", "lua", "latex"} -- Choose TS languages
require("nvim-treesitter").install(ts_langs) -- Ensure installed
vim.api.nvim_create_autocmd("FileType", { 
  pattern = ts_langs,
  callback = function() vim.treesitter.start() end, -- Autostart treesitter 
})

-- Tresitter does not support TODOs natively
require("todo-comments").setup({ 
	signs = false,
	keywords = {
		DONE = { icon = " ", color = "done" },
	},
	colors = {
		done = { "DiagnosticOk", "#00FF00" }, -- green DONE: 
	},
	highlight = {
		multiline = false,
		after = "",
	}
}) 

-- Blink (autocomplete)
require("blink.cmp").setup({
	signature = { enabled = true },
	appearance = {
		nerd_font_variant = 'normal',
		use_nvim_cmp_as_default = true, -- theme
	},
	fuzzy = {
		prebuilt_binaries = {
			force_version = 'v1.*', -- plugin clone is shallow/untagged at HEAD; pin the v1 release line
		},
	},
})

-- File explorer (oil)
require("oil").setup({
	view_options = {
		sort = { 
			{ "type", "asc" },
			{ "mtime", "desc" },
		}
	}
}) 

require("nvim-web-devicons").setup() -- nerd icons

-- Scrollbar on the right (w/ diagnostics & git)
require("scrollbar").setup({
	scrollbar = { preset = "review" },
	providers = { gitsigns = true }

})

-- *** FUNCTIONS
-- Toggle diagnostic messages
function DiagonsticsToggle()
	vim.diagnostic.enable(
		not vim.diagnostic.is_enabled()
	)
end

-- Toggle Aerial  or focus it
-- NOTE: outline is provided by LSP
function AerialToggleFocus()
	local aerial = require("aerial")
	aerial.setup()
	if not aerial.is_open() then
		aerial.toggle({direction='right'})
	else
		aerial.focus()
	end
end

-- Assign keymaps to the functions above
vim.keymap.set("n", "<leader>o", AerialToggleFocus)
vim.keymap.set("n", "<leader>mt", DiagonsticsToggle)
