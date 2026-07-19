-- =============================================================================
-- Neovim Configuration — Developer Edition
-- =============================================================================
-- Lazy.nvim | Catppuccin Mocha | LSP + Treesitter + Telescope + Copilot
-- =============================================================================

-- ─── Bootstrap Lazy.nvim ───────────────────────────────────────────────────
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

-- ─── Basic Settings ─────────────────────────────────────────────────────────
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.cursorcolumn = false
vim.opt.signcolumn = "yes"
vim.opt.list = true
vim.opt.listchars = { trail = "·", tab = "→ ", extends = "›", precedes = "‹" }
vim.opt.termguicolors = true
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.wrap = false
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = true
vim.opt.incsearch = true
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.updatetime = 300
vim.opt.timeoutlen = 500
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undodir = os.getenv("HOME") .. "/.vim/undodir"
vim.opt.undofile = true
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.colorcolumn = "100"
vim.opt.pumheight = 10
vim.opt.showmode = false        -- We have the status line
vim.opt.completeopt = "menu,menuone,noselect"
vim.opt.shortmess:append "c"   -- Don't show ins-completion-menu messages

-- ─── Keymaps ────────────────────────────────────────────────────────────────
local map = vim.keymap.set
local opts = { noremap = true, silent = true }

-- Leader key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Better navigation
map("n", "<C-h>", "<C-w>h", opts)
map("n", "<C-j>", "<C-w>j", opts)
map("n", "<C-k>", "<C-w>k", opts)
map("n", "<C-l>", "<C-w>l", opts)

-- Better indentation
map("v", "<", "<gv", opts)
map("v", ">", ">gv", opts)

-- Maintain visual mode after indent
map("v", "<", "<gv", opts)
map("v", ">", ">gv", opts)

-- Move selected line/block in visual mode
map("v", "J", ":m '>+1<CR>gv=gv", opts)
map("v", "K", ":m '<-2<CR>gv=gv", opts)

-- Better paste: don't overwrite register
map("x", "p", '"_dP', opts)

-- Quick save & quit
map("n", "<C-s>", ":w<CR>", opts)
map("n", "<C-q>", ":q<CR>", opts)

-- Stay in place when joining lines
map("n", "J", "mzJ`z", opts)

-- Quick escape from terminal
map("t", "<Esc>", "<C-\\><C-n>", opts)

-- Clear highlights
map("n", "<Esc>", ":nohlsearch<CR>", opts)

-- ─── Plugins ────────────────────────────────────────────────────────────────
require("lazy").setup({
    -- ── Theme ───────────────────────────────────────────────────────────────
    {
        "catppuccin/nvim",
        name = "catppuccin",
        priority = 1000,
        config = function()
            require("catppuccin").setup({
                flavour = "mocha",
                transparent_background = true,
                term_colors = true,
                styles = {
                    comments = { "italic" },
                    conditionals = { "italic" },
                    loops = {},
                    functions = {},
                    keywords = {},
                    strings = {},
                    variables = {},
                    numbers = {},
                    booleans = {},
                    properties = {},
                    types = {},
                    operators = {},
                },
                integrations = {
                    telescope = true,
                    mason = true,
                    lsp_trouble = true,
                    cmp = true,
                    lualine = true,
                    gitsigns = true,
                    nvimtree = true,
                    treesitter = true,
                    notify = false,
                    mini = {
                        enabled = true,
                        indentscope_color = "",
                    },
                },
                custom_highlights = function(colors)
                    return {
                        CursorLine = { bg = colors.surface0 },
                        ColorColumn = { bg = colors.base },
                    }
                end,
            })
            vim.cmd.colorscheme("catppuccin-mocha")
        end,
    },

    -- ── Status Line ─────────────────────────────────────────────────────────
    {
        "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            require("lualine").setup({
                options = {
                    theme = "catppuccin",
                    icons_enabled = true,
                    component_separators = { left = "", right = "" },
                    section_separators = { left = "", right = "" },
                    disabled_filetypes = { statusline = { "dashboard", "alpha" } },
                },
                sections = {
                    lualine_a = { "mode" },
                    lualine_b = { "branch", "diff" },
                    lualine_c = { "filename" },
                    lualine_x = { "diagnostics", "filetype", "filesize" },
                    lualine_y = { "progress" },
                    lualine_z = { "location" },
                },
            })
        end,
    },

    -- ── File Explorer ──────────────────────────────────────────────────────
    {
        "nvim-tree/nvim-tree.lua",
        cmd = { "NvimTreeToggle", "NvimTreeFocus" },
        keys = {
            { "<leader>e", ":NvimTreeToggle<CR>", desc = "Toggle file explorer" },
            { "<leader>E", ":NvimTreeFocus<CR>", desc = "Focus file explorer" },
        },
        config = function()
            require("nvim-tree").setup({
                git = { enable = true },
                renderer = {
                    icons = {
                        glyphs = {
                            folder = { arrow_closed = "", arrow_open = "" },
                        },
                    },
                },
            })
        end,
    },

    -- ── Fuzzy Finder ───────────────────────────────────────────────────────
    {
        "nvim-telescope/telescope.nvim",
        tag = "0.1.8",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-telescope/telescope-fzf-native.nvim",
            build = "make",
        },
        keys = {
            { "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Find files" },
            { "<leader>fg", "<cmd>Telescope live_grep<CR>", desc = "Live grep" },
            { "<leader>fb", "<cmd>Telescope buffers<CR>", desc = "Find buffers" },
            { "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "Help tags" },
            { "<leader>fr", "<cmd>Telescope oldfiles<CR>", desc = "Recent files" },
            { "<leader>fs", "<cmd>Telescope grep_string<CR>", desc = "Search string" },
            { "<leader>fk", "<cmd>Telescope keymaps<CR>", desc = "Keymaps" },
        },
        config = function()
            require("telescope").setup({
                defaults = {
                    mappings = {
                        i = {
                            ["<C-j>"] = "move_selection_next",
                            ["<C-k>"] = "move_selection_previous",
                        },
                    },
                    layout_config = {
                        horizontal = { width = 0.8, preview_width = 0.5 },
                    },
                },
                extensions = {
                    fzf = { fuzzy = true, override_generic_solver = true },
                },
            })
            require("telescope").load_extension("fzf")
        end,
    },

    -- ── Syntax Highlighting ────────────────────────────────────────────────
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        config = function()
            require("nvim-treesitter.configs").setup({
                ensure_installed = {
                    "lua", "vim", "vimdoc", "query",
                    "javascript", "typescript", "tsx",
                    "python", "rust", "go", "gomod",
                    "bash", "json", "yaml", "toml",
                    "html", "css", "scss",
                    "markdown", "markdown_inline",
                    "c", "cpp", "java",
                    "sql", "dockerfile", "gitignore",
                },
                auto_install = true,
                highlight = { enable = true },
                indent = { enable = true },
                incremental_selection = {
                    enable = true,
                    keymaps = {
                        init_selection = "gnn",
                        node_incremental = "grn",
                        scope_incremental = "grc",
                        node_decremental = "grm",
                    },
                },
            })
        end,
    },

    -- ── LSP Configuration ──────────────────────────────────────────────────
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "williamboman/mason.nvim",
            "williamboman/mason-lspconfig.nvim",
            "hrsh7th/cmp-nvim-lsp",
        },
        config = function()
            require("mason").setup()
            require("mason-lspconfig").setup({
                ensure_installed = {
                    "lua_ls", "ts_ls", "pyright", "rust_analyzer",
                    "gopls", "bashls", "jsonls", "yamlls",
                },
                automatic_installation = true,
            })

            local lspconfig = require("lspconfig")
            local capabilities = require("cmp_nvim_lsp").default_capabilities()

            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("UserLspConfig", {}),
                callback = function(args)
                    local buf = args.buf
                    local opts = { buffer = buf }
                    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
                    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
                    vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
                    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
                    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
                    vim.keymap.set("n", "<C-k>", vim.lsp.buf.signature_help, opts)
                    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
                    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
                    vim.keymap.set("n", "<leader>f", vim.lsp.buf.format, opts)
                    vim.keymap.set("v", "<leader>f", vim.lsp.buf.format, opts)
                end,
            })

            -- Configure each LSP server
            local servers = { "lua_ls", "ts_ls", "pyright", "rust_analyzer", "gopls", "bashls" }
            for _, server in ipairs(servers) do
                lspconfig[server].setup({ capabilities = capabilities })
            end
        end,
    },

    -- ── Autocompletion ────────────────────────────────────────────────────
    {
        "hrsh7th/nvim-cmp",
        dependencies = {
            "hrsh7th/cmp-nvim-lsp",
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
            "hrsh7th/cmp-cmdline",
            "L3MON4D3/LuaSnip",
            "saadparwaiz1/cmp_luasnip",
        },
        config = function()
            local cmp = require("cmp")
            local luasnip = require("luasnip")

            cmp.setup({
                snippet = {
                    expand = function(args)
                        luasnip.lsp_expand(args.body)
                    end,
                },
                mapping = cmp.mapping.preset.insert({
                    ["<C-Space>"] = cmp.mapping.complete(),
                    ["<C-n>"] = cmp.mapping.select_next_item(),
                    ["<C-p>"] = cmp.mapping.select_prev_item(),
                    ["<CR>"] = cmp.mapping.confirm({ select = true }),
                    ["<C-y>"] = cmp.mapping.confirm({ select = true }),
                    ["<C-e>"] = cmp.mapping.abort(),
                    ["<Tab>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_next_item()
                        elseif luasnip.expand_or_jumpable() then
                            luasnip.expand_or_jump()
                        else
                            fallback()
                        end
                    end, { "i", "s" }),
                    ["<S-Tab>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_prev_item()
                        elseif luasnip.jumpable(-1) then
                            luasnip.jump(-1)
                        else
                            fallback()
                        end
                    end, { "i", "s" }),
                }),
                sources = cmp.config.sources({
                    { name = "nvim_lsp" },
                    { name = "luasnip" },
                    { name = "buffer" },
                    { name = "path" },
                }),
            })
        end,
    },

    -- ── Git Integration ────────────────────────────────────────────────────
    {
        "lewis6991/gitsigns.nvim",
        config = function()
            require("gitsigns").setup({
                signs = {
                    add = { text = "│" },
                    change = { text = "│" },
                    delete = { text = "_" },
                    topdelete = { text = "‾" },
                    changedelete = { text = "~" },
                    untracked = { text = "┆" },
                },
                on_attach = function(bufnr)
                    local gs = require("gitsigns")
                    local map = vim.keymap.set
                    local opts = { buffer = bufnr }
                    map("n", "<leader>gb", gs.blame_line, opts)
                    map("n", "<leader>gp", gs.preview_hunk, opts)
                    map("n", "<leader>gd", gs.diffthis, opts)
                    map("n", "<leader>gD", function() gs.diffthis("~") end, opts)
                    map("n", "<leader>gr", gs.reset_hunk, opts)
                    map("n", "<leader>gR", gs.reset_buffer, opts)
                    map("n", "]h", gs.next_hunk, opts)
                    map("n", "[h", gs.prev_hunk, opts)
                end,
            })
        end,
    },

    -- ── GitHub Copilot ─────────────────────────────────────────────────────
    {
        "zbirenbaum/copilot.lua",
        cmd = "Copilot",
        event = "InsertEnter",
        config = function()
            require("copilot").setup({
                panel = { enabled = true },
                suggestion = {
                    enabled = true,
                    auto_trigger = true,
                    keymap = {
                        accept = "<C-Right>",
                        accept_word = false,
                        accept_line = false,
                        next = "<M-]>",
                        prev = "<M-[>",
                        dismiss = "<C-]>",
                    },
                },
            })
        end,
    },

    -- ── Floating Terminal ──────────────────────────────────────────────────
    {
        "akinsho/toggleterm.nvim",
        version = "*",
        keys = {
            { "<leader>tt", "<cmd>ToggleTerm<CR>", desc = "Toggle terminal" },
            { "<leader>tf", "<cmd>ToggleTerm direction=float<CR>", desc = "Floating terminal" },
        },
        config = function()
            require("toggleterm").setup({
                size = 20,
                open_mapping = [[<leader>tt]],
                direction = "horizontal",
                start_in_insert = true,
                close_on_exit = true,
            })
        end,
    },

    -- ── Which Key (show keybindings) ──────────────────────────────────────
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        config = function()
            require("which-key").setup({
                plugins = { spelling = true, presets = true },
                icons = { group = " " },
            })
        end,
    },

    -- ── Indent Guides ──────────────────────────────────────────────────────
    {
        "lukas-reineke/indent-blankline.nvim",
        main = "ibl",
        config = function()
            require("ibl").setup({
                indent = { char = "│" },
                scope = { enabled = true, char = "▎" },
            })
        end,
    },
})

-- ─── Final Setup ───────────────────────────────────────────────────────────
-- Auto-install missing LSP servers on first load
vim.api.nvim_create_autocmd("User", {
    pattern = "VeryLazy",
    callback = function()
        require("mason").setup()
    end,
})

-- Highlight on yank
vim.api.nvim_create_autocmd("TextYankPost", {
    group = vim.api.nvim_create_augroup("highlight_yank", {}),
    callback = function()
        vim.highlight.on_yank({ higroup = "IncSearch", timeout = 200 })
    end,
})
