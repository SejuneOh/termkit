-- zellij EditScrollback 전용 읽기 화면 (bin/termkit-scrollback 이 nvim --clean 으로 부른다)
-- 플러그인 없이 뜨므로 평소 설정 중 옵션·색만 가져온다
local config = vim.fn.stdpath("config") .. "/lua/"

-- 검색·클립보드 등 평소 옵션
pcall(dofile, config .. "config/options.lua")

-- 평소 테마. onedark 가 아직 설치되지 않았으면 nvim 기본 색으로 뜬다
vim.opt.rtp:prepend(vim.fn.stdpath("data") .. "/lazy/onedark.nvim")
pcall(function()
  dofile(config .. "plugins/onedark.lua").config()
end)

-- 줄 끝 공백과 맨 끝 빈 줄 제거
local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
for i, line in ipairs(lines) do
  lines[i] = line:gsub("%s+$", "")
end
while #lines > 1 and lines[#lines] == "" do
  lines[#lines] = nil
end
vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
vim.bo.modified = false
vim.bo.undofile = false

local o = vim.opt_local
o.number = false
o.relativenumber = false
o.signcolumn = "no"
o.wrap = true
o.linebreak = true
o.breakindent = true
o.foldmethod = "manual"
vim.opt.laststatus = 0
vim.opt.showtabline = 0
vim.opt.ruler = false
vim.opt.showmode = true -- 상태줄이 없으므로 VISUAL 표시는 맨 아래 줄에

vim.cmd("normal! G")

local function map(lhs, rhs)
  vim.keymap.set("n", lhs, rhs, { buffer = true, nowait = true, silent = true })
end
map("<C-a>", "ggVG")
-- 저장을 묻지 않고 닫기
map("q", "<cmd>qa!<cr>")
map("<Esc>", "<cmd>qa!<cr>")
