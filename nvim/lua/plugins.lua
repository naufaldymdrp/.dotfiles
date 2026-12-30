local M = {
    {
        -- treesitter plugins placed here --
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false, -- `main` does not support lazy-loading
        build = function()
            require("configs.nvim-treesitter-config").update()
        end,
        config = function()
            require("configs.nvim-treesitter-config").setup()
        end,
    },
    {
        "windwp/nvim-ts-autotag",
        opts = {},
    },
    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        opts = {},
    },
    -- {
    --     -- neovim lsp and its plugins placed here
    --     "neovim/nvim-lspconfig",
    --     event = { "BufReadPre", "BufNewFile"},
    --     dependencies = {
    --         "williamboman/mason.nvim",
    --         "williamboman/mason-lspconfig.nvim",
    --         "nvimdev/lspsaga.nvim",
    --         "hrsh7th/nvim-cmp",
    --     },
    --     config = function()
    --         require("lsp")
    --     end
    -- },
    {
        "mason-org/mason-lspconfig.nvim",
        event = { "BufReadPre", "BufNewFile"},
        opts = {},
        dependencies = {
                { "mason-org/mason.nvim", opts = {} },
                "neovim/nvim-lspconfig",
                "nvimdev/lspsaga.nvim",
        },
        config = function()
            require("lsp")
        end
    },
    {
        "anomalyco/blood",
        lazy = false,
        config = function(plugin)
            vim.opt.rtp:append(plugin.dir .. "/editors/nvim")
            vim.cmd("runtime! ftdetect/blood.lua")
        end,
    },
    {
        "simrat39/rust-tools.nvim",
        ft = "rust",
        config = function ()
            require("configs.rust-tools-config")
        end
    },
    {
        "hrsh7th/nvim-cmp",
        event = { "InsertEnter", "CmdlineEnter" },
        config = function()
            require("configs/nvim-cmp-config")
        end,
        dependencies = {
            'hrsh7th/cmp-nvim-lsp',
            'hrsh7th/cmp-buffer',
            'hrsh7th/cmp-path',
            'hrsh7th/cmp-cmdline',
            'hrsh7th/nvim-cmp',

            -- For vsnip users.
            -- 'hrsh7th/cmp-vsnip',
            -- 'hrsh7th/vim-vsnip'

            -- For Luasnip users
            "L3MON4D3/LuaSnip",
            "saadparwaiz1/cmp_luasnip",
            "onsails/lspkind.nvim"
        },
    },
    {
        -- lspsaga, new lspsaga completion/ui
        "nvimdev/lspsaga.nvim",
        event = { "BufReadPost", "BufNewFile"},
        dependencies = {
            "nvim-tree/nvim-web-devicons"
        },
        main = "lspsaga",
        opts = {},
        config = function()
            require("lspsaga").setup({
                lightbulb = {
                    sign = false,
                    debounce = 50
                }
            })
        end
    },
    {
        -- For a beautiful colorscheme
        "folke/tokyonight.nvim",
        config = function()
            vim.cmd([[ colorscheme tokyonight-night ]])
        end
    },
    {
        -- a blazing fast nvim statusbar written in Lua
        "nvim-lualine/lualine.nvim",
        event = "VeryLazy",
        dependencies = {
            "folke/tokyonight.nvim"
        },
        main = "lualine",
        opts = {
            options = { theme = "tokyonight" }
        },
    },
    {
        "nvim-telescope/telescope.nvim",
        cmd = "Telescope",
        dependencies = {
            "nvim-lua/plenary.nvim"
        },
    },
    {
        "akinsho/toggleterm.nvim",
        version = "*",
        cmd = {
            "ToggleTerm", "ToggleTermToggleAll", "ToggleTermSetName",
            "ToggleTermSendCurrentLine", "ToggleTermSendVisualLines", "ToggleTermSendVisualSelection",
            "TermExec", "TermNew", "TermSelect",
        },
        config = true,
        keymap = "term"
    },
    {
        "romgrk/barbar.nvim",
        event = "VeryLazy",
        dependencies = {
            "nvim-tree/nvim-web-devicons"
        },
    },
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPost", "BufNewFile"},
        main = "gitsigns",
        opts = {
            current_line_blame = false,
            current_line_blame_formatter = '<author>, <author_time:%Y-%m-%d> - <summary>',
            current_line_blame_opts = {
                delay = 400,
                virt_text_pos = 'eol',
            },
            update_debounce = 1000,
        },
        config = true
    },
    {
        "folke/todo-comments.nvim",
        event = { "BufReadPost", "BufNewFile"},
        main = "todo-comments",
        config = true,
    },
    {
        "folke/trouble.nvim",
        cmd = "Trouble",
        dependencies = {
            "nvim-tree/nvim-web-devicons"
        },
        config = function()
            require("configs.trouble-config")
        end,
    },
    {
        'folke/which-key.nvim',
        event = "VeryLazy",
        config = function()
            require('configs.which-key-config')
        end,
    },
    {
        "lukas-reineke/indent-blankline.nvim",
        event = { "BufReadPost", "BufNewFile"},
        main = "ibl",
        opts = {},
    },
    {
        "nvim-tree/nvim-tree.lua",
        cmd = {
            "NvimTreeToggle", "NvimTreeOpen", "NvimTreeFocus",
            "NvimTreeFindFile", "NvimTreeFindFileToggle",
        },
        init = function()
            -- Opening a directory (`nvim .`, `:e dir`) loads nvim-tree instead of netrw.
            vim.api.nvim_create_autocmd("BufEnter", {
                nested = true,
                callback = function(args)
                    if package.loaded["nvim-tree"] then
                        return true -- nvim-tree handles directories itself from now on
                    end
                    local name = vim.api.nvim_buf_get_name(args.buf)
                    if vim.fn.isdirectory(name) == 1 then
                        require("nvim-tree")
                        require("nvim-tree.actions.tree.open").open_on_directory(name)
                        return true
                    end
                end,
            })
        end,
        opts = {
            git = {
                enable = true,
                timeout = 2000, -- bump from default 400ms
            },
        }
    }
}

return M
