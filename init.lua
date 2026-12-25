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
vim.opt.colorcolumn = "80,100"
vim.opt.cmdheight = 0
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
vim.g.netrw_liststyle = 3
vim.cmd.colorscheme [[lunaperche]]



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
vim.keymap.set("n", "<leader>]", [[<cmd>tabnext<CR>]], { desc = "Next Tab" })
vim.keymap.set("n", "<leader>[", [[<cmd>tabprevious<CR>]], { desc = "Previous Tab" })
vim.keymap.set("n", "<leader>x", [[<cmd>q<CR>]], { desc = "Quit" })
vim.keymap.set("n", "<leader>n", [[<cmd>tabnew<CR>]], { desc = "New Tab" })


-- [[ Auto commands ]]
vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("YankHighlight", {}),
  callback = function()
    vim.highlight.on_yank()
  end,
})


-- [[ Plugins ]]
vim.pack.add {
    "https://github.com/nvim-treesitter/nvim-treesitter",
    "https://github.com/neovim/nvim-lspconfig",
    "https://github.com/mason-org/mason.nvim",
    "https://github.com/lewis6991/gitsigns.nvim",
    "https://github.com/nvim-mini/mini.statusline",
    "https://github.com/nvim-mini/mini.comment",
    "https://github.com/nvim-mini/mini.icons",
    "https://github.com/ibhagwan/fzf-lua",
    { src = "https://github.com/saghen/blink.cmp", version = "v1" },
}

local blink = require('blink.cmp')
blink.setup({
    completion = {
        list = {
            selection = { preselect = true, auto_insert = false }
        }
    },
    fuzzy = { implementation = "prefer_rust_with_warning" },
})

local treesitter = require("nvim-treesitter")
treesitter.install({ "c", "lua", "markdown", "markdown_inline" })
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

local MiniStatus = require("mini.statusline")
MiniStatus.setup({
    content = {
        active = function()
            local mode, mode_hl = MiniStatus.section_mode({ trunc_width = 0 })
            local git           = MiniStatus.section_git({ trunc_width = 40 })
            local diff          = MiniStatus.section_diff({ trunc_width = 75 })
            local diagnostics   = MiniStatus.section_diagnostics({ trunc_width = 75 })
            local lsp           = MiniStatus.section_lsp({ trunc_width = 75 })
            local filename      = MiniStatus.section_filename({ trunc_width = 140 })
            local fileinfo      = MiniStatus.section_fileinfo({ trunc_width = 120 })
            local location      = MiniStatus.section_location({ trunc_width = 75 })
            local search        = MiniStatus.section_searchcount({ trunc_width = 75 })

            return MiniStatus.combine_groups({
                { hl = mode_hl,                  strings = { mode } },
                { hl = 'MiniStatuslineDevinfo',  strings = { git, diff, diagnostics, lsp } },
                '%<', -- Mark general truncate point
                { hl = 'MiniStatuslineFilename', strings = { filename } },
                '%=', -- End left alignment
                { hl = 'MiniStatuslineFileinfo', strings = { fileinfo } },
                { hl = mode_hl,                  strings = { search, location } },
            })
        end
    },
})

require("gitsigns").setup()
require("mini.icons").setup()
require("mini.comment").setup()
local fzf_lua = require("fzf-lua")

vim.keymap.set("n", "<leader>ff", fzf_lua.files, { desc = "File find" })
vim.keymap.set("n", "<leader>fg", fzf_lua.git_files, { desc = "File git" })
vim.keymap.set("n", "<leader>sl", fzf_lua.live_grep, { desc = "Search grep live" })
vim.keymap.set("n", "<leader>sw", fzf_lua.grep_cword, { desc = "Search word" })
vim.keymap.set("n", "<leader>/",  fzf_lua.grep_curbuf, { desc = "Search grep current buffer"})


-- [[ LSP ]]
require("mason").setup()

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
