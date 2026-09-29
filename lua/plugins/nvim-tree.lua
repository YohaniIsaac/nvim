-- ============================================
-- NVIM-TREE - FILE EXPLORER
-- ============================================
-- Reemplaza a neo-tree: neo-tree no soporta colapsar carpetas de un solo hijo
-- (issue abierto sin resolver: nvim-neo-tree/neo-tree.nvim#1089). nvim-tree sí,
-- vía renderer.group_empty, que es justo lo que hace VSCode con "compact folders"
-- (ej: core/model/src/kotlin/com/innovex/appconsole/core/model/common se colapsa
-- en una sola línea en vez de 8 niveles de carpetas).
return {
    {
        "nvim-tree/nvim-tree.lua",
        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },
        init = function()
            -- Debe desactivarse antes de que nvim-tree cargue
            vim.g.loaded_netrw = 1
            vim.g.loaded_netrwPlugin = 1
        end,
        config = function()
            -- ============================================
            -- TRANSPARENCY CONFIGURATION
            -- ============================================
            vim.defer_fn(function()
                vim.api.nvim_set_hl(0, "NvimTreeNormal", { bg = "NONE" })
                vim.api.nvim_set_hl(0, "NvimTreeNormalNC", { bg = "NONE" })
                vim.api.nvim_set_hl(0, "NvimTreeEndOfBuffer", { bg = "NONE", fg = "NONE" })
                vim.api.nvim_set_hl(0, "NvimTreeWinSeparator", { bg = "NONE", fg = "#3d59a1" })

                -- Special colors for hidden files
                vim.api.nvim_set_hl(0, "NvimTreeSpecialFile", { fg = "#7c6f64", italic = true })
            end, 50)

            -- ============================================
            -- NVIM-TREE SETUP
            -- ============================================
            require("nvim-tree").setup({
                -- ============================================
                -- BEHAVIOR
                -- ============================================
                sort = { sorter = "case_sensitive" },
                actions = {
                    open_file = {
                        window_picker = { enable = true },
                    },
                },

                -- ============================================
                -- RENDERER - COMPACT FOLDERS + ICONS
                -- ============================================
                renderer = {
                    group_empty = true, -- colapsa cadenas de carpetas de un solo hijo (estilo VSCode)
                    highlight_git = true,
                    icons = {
                        glyphs = {
                            folder = {
                                default = "",
                                open = "",
                                empty = "",
                                empty_open = "",
                            },
                        },
                    },
                },

                -- ============================================
                -- FILESYSTEM OPTIONS
                -- ============================================
                filters = {
                    dotfiles = false, -- mostrar dotfiles (toggle con 'H', igual que antes)
                    git_ignored = false,
                },
                update_focused_file = { enable = true },
                git = { enable = true },
                diagnostics = { enable = true },

                -- ============================================
                -- WINDOW CONFIGURATION
                -- ============================================
                view = {
                    width = 35,
                },
            })
        end
    }
}
