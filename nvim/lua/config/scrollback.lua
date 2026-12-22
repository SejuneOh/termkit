-- zellij EditScrollback 전용 화면 (bin/termkit-scrollback 이 불러온다)
-- 코드 편집용 장식을 끄고 읽기·복사하기 좋게 바꾼다
local function apply()
  -- lualine.hide 는 laststatus 를 되돌리므로 옵션보다 먼저 부른다
  pcall(function() require("lualine").hide({ place = { "statusline", "tabline", "winbar" } }) end)
  local o = vim.opt_local
  o.number = false
  o.relativenumber = false
  o.signcolumn = "no"
  o.foldcolumn = "0"
  o.cursorline = true
  o.wrap = true
  o.linebreak = true
  o.breakindent = true
  o.list = false
  o.spell = false
  o.colorcolumn = ""
  vim.opt.showtabline = 0
  vim.opt.laststatus = 0
  vim.opt.ruler = false
  vim.bo.filetype = ""

  pcall(function() require("ibl").setup_buffer(0, { enabled = false }) end)
  pcall(function() require("illuminate").pause_buf() end)
  pcall(vim.cmd, "TSContextDisable")
  pcall(function() vim.diagnostic.enable(false, { bufnr = 0 }) end)
end

-- 줄 끝 공백과 맨 끝 빈 줄을 지운 뒤 마지막 줄로 이동
local view = vim.fn.winsaveview()
vim.cmd([[silent! keeppatterns %s/\s\+$//e]])
vim.cmd([[silent! keeppatterns %s/\_s*\%$//e]])
vim.fn.winrestview(view)
vim.bo.modified = false
vim.cmd("normal! G")

apply()
-- VeryLazy 로 늦게 뜨는 플러그인이 옵션을 되돌리지 않게 한 번 더 적용
vim.api.nvim_create_autocmd("User", { pattern = "VeryLazy", once = true, callback = apply })
vim.defer_fn(apply, 150)

-- q / Esc 로 바로 닫기 (저장 묻지 않음)
for _, key in ipairs({ "q", "<Esc>" }) do
  vim.keymap.set("n", key, "<cmd>qa!<cr>", { buffer = true, nowait = true, silent = true })
end
