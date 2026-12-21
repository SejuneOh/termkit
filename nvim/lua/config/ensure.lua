-- 설치·고정할 목록을 한곳에 둔다.
-- nvim 설정(mason.lua, treesitter.lua)과 termkit 명령(update·doctor, lib/nvim-sync.lua)이 함께 읽는다.
-- 항목을 더하거나 빼면 `termkit update` 가 맞춘다.
return {
  -- mason-lspconfig 이 받을 LSP (lspconfig 이름)
  lsp = {
    "lua_ls", -- Lua
    "ts_ls", -- TypeScript / JavaScript
    "pyright", -- Python
    "html",
    "cssls",
    "jsonls",
    "yamlls", -- YAML (k8s, GitHub Actions, docker-compose)
    "bashls", -- Bash / Shell
    "dockerls", -- Dockerfile
    "marksman", -- Markdown
    "taplo", -- TOML
  },

  -- mason-tool-installer 가 받을 도구 (Mason 패키지 이름)
  tools = {
    -- formatters
    "stylua", -- Lua
    "prettier", -- JS / TS / HTML / CSS / JSON / MD
    "black", -- Python
    "isort", -- Python
    -- linters
    "eslint_d", -- JS / TS
    "pylint", -- Python
    -- C# (roslyn.nvim 용)
    "roslyn",
    "netcoredbg",
  },

  -- nvim-treesitter(main) 가 빌드할 파서
  treesitter = {
    "lua",
    "vim",
    "vimdoc",
    "javascript",
    "typescript",
    "tsx",
    "html",
    "css",
    "json",
    "yaml",
    "markdown",
    "markdown_inline",
    "bash",
    "python",
    "go",
    "rust",
    "c_sharp",
    "sql",
  },
}
