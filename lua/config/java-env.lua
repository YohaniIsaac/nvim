-- ============================================
-- JAVA ENV - REUSE ANDROID STUDIO'S BUNDLED JDK
-- ============================================
-- No hay JDK del sistema instalado. Android Studio trae uno (JBR) que sirve
-- para el LSP de Kotlin y para correr Gradle sin necesidad de abrir el IDE.
if vim.fn.executable("java") == 0 then
    local jbr = "/opt/android-studio/jbr"
    if vim.fn.isdirectory(jbr) == 1 then
        vim.env.JAVA_HOME = jbr
        vim.env.PATH = jbr .. "/bin:" .. vim.env.PATH
    end
end

vim.env.ANDROID_HOME = vim.env.ANDROID_HOME or (vim.env.HOME .. "/Android/Sdk")
vim.env.ANDROID_SDK_ROOT = vim.env.ANDROID_SDK_ROOT or vim.env.ANDROID_HOME
