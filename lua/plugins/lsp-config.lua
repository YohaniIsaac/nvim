-- ============================================
-- LSP CONFIGURATION - MASON + LSP
-- ============================================
return {
    -- ============================================
    -- MASON - LSP PACKAGE MANAGER
    -- ============================================
    {
        "williamboman/mason.nvim",
        config = function()
            require("mason").setup()
        end
    },

    -- ============================================
    -- MASON-LSPCONFIG - BRIDGE BETWEEN MASON AND LSPCONFIG
    -- ============================================
    {
        "williamboman/mason-lspconfig.nvim",
        config = function()
            require("mason-lspconfig").setup({
                ensure_installed = {
                    "lua_ls",       -- lua
                    "clangd",       -- C/C++
                    -- "cmake",     -- CMake (descomentar cuando se necesite)
                    "cssls",        -- CSS
                    "html",         -- HTML
                    "texlab",       -- LaTeX
                    "kotlin_language_server" -- Kotlin (Gradle/Android)
                }
            })
        end
    },

    -- ============================================
    -- NVIM-LSPCONFIG - LSP CONFIGURATION
    -- ============================================
    {
        "neovim/nvim-lspconfig",
        config = function()
            -- ============================================
            -- LSP SERVER CONFIGURATIONS
            -- ============================================

            -- Lua Language Server
            vim.lsp.config('lua_ls', {
                cmd = { 'lua-language-server' },
                root_markers = {
                    '.luarc.json', '.luarc.jsonc', '.luacheckrc', '.stylua.toml', 'stylua.toml',
                    'selene.toml', 'selene.yml', '.git' },
            })

            -- Clangd (C/C++)
            vim.lsp.config('clangd', {
                cmd = { 'clangd' },
                root_markers = {
                    '.clangd', '.clang-tidy', '.clang-format', 'compile_commands.json',
                    'compile_flags.txt', 'configure.ac', '.git' },
            })

            -- CMake Language Server
            vim.lsp.config('cmake', {
                cmd = { 'cmake-language-server' },
                root_markers = { 'CMakeLists.txt', '.git' },
            })

            -- TEXLAB (LaTeX)
            vim.lsp.config('texlab', {
                cmd = { 'texlab' },
                root_markers = { '.latexmkrc', '.git', 'main.tex' },
                settings = {
                    texlab = {
                        -- Build Configuration
                        build = {
                            executable = "latexmk",
                            args = {
                                "-pdf",
                                "-interaction=nonstopmode",
                                "-synctex=1",
                                "-shell-escape",
                                "-auxdir=build",
                                "-outdir=build",
                                "%f"
                            },
                            onSave = false,  -- Don't compile on save (VimTeX does this)
                            forwardSearchAfter = false,
                        },

                        -- ChkTeX configuration (linting)
                        chktex = {
                            onOpenAndSave = true,  -- Run on open and save
                            onEdit = true,         -- Run while editing for real-time feedback
                        },

                        -- Diagnostic delay (ms) - ajusta según prefieras
                        diagnosticsDelay = 500,  -- Mayor delay para evitar lag al escribir

                        -- Line width for formatting
                        formatterLineLength = 80,

                        -- Autocompletado
                        completion = {
                            matcher = "fuzzy",
                        },

                        -- Forward search (integración con visor PDF)
                        forwardSearch = {
                            executable = nil,  -- Desactivado (usarás VimTeX)
                            args = {},
                        },
                    }
                }
            })
            -- Kotlin Language Server
            -- Resuelve el classpath vía Gradle Tooling API genérico, que no entiende
            -- las configuraciones por variante de Android Gradle Plugin ni sabe
            -- desempaquetar dependencias .aar (androidx/Compose). Esto hace que en
            -- módulos Android su análisis interno falle y reporte falsos
            -- "Unresolved reference" en imports que sí existen (Android Studio no
            -- tiene este problema porque usa el indexer nativo de IntelliJ/AGP).
            -- Los filtramos acá; los errores reales de referencia los detecta
            -- :GradleBuild / <leader>Kt vía el compilador real.
            do
                local default_publish_diagnostics = vim.lsp.handlers['textDocument/publishDiagnostics']
                vim.lsp.config('kotlin_language_server', {
                    handlers = {
                        ['textDocument/publishDiagnostics'] = function(err, result, ctx, config)
                            if result and result.diagnostics then
                                result.diagnostics = vim.tbl_filter(function(d)
                                    return not (d.message and d.message:match('^Unresolved reference'))
                                end, result.diagnostics)
                            end
                            default_publish_diagnostics(err, result, ctx, config)
                        end,
                    },
                })
            end

            -- ============================================
            -- ENABLE LSP SERVERS
            -- ============================================
            -- kotlin_language_server usa el resto de la config por defecto que trae
            -- nvim-lspconfig (root_markers: settings.gradle(.kts), build.gradle(.kts), .git).
            vim.lsp.enable({'lua_ls', 'clangd', 'cssls', 'html', 'texlab', 'kotlin_language_server'})

            -- Por defecto un cliente LSP de nvim NO se detiene solo porque se
            -- cerró el último buffer adjunto: sigue vivo (y consumiendo CPU/RAM)
            -- hasta que nvim termina. kotlin-language-server es especialmente
            -- pesado (compilador de Kotlin embebido), así que:
            --   1) se apaga apenas se queda sin buffers .kt/.kts adjuntos, y
            --   2) también se apaga tras KOTLIN_IDLE_MS de inactividad aunque
            --      los buffers .kt sigan abiertos (editar/enfocar uno lo
            --      relanza solo).
            do
                local KOTLIN_IDLE_MS = 5 * 60 * 1000 -- 5 minutos sin actividad
                local idle_timer = nil

                local function stop_kotlin_client()
                    for _, client in ipairs(vim.lsp.get_clients({ name = 'kotlin_language_server' })) do
                        client:stop(5000) -- 5s de gracia antes de forzar el kill (el shutdown LSP puede colgarse)
                    end
                end

                local function reset_idle_timer()
                    if idle_timer then
                        idle_timer:stop()
                        idle_timer:close()
                    end
                    idle_timer = vim.uv.new_timer()
                    idle_timer:start(KOTLIN_IDLE_MS, 0, vim.schedule_wrap(stop_kotlin_client))
                end

                local function ensure_kotlin_client_attached(bufnr)
                    if #vim.lsp.get_clients({ name = 'kotlin_language_server', bufnr = bufnr }) == 0 then
                        -- No llamar vim.lsp.start() a mano: no calcula el root_dir
                        -- igual que el mecanismo nativo (le falta _root_markers),
                        -- así que terminaba resolviendo un root_dir distinto y
                        -- levantando un SEGUNDO proceso en vez de reusar el
                        -- cliente existente. Re-disparar FileType deja que
                        -- vim.lsp.enable() haga el arranque/reuse como siempre.
                        vim.api.nvim_exec_autocmds('FileType', { buffer = bufnr, modeline = false })
                    end
                end

                -- Apagado inmediato al quedarse sin buffers .kt adjuntos.
                vim.api.nvim_create_autocmd('LspDetach', {
                    desc = "Detener kotlin_language_server cuando no quedan buffers .kt adjuntos",
                    callback = function(args)
                        local client = vim.lsp.get_client_by_id(args.data.client_id)
                        if not client or client.name ~= 'kotlin_language_server' then
                            return
                        end
                        vim.schedule(function()
                            if vim.tbl_isempty(client.attached_buffers) then
                                client:stop(5000) -- 5s de gracia antes de forzar el kill (el shutdown LSP puede colgarse)
                            end
                        end)
                    end,
                })

                -- Apagado por inactividad + re-adjunte automático al volver.
                -- (No hace falta 'FileType' acá: el arranque inicial ya lo hace
                -- vim.lsp.enable(); esto solo cubre el re-adjunte tras el
                -- apagado por inactividad, cuando el filetype ya estaba seteado.)
                vim.api.nvim_create_autocmd({ 'BufEnter', 'InsertEnter', 'TextChanged', 'TextChangedI' }, {
                    desc = "Reiniciar/mantener vivo kotlin_language_server solo mientras hay actividad",
                    callback = function(args)
                        if vim.bo[args.buf].filetype ~= 'kotlin' then
                            return
                        end
                        ensure_kotlin_client_attached(args.buf)
                        reset_idle_timer()
                    end,
                })
            end

            -- ============================================
            -- LSP KEYBINDINGS
            -- ============================================
            vim.keymap.set('n', 'K', vim.lsp.buf.hover, {})
            vim.keymap.set('n', 'gd', vim.lsp.buf.definition, {})
            vim.keymap.set('n', '<leader>gd', vim.lsp.buf.definition, { desc = "Go to definition" })
            vim.keymap.set('n', 'gr', vim.lsp.buf.references, {})
            vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, {desc = "Go to implementation"})
            vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, {desc = "Rename symbol"})
            vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, {desc = "Code actions"})

            -- Diagnósticos
            vim.keymap.set('n', '[d', vim.diagnostic.goto_prev, {desc = "Go to previous diagnostic"})
            vim.keymap.set('n', ']d', vim.diagnostic.goto_next, {desc = "Go to next diagnostic"})
            vim.keymap.set('n', '<leader>d', vim.diagnostic.open_float, {desc = "Show diagnostic"})
        end
    }
}
