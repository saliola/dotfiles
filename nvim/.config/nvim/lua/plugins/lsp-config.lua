return {
    {
        'neovim/nvim-lspconfig',
        lazy = false,
        dependencies = {
            { 'williamboman/mason.nvim', },
            { 'williamboman/mason-lspconfig.nvim', },
            { 'saghen/blink.cmp', },
            {
                'folke/lazydev.nvim',
                ft = 'lua',
                opts = {
                    library = {
                        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
                    },
                },
            },
        },
        config = function()

            -- configs for the language servers
            local server_configs = {
                clangd = {},
                cssls = {},
                lua_ls = {},

                bashls = { filetypes = { 'bash' } },
                html = { filetypes = { 'html' } },

                pyright = {
                    filetypes = { 'python' },
                    settings = {
                        python = {
                            -- SageMath.app's python; update the version with each new Sage. To find it:
                            --   sage --python -c "import sys; print(sys.executable)"
                            pythonPath = '/var/tmp/sage-10.8-current/local/bin/python3',
                            analysis = {
                                typeCheckingMode = 'basic',
                                diagnosticSeverityOverrides = {
                                    reportCallIssue = 'none',
                                },
                            },
                        },
                    },
                },

                ruff = {
                    filetypes = { 'python' },
                    init_options = {
                        settings = {
                            lint = {
                                preview = true,
                                select = { "E", "F" },
                                ignore = {
                                    "E501", -- line-too-long
                                    "E702", -- multiple-statements-on-one-line-semicolon
                                    "E731", -- lambda-assignment
                                    "F401", -- unused-import  (note: should be handled by pyright as 'hint')
                                },
                            },
                        },
                    },
                },

                texlab = {
                    flags = {
                        debounce_text_changes = 150,
                    },
                    settings = {
                        texlab = {
                            chktex = {
                                onEdit = true,
                                onOpenAndSave = true,
                            },
                        },
                    },
                },
            }

            -- install and configure servers
            require('mason').setup()

            -- mason-lspconfig v2 enables installed servers automatically; settings
            -- must be registered with vim.lsp.config() before its setup() runs
            for name, cfg in pairs(server_configs) do
                vim.lsp.config(name, cfg)
            end
            require('mason-lspconfig').setup({
                ensure_installed = vim.tbl_keys(server_configs),
            })

            -- set up some key maps
            vim.keymap.set("n", "K", vim.lsp.buf.hover, {})
            vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, {})
            vim.keymap.set("n", "<leader>ka", vim.diagnostic.open_float, {})
        end,
    },
}
