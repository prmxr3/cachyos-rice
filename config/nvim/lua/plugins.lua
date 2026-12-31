local parsers = {
    "bash", "c", "cpp", "css", "go", "html", "javascript", "json", "lua", "markdown",
    "markdown_inline", "python", "query", "rust", "toml", "typescript", "vim", "vimdoc", "yaml",
}

return {
    -- Colorscheme
    {
        "folke/tokyonight.nvim",
        lazy = false,
        priority = 1000,
        config = function()
            -- Recolor Tokyo Night from the wallpaper palette Noctalia writes to
            -- lua/noctalia_palette.lua; without that file the stock colors are used.
            local file = vim.fn.stdpath("config") .. "/lua/noctalia_palette.lua"
            local loaded
            local function apply()
                local stat = vim.uv.fs_stat(file)
                local stamp = stat and (stat.mtime.sec .. "." .. stat.mtime.nsec) or "none"
                if stamp == loaded then return end
                loaded = stamp
                local ok, palette = pcall(dofile, file)
                local colors = require("tokyonight.colors")
                colors.styles.night = nil
                if ok and type(palette) == "table" then
                    colors.styles.night = function()
                        return vim.tbl_deep_extend("force", vim.deepcopy(require("tokyonight.colors.night")), palette)
                    end
                end
                vim.cmd.colorscheme("tokyonight-night")
            end
            apply()
            -- Pick up a new wallpaper when returning to an open Neovim
            vim.api.nvim_create_autocmd("FocusGained", { callback = apply })
        end,
    },

    -- Syntax highlighting
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            require("nvim-treesitter").install(parsers)
            vim.api.nvim_create_autocmd("FileType", {
                callback = function(args)
                    pcall(vim.treesitter.start, args.buf)
                end,
            })
        end,
    },

    -- Fuzzy finder
    {
        "nvim-telescope/telescope.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        cmd = "Telescope",
        keys = {
            { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find files" },
            { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Search text" },
            { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Open buffers" },
            { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Help" },
        },
    },

    -- Language servers
    {
        "mason-org/mason-lspconfig.nvim",
        lazy = false,
        dependencies = {
            { "mason-org/mason.nvim", opts = {} },
            "neovim/nvim-lspconfig",
            "saghen/blink.cmp",
        },
        config = function()
            vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })
            vim.lsp.config("lua_ls", {
                -- Without a project marker lua_ls attaches but analyses nothing
                root_dir = function(bufnr, on_dir)
                    on_dir(vim.fs.root(bufnr, { ".luarc.json", ".stylua.toml", ".git" })
                        or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)))
                end,
                settings = { Lua = { diagnostics = { globals = { "vim" } } } },
            })
            require("mason-lspconfig").setup({ ensure_installed = { "lua_ls", "basedpyright" } })
        end,
    },

    -- Completion
    {
        "saghen/blink.cmp",
        version = "1.*",
        opts = {
            keymap = { preset = "enter" },
            completion = { documentation = { auto_show = true } },
        },
    },

    -- File explorer that edits directories like a buffer
    {
        "stevearc/oil.nvim",
        lazy = false,
        opts = {},
        keys = { { "-", "<cmd>Oil<cr>", desc = "Open parent directory" } },
    },

    -- Git changes in the sign column
    { "lewis6991/gitsigns.nvim", event = "BufReadPre", opts = {} },

    -- Status line
    { "nvim-lualine/lualine.nvim", lazy = false, opts = {} },

    -- Shows available keys while typing a mapping
    { "folke/which-key.nvim", event = "VeryLazy", opts = {} },

    -- Closes brackets and quotes
    { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },
}
