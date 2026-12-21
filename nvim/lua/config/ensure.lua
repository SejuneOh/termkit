-- 설치·고정할 목록을 한곳에 둔다.
-- nvim 설정(mason.lua, treesitter.lua)과 termkit 명령(update·doctor, lib/nvim-sync.lua)이 함께 읽는다.
-- 항목을 더하거나 빼면 `termkit update` 가 맞춘다.
local is_mac = vim.fn.has("mac") == 1

local tools = {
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
}
-- netcoredbg: macOS 는 뺀다. Mason 은 osx-amd64 파일을 받으려 하는데 3.2.0 부터 osx-arm64 만 올라온다 (#68 CI).
-- Mason 레지스트리가 고쳐지면 조건을 없앤다.
if not is_mac then
  table.insert(tools, "netcoredbg")
end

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

  -- mason-tool-installer 가 받을 도구 (Mason 패키지 이름, 위 tools)
  tools = tools,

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
