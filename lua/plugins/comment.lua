-- ============================================
-- COMMENT SETTINGS BY FILE TYPE
-- ============================================
-- Neovim 0.10+ has a built-in gc operator (gcc = toggle line, gc{motion} and gc in visual mode = toggle the
-- lines they cover), so no plugin is needed. We only override commentstring for specific filetypes.

-- C and C++ use /* */ instead of //. The spaces inside the commentstring are the padding: the built-in operator
-- does not add any, and Comment.nvim used to ("/* code */").
vim.api.nvim_create_autocmd("FileType", {
    pattern = { "c", "cpp" },
    callback = function()
        vim.bo.commentstring = "/* %s */"
    end,
})

return {}
