-- CI 점검용: 설치가 끝난 nvim 을 headless 로 띄워 시작·플러그인 로드 중 오류가 없는지 본다.
-- test/ci/run.sh 가 부른다:
--   nvim --headless -c "luafile test/ci/nvim-check.lua" <파일들>
--
-- 하는 일: VeryLazy 이벤트를 직접 일으킨다 (headless 에는 UI 가 없어 UIEnter 가 오지 않으므로)
--   → 인자로 받은 파일을 하나씩 열어 filetype·treesitter·LSP 쪽 플러그인을 깨운다 → 잠시 기다린다
--   → :messages 와 vim.notify(ERROR 이상) 를 출력하고, 오류가 있으면 종료 코드 1.
-- stderr 는 run.sh 가 따로 모아 같은 기준으로 검사한다.

local errors = {}
local function add(msg)
  errors[#errors + 1] = msg
end

-- 플러그인이 vim.notify 를 바꿔 끼우기 전·후 모두 ERROR 알림을 잡도록 감싼다
local function wrap_notify()
  local orig = vim.notify
  if type(orig) ~= "function" then
    return
  end
  vim.notify = function(msg, level, opts)
    if level and level >= vim.log.levels.ERROR then
      add("notify: " .. tostring(msg))
    end
    return orig(msg, level, opts)
  end
end
wrap_notify()

local function step(name, fn)
  local ok, e = pcall(fn)
  if not ok then
    add(name .. ": " .. tostring(e))
  end
end

step("VeryLazy", function()
  vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy", modeline = false })
end)
wrap_notify()
vim.wait(2000, function()
  return false
end, 100)

local files = vim.fn.argv()
if type(files) == "string" then
  files = { files }
end
for _, f in ipairs(files) do
  step("edit " .. f, function()
    vim.cmd.edit(vim.fn.fnameescape(f))
  end)
  -- 파일마다 LSP 시작·treesitter 하이라이트가 돌 시간을 준다
  vim.wait(1500, function()
    return false
  end, 100)
end
vim.wait(3000, function()
  return false
end, 100)

local msgs = vim.api.nvim_exec2("messages", { output = true }).output or ""
for line in msgs:gmatch("[^\n]+") do
  -- E123: 형식의 Vim 오류, "Error executing ..." / "Error detected ..." 같은 Lua 오류,
  -- LSP 서버가 죽었을 때의 "Client <이름> quit with exit code ..." (정상 종료면 나오지 않는다)
  if line:match("E%d+:") or line:match("Error") or line:match("quit with exit code") then
    add("messages: " .. line)
  end
end
-- v:errmsg 는 silent! 로 숨긴 오류(플러그인의 "silent! unmap" 등)도 남아 실패로 보지 않고 참고로만 출력한다
local errmsg = vim.v.errmsg or ""

io.stdout:write("---- :messages ----\n" .. msgs .. "\n-------------------\n")
if errmsg ~= "" then
  io.stdout:write("(참고) v:errmsg: " .. errmsg .. "\n")
end
for _, e in ipairs(errors) do
  io.stdout:write("NVIM-CHECK-ERROR " .. e:gsub("\n", " ") .. "\n")
end
io.stdout:write(("NVIM-CHECK 오류 %d개\n"):format(#errors))
io.stdout:flush()

-- 종료 때 세션 저장 등이 돌지 않게 종료 autocmd 를 지운다
pcall(vim.api.nvim_clear_autocmds, { event = { "VimLeavePre", "VimLeave", "ExitPre" } })
vim.cmd((#errors > 0) and "cquit 1" or "qall!")
