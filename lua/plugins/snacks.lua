-- ============================================
-- SNACKS.NVIM - QOL PLUGINS COLLECTION
-- ============================================
-- Root of the git repo that contains the current buffer, so text searches cover the whole repo
-- even when nvim was started from a subfolder. Terminals / explorers / unnamed buffers use nvim's
-- cwd instead, and outside any repo it falls back to the cwd.
local function repo_root()
    local name = vim.api.nvim_buf_get_name(0)
    local from = (name ~= "" and vim.bo.buftype == "") and vim.fs.dirname(name) or vim.fn.getcwd()
    return require("snacks").git.get_root(from) or vim.fn.getcwd()
end

-- kotlin_language_server answers workspace/symbol with WorkspaceSymbol entries that carry only a
-- uri and NO range (allowed by LSP 3.17: the client is expected to resolve it, and this server
-- can't). snacks then crashes in picker/source/lsp/init.lua add_loc ("attempt to index field
-- 'range'"). So when the range is missing we locate the declaration ourselves: first line that
-- declares the symbol (fun/class/val/...), else first whole-word hit, else the top of the file.
local lines_cache = {} -- file -> lines; cleared every time an LSP picker is opened

local function file_lines(fname)
    if lines_cache[fname] == nil then
        local buf = vim.fn.bufnr(fname)
        if buf > 0 and vim.api.nvim_buf_is_loaded(buf) then
            lines_cache[fname] = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        elseif vim.fn.getfsize(fname) >= 0 and vim.fn.getfsize(fname) < 2 * 1024 * 1024 then
            local ok, lines = pcall(vim.fn.readfile, fname)
            lines_cache[fname] = ok and lines or false
        else
            lines_cache[fname] = false
        end
    end
    return lines_cache[fname] or {}
end

local function guess_range(uri, name)
    local lnum, col = 0, 0
    local esc = name:gsub("[^%w_]", "\\%0")
    local ok, decl = pcall(vim.regex, [[\v<(fun|class|interface|object|val|var|typealias|enum)>[^=(]*<]] .. esc .. [[>]])
    local ok2, word = pcall(vim.regex, [[\v<]] .. esc .. [[>]])
    local lines = file_lines(vim.uri_to_fname(uri))
    local fallback
    for i, line in ipairs(lines) do
        local s = ok and decl:match_str(line)
        if s then
            lnum, col = i - 1, (line:find(name, s + 1, true) or (s + 1)) - 1
            fallback = nil
            break
        end
        if not fallback and ok2 then
            local ws = word:match_str(line)
            if ws then fallback = { i - 1, ws } end
        end
    end
    if fallback then lnum, col = fallback[1], fallback[2] end
    return {
        start = { line = lnum, character = col },
        ["end"] = { line = lnum, character = col + #name },
    }
end

local function patch_snacks_lsp()
    local lsp = require("snacks.picker.source.lsp")
    if lsp._range_patched then return end
    local orig = lsp.add_loc
    lsp.add_loc = function(item, result, client)
        local uri = result.uri or result.targetUri
        if uri and not (result.range or result.targetSelectionRange) then
            result = vim.tbl_extend("force", result, { range = guess_range(uri, item.name or "") })
        end
        return orig(item, result, client)
    end
    lsp._range_patched = true
end

-- LSP-backed pickers only make sense with a client attached to the buffer (lua, C/C++, CSS,
-- HTML, LaTeX, Kotlin). Without one, say so instead of opening an empty picker.
-- `opts` is a function so values like the repo root are resolved when the key is pressed.
local function lsp_picker(source, opts)
    return function()
        if #vim.lsp.get_clients({ bufnr = 0 }) == 0 then
            vim.notify("Sin LSP en este buffer: usa <leader>ps / <leader>gg para buscar por texto",
                vim.log.levels.WARN)
            return
        end
        lines_cache = {}
        patch_snacks_lsp()
        require("snacks").picker[source](opts and opts() or nil)
    end
end

return {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
        -- ============================================
        -- IMAGE VIEWER
        -- ============================================
        -- Muestra imágenes directamente en nvim (Kitty nativo)
        -- Formatos directos: png, jpg, gif, webp, bmp, tiff, avif
        -- Formatos con ImageMagick: pdf, mp4, mkv, heic, etc.
        -- Para instalar: sudo pacman -S imagemagick
        image = {
            enabled = true,
            doc = {
                enabled = true,   -- muestra imágenes embebidas en markdown
                inline = true,    -- renderiza inline en el buffer
                float = true,     -- fallback a ventana flotante
                max_width = 80,
                max_height = 40,
            },
        },

        -- ============================================
        -- PICKER - REEMPLAZA TELESCOPE
        -- ============================================
        picker = {
            enabled = true,
            ui_select = true,   -- reemplaza vim.ui.select (antes: telescope-ui-select)
            sources = {
                files = {
                    hidden = true,
                    ignored = true,
                    follow = true,
                    exclude = { ".git", ".venv", "build", ".cache" },
                },
                grep = {
                    hidden = true,
                    ignored = true,
                    follow = true,
                    exclude = { ".git", ".venv", "build", ".cache", "*.hex" },
                },
            },
        },

        -- ============================================
        -- VISUAL MARKS WITH INDICATORS
        -- ============================================
        -- Disabled to preserve default line numbers and sign column
        -- Use <leader>m to browse marks with the picker
        statuscolumn = {
            enabled = false,
        },

        -- ============================================
        -- BIGFILE HANDLING
        -- ============================================
        -- Disables heavy features for large files
        bigfile = {
            enabled = true,
            size = 1024 * 1024, -- 1MB
        },

        -- ============================================
        -- NOTIFICATION SYSTEM
        -- ============================================
        -- Pretty notifications (replaces vim.notify)
        notifier = {
            enabled = true,
            timeout = 3000, -- 3 seconds
        },

        -- ============================================
        -- SMOOTH SCROLLING
        -- ============================================
        scroll = {
            enabled = true,
        },

        -- ============================================
        -- INDENT GUIDES
        -- ============================================
        indent = {
            enabled = true,
            indent = {
                char = "│",
            },
            scope = {
                enabled = true,
                char = "│",
            },
        },

        -- ============================================
        -- LSP WORD REFERENCES
        -- ============================================
        -- Auto-show LSP references under cursor
        words = {
            enabled = true,
            debounce = 200,
        },

        -- ============================================
        -- QUICKFILE
        -- ============================================
        -- Fast file loading before plugins
        quickfile = {
            enabled = true,
        },

        -- ============================================
        -- ZEN MODE
        -- ============================================
        -- Distraction-free coding
        zen = {
            enabled = true,
            toggles = {
                dim = true,
                git_signs = false,
                mini_diff_signs = false,
                diagnostics = false,
                inlay_hints = false,
            },
            zoom = {
                width = 0.85,
                height = 0.9,
            },
        },

        -- ============================================
        -- TERMINAL
        -- ============================================
        -- Floating/split terminal management
        terminal = {
            enabled = true,
            win = {
                position = "float",
                height = 0.8,
                width = 0.9,
            },
        },

        -- ============================================
        -- GIT INTEGRATION
        -- ============================================
        gitbrowse = {
            enabled = true,
        },

        -- ============================================
        -- SCRATCH BUFFERS
        -- ============================================
        -- Quick scratch files for notes/testing
        scratch = {
            enabled = true,
            ft = "markdown",
        },

        -- ============================================
        -- BUFFER DELETE
        -- ============================================
        -- Delete buffers without disrupting layout
        bufdelete = {
            enabled = true,
        },

        -- ============================================
        -- INPUT ENHANCEMENT
        -- ============================================
        -- Better vim.ui.input
        input = {
            enabled = true,
        },


        -- ============================================
        -- RENAME FILES WITH LSP
        -- ============================================
        -- LSP-aware file renaming
        rename = {
            enabled = true,
        },

        -- ============================================
        -- DASHBOARD
        -- ============================================
        -- You already have alpha.lua, so keeping this disabled
        dashboard = {
            enabled = false,
        },
    },

    -- ============================================
    -- KEYMAPS
    -- ============================================
    -- Note: Additional keymaps are configured in lua/config/remaps.lua
    keys = {
        -- ============================================
        -- PICKER - BÚSQUEDA DE ARCHIVOS Y TEXTO
        -- ============================================
        { "<leader>pf", function() require("snacks").picker.files() end,      desc = "Find files (from nvim cwd)" },
        { "<C-p>",      function() require("snacks").picker.git_files() end,  desc = "Find git-tracked files" },
        -- Text search: always from the root of the current repo (see repo_root above)
        { "<leader>ps", function() require("snacks").picker.grep({ cwd = repo_root() }) end, desc = "Live grep (repo root)" },
        { "<leader>ff", function() require("snacks").picker.grep({ cwd = repo_root() }) end, desc = "Live grep (repo root)" },
        { "<leader>fg", function() require("snacks").picker.grep({ cwd = repo_root() }) end, desc = "Live grep (repo root)" },
        { "<leader>gg", function() require("snacks").picker.grep_word({ cwd = repo_root() }) end, desc = "Grep word under cursor (repo root)" },
        { "<leader>gw", function() require("snacks").picker.grep_word({ cwd = repo_root() }) end, desc = "Grep word under cursor (repo root)" },

        -- LSP symbols / references as pickers (need an attached LSP: lua, C/C++, CSS, HTML, LaTeX, Kotlin)
        { "<leader>fs", lsp_picker("lsp_symbols"),    desc = "Symbols in current file (LSP)" },
        { "<leader>fr", lsp_picker("lsp_references"), desc = "References of symbol under cursor (LSP picker)" },
        -- Whole project, by name. lua_ls also returns its entire stdlib (168 of 171 hits in a 5-file
        -- test repo), so keep only the symbols that live inside the current repo.
        { "<leader>fS", lsp_picker("lsp_workspace_symbols", function()
            local root = repo_root()
            return {
                transform = function(item)
                    return item.file ~= nil and vim.startswith(item.file, root)
                end,
            }
        end), desc = "Symbols in whole repo (LSP)" },

        -- Búsqueda avanzada con exclusiones personalizadas
        { "<leader>fe", function()
            local root = repo_root()
            local term = vim.fn.input("Buscar término: ")
            if term == "" then return end
            local excl = vim.fn.input("Excluir (separados por coma): ")
            local exclude = { ".git", ".venv", "build", ".cache", "*.hex" }
            if excl ~= "" then
                for e in excl:gmatch("([^,]+)") do
                    table.insert(exclude, vim.trim(e))
                end
            end
            require("snacks").picker.grep({ search = term, exclude = exclude, cwd = root })
        end, desc = "Grep with custom exclusions" },

        -- Marks navigation (uses picker)
        { "<leader>m", function() require("snacks").picker.marks() end, desc = "Browse marks" },

        -- Notifications
        { "<leader>nh", function() require("snacks").notifier.show_history() end, desc = "Notification history" },
        { "<leader>nd", function() require("snacks").notifier.hide() end, desc = "Dismiss notifications" },

        -- Scratch buffer - Buffer temporal para notas/pruebas que se guarda automáticamente
        -- <leader>. abre/cierra el scratch buffer por defecto
        -- <leader>S te permite seleccionar entre múltiples scratch buffers
        { "<leader>.", function() require("snacks").scratch() end, desc = "Toggle scratch buffer" },
        { "<leader>S", function() require("snacks").scratch.select() end, desc = "Select scratch buffer" },

        -- Buffer delete mejorado - Cierra el buffer sin romper el layout de ventanas
        -- A diferencia de :bdelete, mantiene las ventanas en su lugar
        { "<leader>bd", function() require("snacks").bufdelete() end, desc = "Delete buffer" },
    },
}
