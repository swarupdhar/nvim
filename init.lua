-- [[ Options ]]
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.wrap = false
vim.opt.scrolloff = 8
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.autoindent = true
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"
vim.opt.colorcolumn = "80"
vim.opt.cmdheight = 1
vim.opt.completeopt = "menuone,noinsert,noselect"
vim.opt.conceallevel = 0
vim.opt.concealcursor = ""
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = false
vim.opt.incsearch = true
vim.opt.backup = false
vim.opt.writebackup = false
vim.opt.swapfile = false
vim.opt.undofile = false
vim.opt.autoread = true
vim.opt.autowrite = false
vim.opt.hidden = true
vim.opt.errorbells = false
vim.opt.backspace = "indent,eol,start"
vim.opt.autochdir = false
vim.opt.iskeyword:append("-")
vim.opt.path:append("**")
vim.opt.mouse = "a"
vim.opt.modifiable = true
vim.opt.encoding = "UTF-8"
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.showmode = false
vim.g.netrw_banner = 0


-- [[ Keymaps ]]
vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.keymap.set("n", "<ESC>", [[<cmd>nohlsearch<CR>]])
vim.keymap.set("n", "n", [[nzzzv]], { desc = "Next search result (centered)" })
vim.keymap.set("n", "N", [[Nzzzv]], { desc = "Previous search result (centered)" })
vim.keymap.set("n", "<C-d>", [[<C-d>zz]], { desc = "Half page down (centered)" })
vim.keymap.set("n", "<C-u>", [[<C-u>zz]], { desc = "Half page up (centered)" })
vim.keymap.set({ "n", "x" }, "<leader>p", [["_dP]], { desc = "Paste without yanking" })
vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]], { desc = "Delete without yanking" })
vim.keymap.set("n", "<C-h>", [[<C-w>h]], { desc = "Move to left window" })
vim.keymap.set("n", "<C-j>", [[<C-w>j]], { desc = "Move to bottom window" })
vim.keymap.set("n", "<C-k>", [[<C-w>k]], { desc = "Move to top window" })
vim.keymap.set("n", "<C-l>", [[<C-w>l]], { desc = "Move to right window" })
vim.keymap.set("n", "<leader>\\", [[<cmd>vsplit<CR>]], { desc = "Split window vertically" })
vim.keymap.set("n", "<leader>-", [[<cmd>split<CR>]], { desc = "Split window horizontally" })
vim.keymap.set("x", "J", [[:m '>+1<CR>gv=gv]], { noremap = true, silent = true })
vim.keymap.set("x", "K", [[:m '<-2<CR>gv=gv]], { noremap = true, silent = true })
vim.keymap.set("n", "k", [[v:count == 0 ? "gk" : "k"]], { expr = true, silent = true })
vim.keymap.set("n", "j", [[v:count == 0 ? "gj" : "j"]], { expr = true, silent = true })
vim.keymap.set("n", "<leader>`", [[<cmd>b#<cr>]], { desc = "Switch to previous buffer" })
vim.keymap.set("n", "<leader>fe", [[<cmd>Explore<CR>]], { desc = "[F]ile [E]xplore" })
vim.keymap.set("n", "<leader>fq", [[<cmd>q!<CR>]], { desc = "[F]orce [Q]uit" })


-- [[ Auto commands ]]
vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("YankHighlight", {}),
  callback = function()
    vim.highlight.on_yank()
  end,
})


-- [[ Plugins ]]
vim.pack.add {
    "https://github.com/bluz71/vim-moonfly-colors",
    "https://github.com/nvim-treesitter/nvim-treesitter",
    "https://github.com/neovim/nvim-lspconfig",
    "https://github.com/mason-org/mason.nvim",
    "https://github.com/lewis6991/gitsigns.nvim",
    "https://github.com/nvim-mini/mini.statusline",
    "https://github.com/nvim-mini/mini.comment",
    "https://github.com/nvim-mini/mini.completion",
    "https://github.com/nvim-mini/mini.extra",
    "https://github.com/nvim-mini/mini.pick",
}

vim.cmd.colorscheme [[moonfly]]

local treesitter = require("nvim-treesitter")

local ensure_installed = {
    "c", "lua", "markdown", "markdown_inline"
}

treesitter.install(ensure_installed)

vim.api.nvim_create_autocmd("FileType", {
	pattern = "*",
	callback = function(args)
		local buf = args.buf
		local ft = vim.bo[buf].filetype

		local lang = vim.treesitter.language.get_lang(ft)
		if not lang then
			return
		end

		local ok_add = pcall(vim.treesitter.language.add, lang)
		if not ok_add then
			return
		end

		pcall(vim.treesitter.start, buf, lang)
	end,
})

require("gitsigns").setup()
require("mini.statusline").setup()
require("mini.comment").setup()
require("mini.completion").setup { lsp_completion = { auto_setup = true } }
local mini_extra = require("mini.extra")
local mini_pick = require("mini.pick")

mini_extra.setup()
mini_pick.setup()

vim.keymap.set("n", "<leader>ff", mini_pick.builtin.files, { desc = "File find" })
vim.keymap.set(
    "n",
    "<leader>fg",
    function ()
        mini_pick.builtin.files { tool = "git" }
    end, 
    { desc = "File git" }
)
vim.keymap.set(
    "n",
    "<leader>sg",
    mini_pick.builtin.grep_live,
    { desc = "Search grep live" }
)
vim.keymap.set("n",
    "<leader>sw",
    function()
        mini_pick.builtin.grep({ pattern = vim.fn.expand("<cword>") })
    end,
    { desc = "Search word" }
)
vim.keymap.set(
    "n",
    "<leader>sk",
    function()
        mini_extra.pickers.keymaps()
    end,
    { desc = 'Search keymaps' }
)


-- [[ LSP ]]
require("mason").setup()

local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities = vim.tbl_deep_extend("force", capabilities, require("mini.completion").get_lsp_capabilities())

vim.lsp.config("*", { capabilities = capabilities })

vim.lsp.config("lua_ls", {
    settings = {
        Lua = {
            diagnostics = { globals = { "vim" } },
        },
    },
})

vim.lsp.enable({
    "lua_ls",
})

vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
vim.keymap.set("n", "<leader>gD", vim.diagnostic.open_float, { desc = "Show line diagnostics" })
