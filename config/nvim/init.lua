-- Leader must be set before plugins load
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Options
local o = vim.opt
o.number = true
o.relativenumber = true
o.signcolumn = "yes"
o.cursorline = true
o.termguicolors = true
o.scrolloff = 8
o.wrap = false
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.smartindent = true
o.ignorecase = true
o.smartcase = true
o.splitright = true
o.splitbelow = true
o.undofile = true
o.updatetime = 250
o.clipboard = "unnamedplus" -- share with the system clipboard through wl-copy

-- Keymaps
local map = vim.keymap.set
map("n", "<Esc>", "<cmd>nohlsearch<cr>")
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit" })
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })
map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show diagnostic" })

vim.diagnostic.config({ virtual_text = true })

-- LSP keymaps, added to each buffer a server attaches to
vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        local function lsp(keys, fn, desc)
            map("n", keys, fn, { buffer = args.buf, desc = desc })
        end
        lsp("gd", vim.lsp.buf.definition, "Go to definition")
        lsp("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
        lsp("<leader>ca", vim.lsp.buf.code_action, "Code action")
        lsp("<leader>cf", vim.lsp.buf.format, "Format buffer")
    end,
})

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    vim.fn.system({
        "git", "clone", "--filter=blob:none", "--branch=stable",
        "https://github.com/folke/lazy.nvim.git", lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins", {
    rocks = { enabled = false }, -- no plugin here needs luarocks
    change_detection = { notify = false },
})
