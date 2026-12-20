# Neovim Configuration

> `<leader>nh` → Notification history (historial de notificaciones)

## Índice

- [Requisitos Previos](#requisitos-previos)
  - [Dependencias del Sistema](#dependencias-del-sistema)
  - [Configuración de Neovim](#configuración-de-neovim)
  - [Verificación de LaTeX](#verificación-de-latex)
- [Plugins](#plugins)
  - [Explorador de Archivos](#explorador-de-archivos)
    - [nvim-tree](#nvim-tree)
  - [Búsqueda y Navegación](#búsqueda-y-navegación)
    - [Snacks Picker](#snacks-picker)
    - [Harpoon](#harpoon)
    - [Marks.nvim](#marksnvim---marcas-visuales)
    - [FZF](#fzf)
  - [LSP y Autocompletado](#lsp-y-autocompletado)
    - [Mason + LSP Config](#mason--lsp-config)
    - [nvim-cmp](#nvim-cmp)
  - [Kotlin / Android (Gradle)](#kotlin--android-gradle)
  - [Edición de Código](#edición-de-código)
    - [Búsqueda y Reemplazo](#búsqueda-y-reemplazo)
    - [Comentarios (gc)](#comentarios-gc)
    - [Conform](#conform)
    - [Better Whitespace](#better-whitespace)
    - [Treesitter](#treesitter)
  - [Python](#python)
    - [nvim-ufo](#nvim-ufo)
  - [LaTeX](#latex)
    - [VimTeX](#vimtex)
    - [texlab + ChkTeX](#texlab--chktex-lsp-integrado)
  - [Git](#git)
    - [Vim Fugitive](#vim-fugitive)
    - [Diff / Resolución de conflictos](#diff--resolución-de-conflictos)
    - [Diffview](#diffview-todos-los-archivos-modificados)
    - [Git Blame](#git-blame)
  - [Apariencia](#apariencia)
    - [Barbar](#barbar)
    - [Tema, statusline y efectos](#tema-statusline-y-efectos)
  - [Utilidades](#utilidades)
    - [Trouble](#trouble)
    - [Fidget](#fidget)
    - [Translate.nvim](#translatenvim)
    - [Code Checker](#code-checker-oxycontroller)
    - [Render Markdown](#render-markdown)
    - [Snacks.nvim](#snacksnvim)
    - [Window Picker](#window-picker)
    - [Duck](#duck)
- [Atajos de Teclado](#atajos-de-teclado)
  - [Navegación](#navegación)
  - [Marks](#marks)
  - [Edición](#edición)
  - [Buffers](#buffers)
  - [Terminal](#terminal)
  - [Git (atajos)](#git-1)
  - [Traducción](#traducción)
  - [Python (atajos)](#python-1)
  - [LSP (atajos)](#lsp)
  - [Kotlin / Gradle (atajos)](#kotlin--gradle)
  - [Markdown](#markdown)
  - [Utilidades (atajos)](#utilidades-1)
  - [Snacks.nvim (atajos)](#snacksnvim-1)
- [Comandos Útiles](#comandos-útiles)

---

## Requisitos Previos

### Dependencias del Sistema

#### **Arch Linux**
```bash
# Herramientas básicas
sudo pacman -S git curl nodejs npm python python-pip ripgrep fd

# LaTeX (texlive completo)
sudo pacman -S texlive-most texlive-lang texlive-binextra

# Visor PDF (Zathura), soporte Python y neovim-remote (inverse search de LaTeX)
./install-deps.sh

# Herramientas opcionales
sudo pacman -S clang cmake
```

`install-deps.sh` (en la raíz de este repo) instala `zathura`, `zathura-pdf-mupdf` y `python-pynvim` con pacman, y `neovim-remote` (`nvr`) desde AUR con yay.

#### **Ubuntu/Debian**
```bash
# Herramientas básicas
sudo apt update
sudo apt install git curl nodejs npm python3 python3-pip ripgrep fd-find

# LaTeX (texlive completo)
sudo apt install texlive-full texlive-lang-spanish chktex

# Visor PDF, soporte Python y neovim-remote
sudo apt install zathura python3-pynvim
pip install --user neovim-remote

# Herramientas opcionales
sudo apt install clang cmake
```

### Configuración de Neovim

1. **Language Servers**: se instalan solos al abrir Neovim (`mason-lspconfig` con `ensure_installed`):
   `lua_ls`, `clangd`, `cssls`, `html`, `texlab` y `kotlin_language_server`.
   Para revisar o instalar otros manualmente:
   ```vim
   :Mason
   ```
2. **Kotlin / Gradle** necesitan un JDK. Si `java` no está en el `PATH`, `lua/config/java-env.lua` usa el JDK que trae Android Studio (`/opt/android-studio/jbr`) y define `ANDROID_HOME` (por defecto `~/Android/Sdk`).
3. **Botones locales del dashboard**: los accesos de Alpha se pueden sobreescribir por máquina en `lua/local/dashboard_buttons.lua` (ignorado por git).

### Verificación de LaTeX

Para verificar que LaTeX está correctamente configurado:
```bash
# Verificar texlive
latex --version

# Verificar ChkTeX
chktex --version

# Verificar Zathura y neovim-remote
zathura --version
nvr --version

# Verificar texlab (después de instalar desde Mason)
~/.local/share/nvim/mason/bin/texlab --version
```

También puedes correr `:LaTeXDebug` dentro de Neovim para ver qué detecta la configuración.

---

## Plugins

### Explorador de Archivos

#### **nvim-tree**
Explorador de archivos con estado de Git y diagnósticos. Reemplazó a Neo-tree porque agrupa las cadenas de carpetas con un solo hijo en una sola línea (como las *compact folders* de VSCode): `core/model/src/kotlin/com/...` se ve en una línea en vez de 8 niveles.

**Uso básico:**
- `Ctrl+n` - Abrir/cerrar nvim-tree
- `Enter` / `o` - Abrir archivo (si hay varias ventanas, pregunta en cuál con el selector de ventanas)
- `Ctrl+v` / `Ctrl+x` - Abrir en split vertical / horizontal
- `H` - Mostrar/ocultar dotfiles (se muestran por defecto)
- `I` - Mostrar/ocultar archivos ignorados por git
- `R` - Refrescar vista
- `-` - Subir al directorio padre

**Gestión de archivos:**
- `a` - Crear nuevo archivo (termina con `/` para crear carpeta)
- `d` - Eliminar archivo/carpeta (pide confirmación)
- `r` - Renombrar archivo/carpeta
- `c` - Copiar archivo
- `x` - Cortar archivo
- `p` - Pegar archivo copiado/cortado
- `y` / `Y` / `gy` - Copiar nombre / ruta relativa / ruta absoluta

**Ayuda:**
- `g?` - Ver todos los comandos disponibles

El árbol sigue al archivo abierto (`update_focused_file`) y usa los atajos por defecto de nvim-tree.

---

### Búsqueda y Navegación

#### **Snacks Picker**
Buscador fuzzy de `snacks.nvim` para archivos, texto y más. Reemplazó a Telescope (mismos atajos) y también se usa para `vim.ui.select`.

**Uso básico:**
- `<leader>pf` - Buscar archivos por nombre, partiendo del directorio desde donde abriste nvim
- `Ctrl+p` - Buscar archivos trackeados por Git (siempre desde la raíz del repo)
- `<leader>ps` - Búsqueda de texto en vivo

**Búsquedas avanzadas:**
- `<leader>ff` / `<leader>fg` - Live grep (igual que `<leader>ps`)
- `<leader>gg` / `<leader>gw` - Buscar palabra bajo cursor
- `<leader>fe` - Búsqueda con exclusiones: pide el término y patrones extra a excluir (separados por coma)

Todas las búsquedas **de texto** (`ps`, `ff`, `fg`, `gg`, `gw`, `fe`) parten de la raíz del repo git que contiene el buffer actual, aunque hayas abierto nvim desde una subcarpeta. Fuera de un repo usan el directorio actual. Incluyen archivos ocultos e ignorados por git, excepto `.git`, `.venv`, `build` y `.cache` (y `*.hex` en el grep).

**Símbolos y referencias (necesitan LSP):**
- `<leader>fs` - Símbolos (funciones, clases…) del archivo actual
- `<leader>fS` - Buscar un símbolo por nombre en todo el repo, sin estar parado sobre él (solo muestra símbolos dentro del repo, no la librería estándar que devuelve lua_ls)
- `<leader>fr` - Referencias del símbolo bajo el cursor en un picker con vista previa (alternativa a `grr`, que usa quickfix)

Estas tres solo funcionan con un LSP adjunto al buffer (hoy: Lua, C/C++, CSS, HTML, LaTeX, Kotlin). Sin LSP avisan y no abren nada: usa la búsqueda de texto.

Nota sobre Kotlin: `kotlin_language_server` responde `workspace/symbol` sin la posición (`range`) de cada símbolo y eso hacía fallar a snacks con `attempt to index field 'range'`. `lua/plugins/snacks.lua` lo parchea al abrir estos pickers: si falta la posición, ubica la declaración buscando el nombre en el archivo (`fun`/`class`/`val`… primero, luego la primera aparición). Es una heurística: en casos raros puede caer en otra línea del mismo archivo.

**Buscar una función (definición y llamadas):**
- Con LSP, cursor sobre el nombre: `gd` salta a la definición y `grr` lista la definición más todas las llamadas del proyecto (quickfix; `]q` / `[q` para recorrerla, `<leader>xq` para verla en Trouble). `gr` hace lo mismo pero espera 1 s porque existen `grr`, `gra`, etc.
- Sin LSP (Python, Java, shell…): `<leader>gg` con el cursor sobre el nombre, o `<leader>ps` y escribirlo (`def nombre` para ver solo definiciones). Es búsqueda de texto: incluye comentarios y funciones homónimas.

#### **Harpoon**
Navegación rápida entre archivos marcados.

**Uso:**
- `<leader>a` - Marcar archivo actual
- `Ctrl+e` - Menú de archivos marcados
- `<leader>1` a `<leader>6` - Saltar a archivo marcado

#### **Marks.nvim - Marcas visuales**
Sistema de marcas mejorado con indicadores visuales en la columna izquierda.

**Crear marcas:**
- `m{a-z}` - Crear marca local (solo en el archivo actual)
- `m{A-Z}` - Crear marca global (entre archivos)
- `m;` - Toggle marca automática (usa siguiente letra disponible)

**Saltar a marcas:**
- `'{marca}` - Saltar a la línea de la marca
- `` `{marca} `` - Saltar a la posición exacta (línea y columna)
- `m]` - Siguiente marca
- `m[` - Marca anterior
- `''` - Volver a la posición anterior al último salto

**Gestionar marcas:**
- `dm` - Eliminar marca bajo el cursor
- `dm-` - Eliminar todas las marcas del buffer
- `dm=` - Eliminar todas las marcas en la línea actual
- `<leader>dma` - Eliminar todas las marcas locales (a-z) del buffer
- `<leader>dmA` - Eliminar TODAS las marcas (locales + globales)
- `m:` - Preview de la marca (ventana flotante)
- `<leader>m` - Navegador visual de marcas (snacks.nvim)

**Bookmarks especiales:**
- `m0` - Set bookmark (marcador con símbolo ⚑)
- `dm0` - Eliminar bookmark
- `m0]` / `m0[` - Navegar entre bookmarks

**Características visuales:**
- Las marcas se muestran en la columna izquierda con sus letras
- Diferentes colores para marcas locales (a-z) y globales (A-Z)
- Actualización automática cada 250ms

**Ejemplos de uso:**
- `ma` - Marca la línea actual como 'a' (aparece "a" en la columna izquierda)
- `'a` - Salta a la línea de la marca 'a'
- `m]` - Salta a la siguiente marca en el buffer
- `m;` - Marca rápida (usa siguiente letra disponible)
- `m0` - Crea un bookmark con símbolo ⚑

#### **FZF**
Integración de FZF para búsquedas rápidas.

**Uso:**
- `<leader>fz` - Comando :Files

---

### LSP y Autocompletado

#### **Mason + LSP Config**
Gestión de Language Servers: Lua (`lua_ls`), C/C++ (`clangd`), CSS (`cssls`), HTML (`html`), LaTeX (`texlab`) y Kotlin (`kotlin_language_server`). CMake queda comentado en `lua/plugins/lsp-config.lua` hasta que se necesite.

**Uso:**
- `K` - Documentación (hover)
- `gd` / `<leader>gd` - Ir a definición
- `gr` - Mostrar referencias
- `gi` - Ir a implementación
- `<leader>rn` - Renombrar símbolo
- `<leader>ca` - Code actions
- `[d` / `]d` - Diagnóstico anterior / siguiente
- `<leader>d` - Ver diagnóstico en ventana flotante

#### **nvim-cmp**
Motor de autocompletado inteligente.

**Uso:**
- `Ctrl+p/n` - Navegar sugerencias
- `Tab` - Siguiente sugerencia
- `Shift+Tab` - Sugerencia anterior
- `Enter` - Confirmar selección
- `Ctrl+Space` - Forzar autocompletado
- `Ctrl+e` - Cerrar menú

---

### Kotlin / Android (Gradle)

Soporte para proyectos Android/Kotlin sin abrir Android Studio.

**LSP:**
- `kotlin_language_server` se instala solo con Mason.
- Para ahorrar memoria, se detiene cuando no quedan buffers `.kt` abiertos o tras 5 minutos sin actividad, y vuelve a arrancar solo al entrar o editar un archivo Kotlin.
- JDK: si no hay `java` en el `PATH`, se usa el de Android Studio (ver [Configuración de Neovim](#configuración-de-neovim)).

**Build con Gradle (`lua/config/gradle.lua`):**
- Corre `./gradlew` de forma asíncrona desde la raíz del proyecto (busca `gradlew` hacia arriba desde el archivo actual).
- Muestra la salida en vivo en un split inferior ("Gradle Output").
- Informa el progreso con Fidget: tarea actual y cuántas van.
- Los errores y warnings del compilador de Kotlin quedan en el quickfix **y** como diagnósticos en los buffers (se navegan con `[d` / `]d` igual que los del LSP). Si hay errores, se abre Trouble con la lista.

**Uso:**
- `<leader>Kb` / `:GradleBuild` - `./gradlew build`
- `<leader>Kt` - Pide una tarea (por defecto `assembleDebug`) y la corre
- `:GradleTask <tarea>` - Corre una tarea puntual (ej: `:GradleTask :app:compileDebugKotlin`)
- `:GradleCancel` - Cancela el build en curso
- `<leader>Ke` - Ver errores del último build en Trouble

---

### Edición de Código

#### **Búsqueda y Reemplazo**
Buscar y reemplazar palabras con confirmación interactiva.

**Uso:**
- `<leader>p` - Buscar y reemplazar palabra bajo cursor
  - Coloca el cursor sobre una palabra
  - Presiona `<leader>p` (espacio + p)
  - Escribe el texto de reemplazo
  - Presiona Enter
  - Para cada ocurrencia te preguntará:
    - `y` - reemplazar esta ocurrencia
    - `n` - saltar esta ocurrencia
    - `a` - reemplazar todas las restantes
    - `q` o `Esc` - cancelar

**Ejemplo:**
1. Coloca el cursor sobre la palabra `foo`
2. Presiona `<leader>p`
3. Escribe `bar`
4. Presiona Enter
5. Confirma cada reemplazo con `y` o `n`

#### **Comentarios (gc)**
Comentar/descomentar código. Sin plugin: Neovim 0.10+ trae el operador `gc`.

**Uso:**
- `gcc` - Toggle comentario de la línea
- `gc` + movimiento (`gcip`, `gc3j`…) o `gc` en modo visual - Toggle de las líneas que cubre

C y C++ comentan con `/* … */` en vez de `//` (`lua/plugins/comment.lua`).

#### **Conform**
Formateo automático de código (clang-format para C/C++).

**Uso:**
- `<leader>kk` - Formatear archivo o selección
- `:Format` - Comando manual

#### **Better Whitespace**
Resalta y elimina espacios en blanco.

**Características:**
- Limpieza automática al guardar
- Resalta espacios al final de líneas

#### **Treesitter**
Resaltado de sintaxis avanzado, más `nvim-treesitter-context` (deja fija arriba la función o bloque en el que estás).

**Lenguajes instalados:**
- Python, Lua, C, JavaScript, CMake, YAML, Kotlin, Groovy

---

### Python

#### **nvim-ufo**
Plegado avanzado de docstrings de Python.

**Uso:**
- `<leader>dt` - Toggle docstring actual
- `<leader>df` - Plegar todos los docstrings
- `<leader>du` - Desplegar todos los docstrings
- `<leader>da` - Alternar plegar/desplegar todos
- `<leader>dn` - Siguiente docstring
- `<leader>dp` - Docstring anterior
- `:PythonDocHelp` - Ayuda completa

**Teclas nativas de folding:**
- `zo/zc` - Abrir/cerrar fold actual
- `zR/zM` - Abrir/cerrar todos los folds

---

### LaTeX

#### **VimTeX**

Editor LaTeX con compilación automática y visualización en Zathura.

**Características:**

- Compilación continua con latexmk
- Archivos auxiliares en carpeta `build/`
- Sincronización bidireccional con Zathura (SyncTeX + `nvr`)
- Detección automática de la raíz del proyecto

**Uso básico:**

**Compilación:**

- `<leader>ll` - Iniciar compilación continua (latexmk detecta cambios automáticamente)
- `<leader>lk` - Detener compilación
- `<leader>lc` - Limpiar archivos auxiliares
- `<leader>lb` - Recompilar desde cero (elimina build/)

**Cómo funciona la compilación continua:**
1. Presiona `<leader>ll` para iniciar
2. latexmk se queda escuchando cambios en todos los archivos `.tex` del proyecto
3. Cada vez que guardas (`Ctrl+s`), latexmk detecta el cambio y recompila automáticamente
4. El PDF se actualiza automáticamente en Zathura sin necesidad de reabrir
5. Usa `<leader>lk` para detener la compilación continua cuando termines

**Visualización:**

- `<leader>lv` - Abrir PDF en Zathura en la posición actual (busca automáticamente en build/)
  - Detecta el archivo principal del proyecto automáticamente
  - Funciona desde archivos secundarios (no necesitas estar en el main.tex)
  - Si no encuentra el PDF específico, busca cualquier PDF en build/ como fallback
  - **Tip:** Para proyectos multi-archivo, agrega `% !TEX root = main.tex` al inicio de archivos secundarios
- `Ctrl+Click` en el PDF - Salta a esa línea en Neovim (inverse search, requiere `nvr`)

**Navegación:**

- `<leader>lt` - Tabla de contenidos
- `<leader>li` - Información de VimTeX
- `<leader>ls` - Estado de compilación
- `<leader>lw` - Contar palabras

**Navegación LSP (texlab):**

- `gd` - Ir a definición (comandos, labels, referencias)
- `gr` - Ver todas las referencias
- `K` - Documentación hover (info de comandos LaTeX)

**Diagnósticos (texlab + ChkTeX):**

- `<leader>le` - Ver diagnóstico flotante (línea actual)
- `<leader>lp` - Error anterior
- `<leader>ln` - Siguiente error
- `<leader>lq` - Lista de diagnósticos (location list)
- `<leader>ee` - Ver TODOS los errores (texlab + ChkTeX completo)

**Gestión de build/:**

- `<leader>ld` - Eliminar carpeta build/
- `<leader>lx` - Copiar PDF a raíz del proyecto

**Comandos:**

- `:LaTeXHelp` - Ayuda completa de comandos
- `:LaTeXDebug` - Ver información del proyecto (rutas, PDFs)
- `:LaTeXTemplate` - Insertar plantilla básica
- `:BuildClean` - Eliminar build/
- `:BuildRebuild` - Limpiar y recompilar
- `:PDFCopy` - Copiar PDF a raíz
- `:LaTeXChkTeX` - Ejecutar solo ChkTeX manualmente
- `:LaTeXErrors` - Ver análisis completo (texlab + ChkTeX)

**Snippets disponibles:**

Los siguientes snippets personalizados están configurados con alta prioridad:

- `fig` + Tab → Figure completo con center, includegraphics, caption y label
  ```latex
  \begin{figure}
      \begin{center}
          \includegraphics[width=0.95\textwidth]{figures/|cursor|}
      \end{center}
      \caption{}
      \label{fig:}
  \end{figure}
  ```

- `eq` + Tab → Entorno equation
  ```latex
  \begin{equation}
      |cursor|
  \end{equation}
  ```

- `sec` + Tab → Section con label
  ```latex
  \section{Título}
  \label{sec:etiqueta}
  ```

- `beg` + Tab → Entorno genérico begin/end
  ```latex
  \begin{environment}
      |cursor|
  \end{environment}
  ```

**Tip:** Escribe el trigger y presiona Tab para expandir el snippet. Usa Tab para saltar entre los campos editables.

**Agregar más snippets:** Edita `lua/plugins/latex.lua` en la sección "CUSTOM LATEX SNIPPETS".

**Nota sobre proyectos multi-archivo:**

VimTeX detecta automáticamente la raíz del proyecto y el archivo principal, por lo que puedes trabajar en archivos dentro de subcarpetas y siempre compilará el documento principal.

**Para proyectos con estructura multi-archivo:**
- VimTeX intenta detectar automáticamente cuál es el archivo principal (el que tiene `\documentclass`)
- Si la detección automática falla, agrega este comentario al inicio de tus archivos secundarios:
  ```latex
  % !TEX root = main.tex
  % O si está en un subdirectorio:
  % !TEX root = ../main.tex
  ```
- Después de agregar el comentario, recarga con `:VimtexReload` o `<leader>rr`
- Una vez configurado, todos los comandos (`<leader>ll`, `<leader>lv`, etc.) funcionarán correctamente desde cualquier archivo del proyecto

**Control de concealment (ocultamiento de comandos):**

VimTeX oculta ciertos comandos LaTeX (como `\vspace{}`, `\hspace{}`, etc.) para mejorar la legibilidad. Para controlar esto:

- `:set conceallevel=0` - Mostrar todo (sin ocultamiento)
- `:set conceallevel=1` - Ocultar parcialmente
- `:set conceallevel=2` - Ocultar completamente (por defecto en muchos setups)

#### **texlab + ChkTeX (LSP integrado)**

**¿Qué es?**

texlab es el Language Server oficial para LaTeX que proporciona:
- Autocompletado inteligente de comandos, entornos y referencias
- Navegación por el código (ir a definición, ver referencias)
- Análisis de errores en tiempo real mediante ChkTeX integrado

**Diagnósticos en tiempo real:**

texlab ejecuta ChkTeX automáticamente mientras editas (con 500ms de delay) y muestra:
- **Errores de ChkTeX**: uso incorrecto de comandos, problemas de estilo
- **Warnings de texlab**: referencias indefinidas, comandos desconocidos
- **Hints**: sugerencias de mejora

Los diagnósticos aparecen como:
- Símbolos en la columna lateral (, , , )
- Subrayados en el código
- Virtual text al final de la línea
- Ventanas flotantes con `<leader>le` o `<leader>ee`

**Diferencias entre comandos de errores:**
- `<leader>le` → Muestra solo el error de la **línea actual** (rápido)
- `<leader>ee` → Ejecuta ChkTeX completo y muestra **todos los errores** del archivo (detallado)
- `<leader>lp` / `<leader>ln` → Navega entre errores detectados

**Configuración:**
- ChkTeX se configura en `~/.chktexrc` (para silenciar warnings molestos)
- texlab se configura en `lua/plugins/lsp-config.lua`
- VimTeX, Zathura y los comandos `:LaTeX*` se configuran en `lua/plugins/latex.lua`

---

### Git

#### **Vim Fugitive**
Herramienta Git integrada.

**Uso:**
- `<leader>gs` - Git status
- `<leader>gb` - Ver ramas

#### **Diff / Resolución de conflictos**
Comandos para comparar revisiones y resolver conflictos de merge/rebase con vistas verticales sincronizadas (scroll y cursor bindeados) y sin folds (siempre se ve el archivo completo).

**Uso:**
- `<leader>gf` - Diff rápido del archivo actual contra `HEAD` en una pestaña nueva a pantalla completa: a la izquierda la versión `HEAD` (solo lectura), a la derecha tu buffer (editable, incluye cambios sin guardar). Con soft wrap en ambos paneles (`linebreak`, `breakindent`, marcador `↪ `), pensado para líneas largas como las de markdown. Se cierra con `q` o volviendo a pulsar `<leader>gf`
- `<leader>gr` - Pide una revisión (por defecto `upstream/dev`) y abre un diff vertical del archivo actual contra ella
- `<leader>gU` - Diff vertical rápido del archivo actual contra `upstream/dev`
- `<leader>gH` - Carga la versión `HEAD` del archivo actual en el buffer (útil antes de diffear si hay cambios sin commitear)
- `<leader>gm` - Resolver conflicto de merge/rebase: abre el 3-way diff vertical (`Gvdiffsplit!`)
- `zR` - Desplegar todos los folds en la ventana de diff actual (ya aplicado automáticamente al entrar en modo diff)

Nota: `Gvdiffsplit` diffea solo el buffer/archivo actual, no todos los archivos modificados a la vez. Para ver todos los cambios del repo, usa Diffview (abajo).

Nota sobre `<leader>gf` y el soft wrap: el modo diff apaga `wrap` por su cuenta, así que la tecla lo vuelve a activar en los dos paneles. Para que los paneles sigan alineados también desactiva `smoothscroll`, quita la columna de signos y de folds, y iguala el ancho de texto de ambos lados (con un ancho total impar un panel queda 1 columna más angosto). Límite que no se puede arreglar con el diff nativo: Neovim alinea los paneles por número de línea, no por fila de pantalla. Si un párrafo cambiado ocupa distinto número de filas en cada lado, lo que viene debajo queda desfasado verticalmente dentro de la pantalla. Al hacer scroll, las primeras líneas visibles vuelven a coincidir. Si el desfase molesta, `:windo set nowrap` en esa pestaña lo elimina. `<leader>gf` solo funciona con archivos que ya existen en `HEAD` (avisa si es nuevo o no está versionado).

Nota: `<leader>gd` está reservado para "ir a definición" (LSP), no para diff — por eso este comando vive en `<leader>gr`.

#### **Diffview (todos los archivos modificados)**
Vista multi-archivo: panel lateral con la lista de archivos cambiados (working tree vs HEAD) y diff side-by-side al seleccionar cada uno.

**Uso:**
- `<leader>gD` - Abrir Diffview con todos los archivos modificados
- `<leader>gq` - Cerrar Diffview
- Dentro del panel de archivos: `Enter` para abrir el diff de ese archivo, `j`/`k` para navegar la lista, `]c`/`[c` para saltar entre hunks dentro del diff

#### **Git Blame**
Muestra información de Git blame inline y en ventana flotante.

**Características:**
- **Desactivado por defecto** (para activar: `:GitBlameToggle`)
- Blame inline: muestra autor, fecha y resumen al final de cada línea
- Blame flotante: selecciona código en modo visual y usa `<leader>gv` para ver historial completo con diffs

**Uso:**
- `:GitBlameToggle` - Activar/desactivar blame inline
- `:GitBlameEnable` - Activar blame inline
- `:GitBlameDisable` - Desactivar blame inline
- `<leader>gv` (modo visual) - Ver git log -L de selección en ventana flotante
  - Muestra: commit hash, autor, fecha, mensaje, diff completo con syntax highlighting
- Ventana flotante: presiona `q` o `Esc` para cerrar

---

### Apariencia

#### **Barbar**
Barra de pestañas para buffers.

**Uso:**
- `Tab + número (1-9)` - Saltar a buffer
- `Tab+0` - Último buffer
- `Tab+Tab` - Siguiente buffer
- `Shift+Tab` - Buffer anterior
- `<leader>c` - Cerrar buffer

#### **Tema, statusline y efectos**
Sin atajos propios; se configuran en `lua/plugins/`:
- **Catppuccin** - Tema de colores (atenúa las ventanas inactivas)
- **Lualine** - Statusline con la ruta completa del archivo
- **Alpha** - Dashboard de inicio con accesos a proyectos (sobreescribibles en `lua/local/dashboard_buttons.lua`)
- **hlchunk.nvim** - Resaltado de bloques de indentación
- **smear-cursor.nvim** y **SmoothCursor.nvim** - Animaciones del cursor
- **tiny-glimmer.nvim** - Destello al copiar y pegar
- **todo-comments.nvim** - Resalta `TODO`, `FIXME`, `NOTE`, etc.
- **Íconos para Zephyr** (`icons-zephyr.lua`) - Íconos propios para `CMakeLists.txt`, `prj.conf` y otros archivos de Zephyr

---

### Utilidades

#### **Trouble**
Panel con la lista de diagnósticos o del quickfix, más cómodo que `:copen`.

**Uso:**
- `<leader>xx` - Diagnósticos del proyecto
- `<leader>xq` - Quickfix (ahí caen los errores de Gradle)

#### **Fidget**
Muestra el progreso del LSP (indexación, carga) y de los builds de Gradle con un spinner en la esquina inferior derecha. Sin atajos.

#### **Translate.nvim**
Traducción de texto con Google Translate.

**Uso:**
**Traducción básica:**
- `<leader>te` - Traducir a español (flotante)
- `<leader>ti` - Traducir a inglés (flotante)
- `<leader>tw` - Traducir palabra bajo cursor (español)
- `<leader>twi` - Traducir palabra bajo cursor (inglés)

**Traducción con inserción:**
- `<leader>tei` - Traducir e insertar (español)
- `<leader>tii` - Traducir e insertar (inglés)

**Traducción con reemplazo:**
- `<leader>ter` - Traducir y reemplazar (español)
- `<leader>tir` - Traducir y reemplazar (inglés)

**Comentarios:**
- `<leader>tc` - Traducir comentario (español)
- `<leader>tci` - Traducir comentario (inglés)

**Ventana dividida:**
- `<leader>ts` - Traducir en ventana dividida

**Comandos:**
- `:TranslateHelp` - Ayuda completa
- `:TranslateEngine {motor}` - Cambiar motor de traducción

#### **Code Checker (Oxycontroller)**

Ejecuta el script `./scripts/checker` en el proyecto oxycontroller.

**Uso:**
- `<leader>cc` - Ejecutar checker sobre archivo actual (ventana flotante)
  - Solo funciona dentro del proyecto oxycontroller
  - Muestra resultados en ventana flotante (80% del tamaño de pantalla)
  - Presiona `q` o `Esc` para cerrar
  - Ejecuta: `./scripts/checker -k <archivo_actual>`

#### **Render Markdown**
Renderiza el Markdown dentro del mismo buffer (`render-markdown.nvim`), sin navegador ni Node.js: títulos con íconos y color, tablas formateadas, bloques de código con fondo, listas y checkboxes. Las imágenes embebidas se muestran con el módulo `image` de snacks.nvim.

**Características:**
- Se renderiza en modo normal y de comandos; en modo insert se ve el Markdown crudo para editar
- Solo se activa en archivos `.md`

**Uso (solo en archivos .md):**
- `<leader>lv` - Activar/desactivar el renderizado
- `:RenderMarkdown toggle` - Lo mismo, como comando

**Nota:** `<leader>lv` se comparte con LaTeX para facilitar la memorización: en `.tex` abre el PDF y en `.md` alterna el renderizado.

#### **Snacks.nvim**
Colección de plugins de calidad de vida (40+ módulos). Además del picker (ver [Snacks Picker](#snacks-picker)):

**Características principales:**

**Marks:**
- `<leader>m` - Navegador de marcas (los indicadores en la columna los pone marks.nvim)

**Notificaciones:**
- Sistema de notificaciones mejorado
- `<leader>nh` - Historial de notificaciones
- `<leader>nd` - Descartar notificaciones

**Scratch buffers (buffers temporales):**
- `<leader>.` - Abre/cierra un buffer temporal para notas o pruebas
  - Se guarda automáticamente en disco
  - Persiste entre sesiones de Neovim
  - Útil para código de prueba, notas rápidas, snippets temporales
- `<leader>S` - Selecciona entre múltiples scratch buffers
  - Puedes tener varios scratch buffers para diferentes propósitos

**Buffer delete mejorado:**
- `<leader>bd` - Cierra el buffer actual sin romper el layout de ventanas
  - Problema normal: `:bdelete` cierra ventanas si ese buffer está abierto múltiples veces
  - Con snacks: Cierra el buffer pero mantiene todas las ventanas abiertas

**Funcionalidades automáticas:**
- Smooth scrolling automático
- Indent guides visuales
- LSP word references (resalta referencias automáticamente)
- Bigfile handling (optimiza archivos grandes >1MB)

#### **Window Picker**
Selector visual de ventanas.

**Uso:**
- `<leader>w` - Activar selector

#### **Duck**
Emojis animados en pantalla (diversión).

**Uso:**
- `<leader>da` - 30 🍺
- `<leader>ds` - 30 🤬
- `<leader>dd` - 30 💜
- `<leader>dk` - Eliminar todos

**Nota:** en archivos Python, `<leader>da` alterna los docstrings (atajo local del buffer) en vez de lanzar los emojis.

---

## Atajos de Teclado

### Navegación

| Atajo | Acción |
|-------|--------|
| `Ctrl+n` | Abrir/cerrar nvim-tree |
| `<leader>pf` | Buscar archivos |
| `Ctrl+p` | Buscar archivos de Git |
| `<leader>ps` | Buscar texto (live grep, desde la raíz del repo) |
| `<leader>fs` | Símbolos del archivo actual (LSP) |
| `<leader>fS` | Buscar símbolo por nombre en todo el repo (LSP) |
| `<leader>fr` | Referencias del símbolo bajo el cursor (LSP, picker) |
| `<leader>a` | Marcar en Harpoon |
| `Ctrl+e` | Menú Harpoon |
| `<leader>1-6` | Saltar a archivo marcado |
| `Ctrl+h/j/k/l` | Moverse entre ventanas |
| `Alt+Arrow` | Intercambiar ventanas (swap) |
| `Ctrl+Shift+Arrow` | Redimensionar ventanas |
| `<leader>w` | Selector visual de ventanas |

### Marks

| Atajo | Acción |
|-------|--------|
| `m{a-z}` | Crear marca local |
| `m{A-Z}` | Crear marca global |
| `m;` | Marca automática |
| `'{marca}` | Saltar a marca |
| `m]` / `m[` | Siguiente/anterior marca |
| `dm` | Eliminar marca bajo cursor |
| `dm-` | Eliminar todas las marcas |
| `<leader>dma` | Eliminar marcas locales (a-z) |
| `<leader>dmA` | Eliminar TODAS las marcas |
| `m:` | Preview marca |
| `<leader>m` | Navegador de marcas |
| `m0` | Bookmark especial |

### Edición

| Atajo | Acción |
|-------|--------|
| `gc` | Comentar/descomentar |
| `<leader>kk` | Formatear código |
| `<leader>p` | Buscar y reemplazar palabra bajo cursor |
| `Ctrl+s` | Guardar (con limpieza) |
| `Ctrl+c` | Copiar (visual) |
| `Ctrl+v` | Pegar |
| `<leader>ya` | Copiar todo el archivo |
| `Ctrl+j` (insert) | Scroll documento hacia abajo |
| `Ctrl+k` (insert) | Scroll documento hacia arriba |

### Buffers

| Atajo | Acción |
|-------|--------|
| `Tab+número` | Ir a buffer N |
| `Tab+Tab` | Siguiente buffer |
| `Shift+Tab` | Buffer anterior |
| `<leader>c` | Cerrar buffer |
| `<leader>bd` | Cerrar buffer sin romper el layout de ventanas (snacks) |
| `<leader>bn` | Cerrar buffer y abrir siguiente |

### Terminal

| Atajo | Acción |
|-------|--------|
| `<leader>t` | Abrir terminal |
| `<leader>q` | Cerrar ventana |
| `Ctrl+w` (en terminal) | Cambiar ventana |

### Git

| Atajo | Acción |
|-------|--------|
| `<leader>gs` | Git status |
| `<leader>gb` | Ver ramas |
| `<leader>gv` (visual) | Git blame flotante |
| `<leader>gf` | Diff rápido archivo actual vs HEAD (pestaña completa, soft wrap; `q` o la misma tecla cierra) |
| `<leader>gr` | Diff archivo actual contra revisión (pide input) |
| `<leader>gU` | Diff archivo actual contra `upstream/dev` |
| `<leader>gH` | Cargar versión HEAD del archivo actual |
| `<leader>gm` | Resolver conflicto (3-way diff) |
| `<leader>gD` | Diffview: todos los archivos modificados vs HEAD |
| `<leader>gq` | Cerrar Diffview |

### Traducción

| Atajo | Acción |
|-------|--------|
| `<leader>te` | Traducir a español |
| `<leader>ti` | Traducir a inglés |
| `<leader>tw` | Traducir palabra (ES) |
| `<leader>twi` | Traducir palabra (EN) |
| `<leader>tc` | Traducir comentario (ES) |
| `<leader>tci` | Traducir comentario (EN) |
| `<leader>tei` | Traducir e insertar (ES) |
| `<leader>ter` | Traducir y reemplazar (ES) |
| `<leader>ts` | Traducir en split |

### Python

| Atajo | Acción |
|-------|--------|
| `<leader>dt` | Toggle docstring |
| `<leader>df` | Plegar docstrings |
| `<leader>du` | Desplegar docstrings |
| `<leader>da` | Alternar todos |
| `<leader>dn` | Siguiente docstring |
| `<leader>dp` | Docstring anterior |

### LSP

| Atajo | Acción |
|-------|--------|
| `K` | Documentación |
| `gd` / `<leader>gd` | Ir a definición |
| `gr` | Ver referencias |
| `gi` | Ir a implementación |
| `<leader>rn` | Renombrar símbolo |
| `<leader>ca` | Code actions |
| `[d` / `]d` | Diagnóstico anterior / siguiente |
| `<leader>d` | Ver diagnóstico flotante |
| `Tab` | Siguiente sugerencia |
| `Shift+Tab` | Sugerencia anterior |
| `Enter` | Confirmar |

### Kotlin / Gradle

| Atajo | Acción |
|-------|--------|
| `<leader>Kb` | `./gradlew build` |
| `<leader>Kt` | Correr una tarea de Gradle (pide cuál) |
| `<leader>Ke` | Ver errores del build en Trouble |

### Markdown

| Atajo | Acción |
|-------|--------|
| `<leader>lv` | Activar/desactivar el renderizado en el buffer |

**Nota:** `<leader>lv` se comparte con LaTeX para facilitar la memorización:
- En archivos `.tex` → abre el PDF en Zathura
- En archivos `.md` → alterna el renderizado de render-markdown

### Utilidades

| Atajo | Acción |
|-------|--------|
| `<leader>rr` | Recargar configuración completa de Neovim |
| `<leader>cc` | Code checker (oxycontroller) |
| `<leader>fz` | FZF Files |
| `<leader>xx` | Diagnósticos (Trouble) |
| `<leader>xq` | Quickfix (Trouble) |

### Snacks.nvim

| Atajo | Acción |
|-------|--------|
| `<leader>m` | Navegador de marcas |
| `<leader>nh` | Historial notificaciones |
| `<leader>nd` | Descartar notificaciones |
| `<leader>.` | Scratch buffer temporal |
| `<leader>S` | Seleccionar scratch buffer |
| `<leader>bd` | Delete buffer (mejorado) |

---

## Comandos Útiles

### Generales
```vim
:Lazy                 " Gestor de plugins
:Mason                " Gestor de LSP
:TranslateHelp        " Ayuda de traducción
:PythonDocHelp        " Ayuda de docstrings
:LaTeXHelp            " Ayuda de LaTeX
:Trouble diagnostics  " Panel de diagnósticos
```

### Gradle
```vim
:GradleBuild          " ./gradlew build
:GradleTask <tarea>   " ./gradlew <tarea> (ej: assembleDebug)
:GradleCancel         " Cancelar el build en curso
```

### Recargar Configuración

**Opción 1: Atajo rápido (recomendado)**
```vim
<leader>rr            " Recarga completa (limpia cache + reinicia LSP)
```

**Opción 2: Manual paso a paso**
```vim
" 1. Recargar init.lua
:source $MYVIMRC

" 2. Recargar archivo Lua específico (si estás editando uno)
:luafile %

" 3. Reiniciar LSP servers
:LspRestart

" 4. Recargar plugin específico (con Lazy)
:Lazy reload <nombre-plugin>
:Lazy reload latex.lua

" 5. Limpiar cache de módulos Lua (en línea de comandos Lua)
:lua for k,_ in pairs(package.loaded) do if k:match("^lua") or k:match("^config") or k:match("^plugins") then package.loaded[k] = nil end end
:source $MYVIMRC
```

**Tip:** Después de modificar snippets o configuración de LaTeX, usa `<leader>rr` para aplicar los cambios sin cerrar Neovim.

### Git
```vim
:Git                  " Fugitive
```

### Formateo
```vim
:Format               " Formatear código
:StripWhitespace      " Limpiar espacios
```
