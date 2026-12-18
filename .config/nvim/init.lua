-- Set <space> as the leader key
-- See `:h mapleader`
-- NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Bootstrap lazy.nvim (The Plugin Manager)
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
    vim.fn.system({
        "git", "clone", "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

-- Setup Plugins
require("lazy").setup({
    {
        "oxfist/night-owl.nvim",
        lazy = false,
        priority = 1000,
        config = function()
            require("night-owl").setup({
                transparent_background = true
            })
            vim.cmd.colorscheme("night-owl")
        end,
    },
    {
        "williamboman/mason.nvim",
        dependencies = {
            "williamboman/mason-lspconfig.nvim",
            "jay-babu/mason-nvim-dap.nvim",
        },
        config = function()
            require("mason").setup {
                ui = {
                    icons = {
                        package_installed = "✓",
                        package_pending = "➜",
                        package_uninstalled = "✗",
                    },
                },
            }

            require("mason-lspconfig").setup {
                ensure_installed = { "clangd", "lua_ls" },
                automatic_installation = true,
            }

            require("mason-nvim-dap").setup {
                ensure_installed = { "codelldb" },
                automatic_installation = true,
            }
        end,
    },
    {
        "nvim-treesitter/nvim-treesitter",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            require('nvim-treesitter').install({ 'c', 'cpp', 'lua', 'vim', 'vimdoc', 'cmake', 'hlsl',
                'markdown' }):wait(300000)
        end
    },
    {
        "nvim-treesitter/nvim-treesitter-textobjects",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        config = function()
            require("nvim-treesitter-textobjects").setup {
                select = { lookahead = true, },
            }

            local select = require("nvim-treesitter-textobjects.select")
            vim.keymap.set({ "x", "o" }, "af", function() select.select_textobject("@function.outer", "textobjects") end,
                { desc = "Select around function" })
            vim.keymap.set({ "x", "o" }, "if", function() select.select_textobject("@function.inner", "textobjects") end,
                { desc = "Select inner function" })
            vim.keymap.set({ "x", "o" }, "ac", function() select.select_textobject("@class.outer", "textobjects") end,
                { desc = "Select around class" })
            vim.keymap.set({ "x", "o" }, "ic", function() select.select_textobject("@class.inner", "textobjects") end,
                { desc = "Select inner class" })
            vim.keymap.set({ "x", "o" }, "aa",
                function() select.select_textobject("@parameter.outer", "textobjects") end,
                { desc = "Select around parameter" })
            vim.keymap.set({ "x", "o" }, "ia",
                function() select.select_textobject("@parameter.inner", "textobjects") end,
                { desc = "Select inner parameter" })

            local move = require("nvim-treesitter-textobjects.move")
            vim.keymap.set({ "n", "x", "o" }, "]f", function() move.goto_next_start("@function.outer") end,
                { desc = "Next function start" })
            vim.keymap.set({ "n", "x", "o" }, "[f", function() move.goto_previous_start("@function.outer") end,
                { desc = "Previous function start" })
        end,
    },
    {
        "Wansmer/sibling-swap.nvim",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        config = function()
            local swap = require("sibling-swap")
            ---@diagnostic disable-next-line: missing-fields
            swap.setup {
                use_default_keymaps = false,
                highlight_node_at_cursor = true,
                allowed_separators = {
                    ",", ";", "and", "or", "&&", "&", "||", "|", "==", "=", ">", "<", "-", "+", ["*"] = true, ["/"] = true, ["%"] = true, ["!="] = true,
                },
            }

            vim.keymap.set("n", "<leader>sl", swap.swap_with_right_with_opp, { desc = "Swap node right" })
            vim.keymap.set("n", "<leader>sr", swap.swap_with_left_with_opp, { desc = "Swap node left" })
        end,
    },
    {
        "chrisgrieser/nvim-spider",
        keys = {
            { "rw",  "<cmd>lua require('spider').motion('w')<cr>",  mode = { "n", "o", "x" } },
            { "re",  "<cmd>lua require('spider').motion('e')<cr>",  mode = { "n", "o", "x" } },
            { "rb",  "<cmd>lua require('spider').motion('b')<cr>",  mode = { "n", "o", "x" } },
            { "rge", "<cmd>lua require('spider').motion('ge')<cr>", mode = { "n", "o", "x" } },
        }
    },
    {
        "chrisgrieser/nvim-various-textobjs",
        keys = {
            { "irw", "<cmd>lua require('various-textobjs').subword('inner')<cr>",       mode = { "o", "x" } },
            { "arw", "<cmd>lua require('various-textobjs').subword('outer')<cr>",       mode = { "o", "x" } },
            { "C",   "<cmd>lua require('various-textobjs').toNextClosingBracket()<cr>", mode = { "o", "x" } },
            { "io",  "<cmd>lua require('various-textobjs').anyBracket('inner')<cr>",    mode = { "o", "x" } },
            { "ao",  "<cmd>lua require('various-textobjs').anyBracket('outer')<cr>",    mode = { "o", "x" } },
            { "Q",   "<cmd>lua require('various-textobjs').toNextQuotationMark()<cr>",  mode = { "o", "x" } },
            { "iq",  "<cmd>lua require('various-textobjs').anyQuote('inner')<cr>",      mode = { "o", "x" } },
            { "aq",  "<cmd>lua require('various-textobjs').anyQuote('outer')<cr>",      mode = { "o", "x" } },
        }
    },
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "williamboman/mason.nvim",
            "williamboman/mason-lspconfig.nvim",
            "hrsh7th/cmp-nvim-lsp",
        },
        config = function()
            local capabilities = require('cmp_nvim_lsp').default_capabilities()

            vim.lsp.config("*", {
                capabilities = capabilities
            })

            local clangd_allow_list = {
                vim.env.HOME .. '/.platformio/packages/toolchain-*/bin/*',
                '/usr/bin/*'
            }

            vim.lsp.config("clangd", {
                cmd = { "clangd", "--background-index", "--clang-tidy", "--query-driver=" .. table.concat(clangd_allow_list, ",") },
            })

            vim.api.nvim_create_autocmd('LspAttach', {
                desc = 'LSP actions',
                callback = function(event)
                    vim.keymap.set('n', 'K', vim.lsp.buf.hover, { desc = "Hover Documentation" })
                    vim.keymap.set('n', '<leader>gd', vim.lsp.buf.definition,
                        { desc = "Go to Definition" })
                    vim.keymap.set('n', '<leader>a', '<cmd>LspClangdSwitchSourceHeader<cr>', {
                        buffer = event.buf,
                        desc = "Switch Source/Header (C/C++)",
                    })
                    vim.keymap.set('n', '<leader>gn',
                        function() vim.diagnostic.jump { count = 1 } end,
                        { desc = "Go to next error" })
                    vim.keymap.set('n', '<leader>gp',
                        function() vim.diagnostic.jump { count = -1 } end,
                        { desc = "Go to previous error" })
                    vim.keymap.set('n', '<leader>gk', vim.diagnostic.open_float,
                        { desc = "Show full error" })

                    local fzf = require('fzf-lua')
                    vim.keymap.set('n', '<leader>fs', fzf.lsp_document_symbols,
                        { desc = "Document Symbols" })

                    vim.keymap.set({ 'n', 'v' }, '<leader>ca', fzf.lsp_code_actions, {
                        buffer = event.buf,
                        desc = "Code Action",
                    })

                    vim.api.nvim_create_autocmd('BufWritePre', {
                        buffer = event.buf,
                        desc = "Format on save",
                        callback = function()
                            vim.lsp.buf.format { async = false, bufnr = event.buf }
                        end
                    })
                end
            })
        end
    },
    {
        "ray-x/lsp_signature.nvim",
        event = "VeryLazy",
        opts = {
            bind = true,
            floating_window = true,
            floating_window_above_cur_line = true,
            floating_window_off_x = 1,
            floating_window_off_y = 0,
            hint_enable = false,
            handler_opts = {
                border = "rounded",
            },
            toggle_key = "<C-k>",
        },
    },
    {
        "mfussenegger/nvim-dap",
        dependencies = {
            "rcarriga/nvim-dap-ui",
            "nvim-neotest/nvim-nio",
        },
        config = function()
            local dap = require('dap')
            local dapui = require('dapui')

            ---@diagnostic disable-next-line: missing-fields
            dapui.setup {
                layouts = { {
                    elements = { {
                        id = "console",
                        size = 0.33
                    }, {
                        id = "stacks",
                        size = 0.33
                    }, {
                        id = "scopes",
                        size = 0.33
                    } },
                    position = "bottom",
                    size = 10
                }, {
                    elements = { {
                        id = "breakpoints",
                        size = 0.4
                    }, {
                        id = "watches",
                        size = 0.6
                    } },
                    position = "top",
                    size = 3
                } },
            }

            dap.listeners.after.event_initialized["dapui_config"] = function()
                dapui.open()
            end
            dap.listeners.after.event_terminated["dapui_config"] = function()
                dapui.close()
            end
            dap.listeners.after.event_exited["dapui_config"] = function()
                dapui.close()
            end

            dap.adapters.codelldb = {
                type = "server",
                port = "${port}",
                executable = {
                    command = vim.fn.stdpath("data") .. "/mason/bin/codelldb",
                    args = { "--port", "${port}" },
                },
            }

            dap.configurations.cpp = {
                {
                    name = "Launch Debugger",
                    type = "codelldb",
                    request = "launch",
                    program = function()
                        return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/",
                            "file")
                    end,
                    cwd = function()
                        return vim.fn.input("Working directory: ", vim.fn.getcwd() .. "/", "dir")
                    end,
                    stopOnEntry = false,
                    showDisassembly = "never",
                    sourceLanguages = { "cpp" },
                    args = {},
                },
            }

            vim.keymap.set("n", "<F5>", dap.continue, { desc = "Debug: Start/Continue" })
            vim.keymap.set("n", "<leader>dq", dap.terminate, { desc = "Debug: Stop Debugging" })
            vim.keymap.set("n", "<F9>", dap.toggle_breakpoint, { desc = "Debug: Toggle Breakpoint" })
            vim.keymap.set("n", "<F10>", dap.step_over, { desc = "Debug: Step Over" })
            vim.keymap.set("n", "<F11>", dap.step_into, { desc = "Debug: Step Into" })
            vim.keymap.set("n", "<F12>", dap.step_out, { desc = "Debug: Step Out" })
            vim.keymap.set("n", "<leader>de", function() for _ = 1, 2 do require('dapui').eval() end end,
                { desc = "Debug: Evaluate" })
            vim.keymap.set("n", "<leader>k", dap.up, { desc = "Debug: Go Up Stack Frame" })
            vim.keymap.set("n", "<leader>j", dap.down, { desc = "Debug: Go Down Stack Frame" })

            vim.api.nvim_create_autocmd("FileType", {
                pattern = { "dap-repl" },
                callback = function(args)
                    vim.api.nvim_buf_call(args.buf, function()
                        vim.cmd("normal! G")
                    end)
                end,
            })

            vim.api.nvim_create_autocmd("FileType", {
                pattern = { "dapui_console" },
                callback = function(args)
                    vim.api.nvim_buf_attach(args.buf, false, {
                        on_lines = function(_, buf)
                            local win = vim.fn.bufwinid(buf)
                            if win ~= -1 then
                                local line_count = vim.api.nvim_buf_line_count(buf)
                                pcall(vim.api.nvim_win_set_cursor, win, { line_count, 0 })
                            end
                        end,
                    })
                end,
            })

            vim.fn.sign_define("DapBreakpoint", {
                text = "●",
                texthl = "DapBreakpointSign",
                linehl = "",
                numhl = "",
            })
            vim.fn.sign_define("DapBreakpointRejected", {
                text = "○",
                texthl = "DapBreakpointSign",
                linehl = "",
                numhl = "",
            })
            vim.api.nvim_set_hl(0, "DapBreakpointSign", { fg = "#aa0000" })
        end,
    },
    {
        "theHamsta/nvim-dap-virtual-text",
        dependencies = {
            "mfussenegger/nvim-dap",
            "nvim-treesitter/nvim-treesitter",
        },
        config = function()
            require("nvim-dap-virtual-text").setup({
                enabled = true,
                enabled_commands = true,
                highlight_changed_variables = true,
                highlight_new_as_changed = false,
                show_stop_reason = true,
                --commented = true,
                --only_first_definition = true,
                all_references = true,
                clear_on_continue = false,
            })
        end
    },
    {
        "ibhagwan/fzf-lua",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            local fzf = require("fzf-lua")

            fzf.setup({
                -- This forces fzf-lua to use a sleek floating window profile
                winopts = { height = 0.85, width = 0.80 },
                grep = { rg_glob = true },
            })

            vim.keymap.set("n", "<leader>ff", fzf.global, { desc = "Find Files" })
            vim.keymap.set("n", "<leader>fg", fzf.live_grep, { desc = "Live Grep (Search Text)" })
            vim.keymap.set("n", "<leader>fb", fzf.buffers, { desc = "Find Open Buffers" })
            vim.keymap.set("n", "<leader>fh", fzf.help_tags, { desc = "Search Help Tags" })
            vim.keymap.set("n", "<leader>fr", fzf.lsp_references, { desc = "Find References" })
            vim.keymap.set("n", "<leader>fs", fzf.lsp_document_symbols, { desc = "Document Symbols" })
        end
    },
    {
        "hrsh7th/nvim-cmp",
        dependencies = {
            "hrsh7th/cmp-nvim-lsp",
            "L3MON4D3/LuaSnip",
            "windwp/nvim-autopairs",
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
        },
        config = function()
            local cmp = require("cmp")
            local cmp_autopairs = require("nvim-autopairs.completion.cmp")

            cmp.setup({
                snippet = {
                    expand = function(args)
                        require('luasnip').lsp_expand(args.body)
                    end,
                },

                mapping = cmp.mapping.preset.insert({
                    ['<C-Space>'] = cmp.mapping.complete(),
                    ['<CR>'] = cmp.mapping({
                        i = function(fallback)
                            if cmp.visible() and cmp.get_active_entry() then
                                cmp.confirm({ behavior = cmp.ConfirmBehavior.Replace, select = false })
                            else
                                fallback()
                            end
                        end,
                        s = cmp.mapping.confirm({ select = true }),
                    }),
                    ['<Tab>'] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_next_item()
                        else
                            fallback()
                        end
                    end, { 'i', 's' }),
                    ['<S-Tab>'] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_prev_item()
                        else
                            fallback()
                        end
                    end, { 'i', 's' }),
                }),

                sources = cmp.config.sources({
                    { name = 'nvim_lsp' },
                    { name = 'path' },
                    { name = 'buffer',  keyword_length = 3 },
                })
            })

            cmp.event:on(
                "confirm_done",
                cmp_autopairs.on_confirm_done()
            )
        end
    },
    {
        "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            local function get_win_number() return "[" .. vim.api.nvim_win_get_number(0) .. "]" end
            local function modify_extension(extension_name)
                local ext = require("lualine.extensions." .. extension_name)
                table.insert(ext.sections.lualine_a, 1, get_win_number)
                return ext
            end

            require("lualine").setup {
                sections = {
                    lualine_a = { get_win_number, 'mode' },
                    lualine_c = { { 'filename', symbols = { modified = "[*]" } } },
                    lualine_x = { 'searchcount', 'filetype' },
                    lualine_y = { 'lsp_status' },
                },
                inactive_sections = {
                    lualine_a = { get_win_number },
                },
                extensions = {
                    modify_extension('lazy'),
                    modify_extension('nvim-dap-ui'),
                    modify_extension('oil'),
                    modify_extension('quickfix'),
                },
            }
        end
    },
    {
        "folke/lazydev.nvim",
        ft = "lua",
        opts = {
            library = {
                { path = "luvit-meta/library", words = { "vim%.uv" } },
            },
        },
    },
    {
        "Bilal2453/luvit-meta", lazy = true,
    },
    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        config = function()
            require('nvim-autopairs').setup {
                ignored_next_char = "[%w%.]",
                check_ts = true,
            }
        end,
    },
    {
        "stevearc/oil.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        lazy = false,
        config = function()
            local oil = require('oil')
            oil.setup {}

            vim.keymap.set("n", "<leader>o", "<cmd>Oil<cr>", { desc = "Open Oil" })
        end,
    },
    {
        "j-hui/fidget.nvim",
        opts = {},
    },
    {
        "kylechui/nvim-surround",
        event = "VeryLazy",
    },
    {
        'MeanderingProgrammer/render-markdown.nvim',
        dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' },
        opts = {
            completions = { lsp = { enabled = true } },
        },
    },
    {
        "kdheepak/lazygit.nvim",
        lazy = true,
        cmd = {
            "LazyGit",
            "LazyGitConfig",
            "LazyGitCurrentFile",
            "LazyGitFilter",
            "LazyGitFilterCurrentFile",
        },
        keys = {
            { "<leader>lg", "<cmd>LazyGit<CR>", desc = "LazyGit" }
        },
    },
})

-- OPTIONS
vim.opt.number = true -- Show line numbers in a column.
vim.opt.relativenumber = true

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.cursorline = true -- Highlight the line where the cursor is on.
vim.opt.scrolloff = 10    -- Keep this many screen lines above/below the cursor.
vim.opt.list = true       -- Show <tab> and trailing spaces.
vim.opt.listchars = {
    tab = "▏ ",
    leadmultispace = "▏   ",
    trail = "·",
    multispace = "·",
    extends = "…",
    precedes = "…",
    nbsp = "‿",
}
vim.opt.wrap = false
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.exrc = true
vim.opt.showmode = false
vim.opt.jumpoptions = "stack,view"
vim.opt.undofile = true

vim.diagnostic.config({ virtual_text = true })

-- If performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
-- instead raise a dialog asking if you wish to save the current file(s). See `:h 'confirm'`
vim.opt.confirm = true

-- Sync clipboard between OS and Neovim. Schedule the setting after `UIEnter` because it can
-- increase startup-time. Remove this option if you want your OS clipboard to remain independent.
-- See `:h 'clipboard'`
vim.api.nvim_create_autocmd('UIEnter', {
    callback = function()
        vim.opt.clipboard = 'unnamedplus'
    end,
})

-- KEYMAPS
-- disable search highlight with esc
vim.keymap.set('n', '<Esc>', '<cmd>noh<cr>')

-- map leader followed by window number to jump to that window
for i = 1, 9 do
    local lhs = '<leader>' .. i
    local rhs = i .. '<C-w>w'
    vim.keymap.set('n', lhs, rhs, { desc = "Move to window " .. i })
end

-- AUTOCOMMANDS (EVENT HANDLERS)
-- highlight yanked text
vim.api.nvim_create_autocmd('TextYankPost', {
    desc = 'Highlight when yanking (copying) text',
    callback = function()
        (vim.hl.hl_op or vim.hl.on_yank)()
    end,
})

-- pretty colors in quickfix list
vim.api.nvim_create_autocmd("FileType", {
    pattern = "qf",
    callback = function()
        vim.fn.matchadd("DiagnosticError", "\\cerror:.*")
        vim.fn.matchadd("DiagnosticWarn", "\\cwarning:.*")
        vim.fn.matchadd("DiagnosticInfo", "\\cnote:.*")
        vim.fn.matchadd("String", "\\[\\s*\\d\\+%\\]")
    end,
})

-- USER COMMANDS: DEFINE CUSTOM COMMANDS
