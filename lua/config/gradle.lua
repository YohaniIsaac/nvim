-- ============================================
-- GRADLE - BUILD & COMPILE ERROR CHECKING
-- ============================================
-- Corre ./gradlew de forma asíncrona, muestra el output en vivo en un split,
-- reporta progreso vía fidget.nvim, y publica los errores del compilador en
-- quickfix + como diagnostics reales (mismo look que los del LSP).

local M = {}

-- Errores del compilador de Kotlin en los dos formatos que puede emitir gradle:
--   e: file:///abs/path/File.kt:12:5 mensaje            (K2, formato nuevo)
--   e: /abs/path/File.kt: (12, 5): mensaje              (formato clásico)
local errorformat = table.concat({
    [[%Ee:\ file://%f:%l:%c\ %m]],
    [[%Ww:\ file://%f:%l:%c\ %m]],
    [[%Ee:\ %f:\ (%l\,\ %c):\ %m]],
    [[%Ww:\ %f:\ (%l\,\ %c):\ %m]],
}, ",")

local diag_ns = vim.api.nvim_create_namespace("gradle")

local job = nil
local buf = nil
local output = {}

local function find_gradle_root()
    local start = vim.fn.expand("%:p:h")
    if start == "" then
        start = vim.fn.getcwd()
    end
    local found = vim.fs.find("gradlew", { path = start, upward = true })[1]
    return found and vim.fn.fnamemodify(found, ":h") or nil
end

local function get_output_win()
    for _, win in ipairs(vim.api.nvim_list_wins()) do
        if vim.api.nvim_win_get_buf(win) == buf then
            return win
        end
    end
    return nil
end

local function ensure_buf()
    if buf and vim.api.nvim_buf_is_valid(buf) then
        return buf
    end
    buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].buftype = "nofile"
    vim.bo[buf].filetype = "gradle-output"
    vim.api.nvim_buf_set_name(buf, "Gradle Output")
    return buf
end

local function append(lines)
    vim.list_extend(output, lines)
    if not (buf and vim.api.nvim_buf_is_valid(buf)) then
        return
    end
    vim.bo[buf].modifiable = true
    vim.api.nvim_buf_set_lines(buf, -1, -1, false, lines)
    vim.bo[buf].modifiable = false
    local win = get_output_win()
    if win then
        vim.api.nvim_win_set_cursor(win, { vim.api.nvim_buf_line_count(buf), 0 })
    end
end

-- Gradle en --console=plain no expone un porcentaje real de avance (eso solo
-- existe en --console=rich, que usa control codes de terminal difíciles de
-- parsear). En su lugar mostramos un spinner + la tarea que va corriendo +
-- cuántas tareas van procesadas, que es lo que de verdad se puede saber.
local function make_progress_tracker(task_desc)
    local ok, progress = pcall(require, "fidget.progress")
    if not ok then
        return { report_line = function() end, finish = function() end }
    end
    local handle = progress.handle.create({
        title = "Gradle",
        message = "iniciando " .. task_desc .. "...",
        lsp_client = { name = "./gradlew" },
    })
    local count = 0
    return {
        report_line = function(line)
            local task_name, status = line:match("^> Task (%S+)%s*(.*)$")
            if task_name then
                count = count + 1
                local msg = ("[%d] %s"):format(count, task_name)
                if status ~= "" then
                    msg = msg .. " " .. status
                end
                handle:report({ message = msg })
            end
        end,
        finish = function(ok_result, summary)
            handle:report({ message = summary })
            if ok_result then
                handle:finish()
            else
                handle:cancel()
            end
        end,
    }
end

-- Convierte las entradas del quickfix en diagnostics reales sobre cada buffer
-- (mismo mecanismo que usa el LSP), para verlas inline y navegar con
-- <leader>d / [d / ]d como ya hacés con los diagnostics normales.
local function publish_diagnostics(items)
    vim.diagnostic.reset(diag_ns)
    local by_buf = {}
    for _, item in ipairs(items) do
        if item.bufnr and item.bufnr > 0 then
            by_buf[item.bufnr] = by_buf[item.bufnr] or {}
            table.insert(by_buf[item.bufnr], {
                lnum = math.max(item.lnum - 1, 0),
                col = math.max(item.col - 1, 0),
                severity = item.type == "W" and vim.diagnostic.severity.WARN or vim.diagnostic.severity.ERROR,
                message = item.text,
                source = "gradle",
            })
        end
    end
    for bufnr, diags in pairs(by_buf) do
        vim.diagnostic.set(diag_ns, bufnr, diags)
    end
end

function M.cancel()
    if job then
        job:kill(15)
        vim.notify("Gradle: build cancelado", vim.log.levels.WARN, { title = "Gradle" })
    end
end

function M.run(task)
    if job then
        vim.notify("Ya hay un build de Gradle en curso (:GradleCancel para detenerlo)",
            vim.log.levels.WARN, { title = "Gradle" })
        return
    end

    local root = find_gradle_root()
    if not root then
        vim.notify("No se encontró gradlew en ningún directorio padre", vim.log.levels.ERROR, { title = "Gradle" })
        return
    end

    output = {}
    ensure_buf()
    vim.bo[buf].modifiable = true
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, {})
    vim.bo[buf].modifiable = false

    if not get_output_win() then
        vim.cmd("botright split")
        vim.api.nvim_win_set_buf(0, buf)
        vim.api.nvim_win_set_height(0, 15)
        vim.cmd("wincmd p")
    end

    local task_desc = table.concat(task, " ")
    local cmd = { "./gradlew", "--console=plain" }
    vim.list_extend(cmd, task)
    append({ "$ " .. table.concat(cmd, " "), "" })

    local progress = make_progress_tracker(task_desc)

    -- vim.system entrega los chunks de stdout/stderr sin garantizar que estén
    -- alineados por línea, así que hay que bufferizar el resto parcial entre chunks.
    local function make_line_reader()
        local leftover = ""
        return function(_, data)
            if not data then
                return
            end
            leftover = leftover .. data
            local lines = vim.split(leftover, "\n")
            leftover = table.remove(lines)
            if #lines > 0 then
                vim.schedule(function()
                    append(lines)
                    for _, line in ipairs(lines) do
                        progress.report_line(line)
                    end
                end)
            end
        end, function()
            if leftover ~= "" then
                append({ leftover })
                leftover = ""
            end
        end
    end

    local on_stdout, flush_stdout = make_line_reader()
    local on_stderr, flush_stderr = make_line_reader()

    job = vim.system(cmd, {
        cwd = root,
        stdout = on_stdout,
        stderr = on_stderr,
    }, function(result)
        vim.schedule(function()
            flush_stdout()
            flush_stderr()
            job = nil

            -- Parsear sin tocar el quickfix real todavía, para poder filtrar
            -- las líneas que no matchearon el errorformat (quedan con valid=0
            -- y ensuciarían la lista con todo el log de gradle).
            local parsed = vim.fn.getqflist({ lines = output, efm = errorformat })
            local items = vim.tbl_filter(function(item) return item.valid == 1 end, parsed.items)
            vim.fn.setqflist({}, " ", { title = "Gradle", items = items })
            publish_diagnostics(items)
            local qf_count = #items

            local ok_result = result.code == 0
            local summary
            if ok_result then
                summary = "build OK"
            else
                summary = ("build FALLÓ (código %d, %d error%s)"):format(result.code, qf_count, qf_count == 1 and "" or "es")
            end
            progress.finish(ok_result, summary)
            vim.notify("Gradle: " .. summary, ok_result and vim.log.levels.INFO or vim.log.levels.ERROR,
                { title = "Gradle" })

            if qf_count > 0 then
                local trouble_ok = pcall(require, "trouble")
                if trouble_ok then
                    vim.cmd("Trouble qflist toggle")
                else
                    vim.cmd("copen")
                end
            end
        end)
    end)
end

-- ============================================
-- COMANDOS
-- ============================================
vim.api.nvim_create_user_command("GradleBuild", function()
    M.run({ "build" })
end, { desc = "gradlew build" })

vim.api.nvim_create_user_command("GradleTask", function(opts)
    if opts.args == "" then
        vim.notify("Uso: :GradleTask <tarea> (ej: assembleDebug, :app:compileDebugKotlin)",
            vim.log.levels.WARN, { title = "Gradle" })
        return
    end
    M.run(vim.split(opts.args, "%s+"))
end, { nargs = "*", desc = "gradlew <tarea custom>" })

vim.api.nvim_create_user_command("GradleCancel", function()
    M.cancel()
end, { desc = "Cancelar build de Gradle en curso" })

-- ============================================
-- KEYMAPS
-- ============================================
vim.keymap.set("n", "<leader>Kb", ":GradleBuild<CR>", { noremap = true, silent = true, desc = "Gradle: build" })
vim.keymap.set("n", "<leader>Kt", function()
    vim.ui.input({ prompt = "Gradle task: ", default = "assembleDebug" }, function(input)
        if input and input ~= "" then
            M.run(vim.split(input, "%s+"))
        end
    end)
end, { noremap = true, silent = true, desc = "Gradle: run task" })
vim.keymap.set("n", "<leader>Ke", ":Trouble qflist toggle<CR>",
    { noremap = true, silent = true, desc = "Gradle: ver errores (Trouble)" })

return M
