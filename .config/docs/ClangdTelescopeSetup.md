# Configuring Neovim for Linux Kernel Development with clangd & Telescope

This guide explains how to set up Neovim's Native LSP client using `clangd` to browse the Linux kernel source tree, leveraging the `compile_commands.json` database.

## 1. Prerequisites: Generate `compile_commands.json`

The Linux kernel provides a script to generate the compilation database. `clangd` uses this to understand include paths, macros, and compiler flags.

At the root of your kernel tree:

```bash
# 1. Ensure the kernel is configured and ideally built once 
# to generate all necessary headers (like autoconf.h)
make defconfig
make -j$(nproc)

# 2. Generate the compile_commands.json file
./scripts/clang-tools/gen_compile_commands.py
```

## 2. Recommended Neovim Plugins

Add these to your plugin manager (e.g., `lazy.nvim`):

```lua
return {
  -- LSP Support
  {
    'neovim/nvim-lspconfig',
    dependencies = {
      'williamboman/mason.nvim',
      'williamboman/mason-lspconfig.nvim',
      -- Improved clangd integration
      'p00f/clangd_extensions.nvim',
    },
  },

  -- Search and Navigation UI
  {
    'nvim-telescope/telescope.nvim',
    dependencies = { 'nvim-lua/plenary.nvim' },
    config = function()
      require('telescope').setup({})
    end
  },
}
```

## 3. LSP Configuration (Lua)

Configure `clangd` to recognize the kernel environment. Place this in your `init.lua` or LSP configuration file.

```lua
local lspconfig = require('lspconfig')

lspconfig.clangd.setup({
  cmd = {
    "clangd",
    "--background-index",      -- Index the codebase in the background
    "--clang-tidy",            -- Enable linting
    "--header-insertion=never",-- Disable auto-adding #includes (prevents messy kernel headers)
    "--completion-style=detailed",
    "--function-arg-placeholders",
    "--fallback-style=llvm",
  },
  -- Ensure it finds the compile_commands.json at the kernel root
  root_dir = lspconfig.util.root_pattern("compile_commands.json", ".git"),
})

-- Keymaps for navigation
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('KernelLspConfig', {}),
  callback = function(ev)
    local opts = { buffer = ev.buf }
    local builtin = require('telescope.builtin')

    -- Go to Definition
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
    
    -- Search References via Telescope
    vim.keymap.set('n', 'gr', builtin.lsp_references, opts)
    
    -- Search Implementations/Call Sites
    vim.keymap.set('n', 'gi', builtin.lsp_implementations, opts)
    
    -- Fuzzy search symbols in the whole workspace
    vim.keymap.set('n', '<leader>ws', builtin.lsp_dynamic_workspace_symbols, opts)
    
    -- Hover documentation (very useful for complex kernel macros)
    vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
  end,
})
```

## 4. Tuning clangd for the Kernel (`.clangd`)

The kernel uses custom compiler flags and complex assembly that can sometimes confuse `clangd`. Create a `.clangd` file at the root of your kernel tree to help the indexer:

```yaml
# .clangd at kernel root
CompileFlags:
  Add: 
    - "-Wno-unknown-warning-option"
    - "-fno-integrated-as"
Index:
  Background: Build
```

## 5. Usage Tips

*   **Background Indexing**: The first time you open a kernel file, `clangd` will begin indexing the entire tree (using the `.cache/clangd` directory). This may take some time depending on your CPU, but once finished, symbol lookups are nearly instantaneous.
*   **Macro Expansion**: Since the kernel relies heavily on macros (like `per_cpu` variables in ASI), use the `K` (Hover) command to see how they expand.
*   **Workspace Search**: Use `<leader>ws` and type a symbol name (e.g., `asi_stats`) to find its definition and usage across all architectures and subsystems documented in your `compile_commands.json`.
