return {
  "williamboman/mason.nvim",
  dependencies = {
    "williamboman/mason-lspconfig.nvim",
    "WhoIsSethDaniel/mason-tool-installer.nvim",
  },
  config = function()
    local mason = require("mason")
    local mason_lspconfig = require("mason-lspconfig")
    local mason_tool_installer = require("mason-tool-installer")
    local ensure = require("config.ensure") -- 목록은 config/ensure.lua 한곳에

    mason.setup({
      -- roslyn LSP는 커스텀 레지스트리에 있어 추가 필요
      registries = {
        "github:mason-org/mason-registry",
        "github:Crashdummyy/mason-registry",
      },
      ui = {
        icons = {
          package_installed = "✓",
          package_pending = "➜",
          package_uninstalled = "✗",
        },
      },
    })

    -- termkit 이 headless 로 점검할 때(TERMKIT_NO_AUTO_INSTALL)는 설치를 시작하지 않는다
    local no_auto = vim.env.TERMKIT_NO_AUTO_INSTALL ~= nil
    mason_lspconfig.setup({
      ensure_installed = no_auto and {} or ensure.lsp,
      automatic_installation = not no_auto,
      automatic_enable = false, -- vim.lsp.enable()로 명시한 서버만 시작 (omnisharp 등 자동 enable 방지)
    })

    mason_tool_installer.setup({
      ensure_installed = ensure.tools,
      -- termkit 이 headless 로 점검할 때(TERMKIT_NO_AUTO_INSTALL)는 설치를 시작하지 않는다
      run_on_start = not vim.env.TERMKIT_NO_AUTO_INSTALL,
    })
  end,
}
