-- termkit 이 nvim --headless 로 부르는 도우미. 사람이 직접 쓰는 파일이 아니다.
--
--   TERMKIT_MODE=install : config/ensure.lua 의 Mason 패키지와 treesitter 파서 중 빠진 것을 설치하고 끝날 때까지 기다린다
--   TERMKIT_MODE=status  : 설치 상태와 플러그인 오류만 읽어서 출력한다 (아무것도 설치하지 않는다)
--
-- 출력은 한 줄에 하나, "TERMKIT <종류> <이름> <상태> [설명]" 형식. bin/termkit 이 읽는다.
-- 끝나면 직접 종료한다 (실패가 있으면 종료 코드 1).

local mode = vim.env.TERMKIT_MODE or "status"
local failed = false

local function out(...)
  io.stdout:write("TERMKIT " .. table.concat({ ... }, " ") .. "\n")
  io.stdout:flush()
end

local function finish()
  -- 끝날 때 플러그인(세션 저장 등)이 데이터 폴더에 쓰지 않게 종료 autocmd 를 지운다
  pcall(vim.api.nvim_clear_autocmds, { event = { "VimLeavePre", "VimLeave", "ExitPre" } })
  vim.cmd((failed and "cquit 1") or "qall!")
end

local ok_ensure, ensure = pcall(require, "config.ensure")
if not ok_ensure then
  out("error", "config.ensure", "missing", "nvim/lua/config/ensure.lua 를 읽지 못함")
  failed = true
  return finish()
end

-- ---------------------------------------------------------------------------
-- Mason 패키지 이름 목록 (lspconfig 이름은 Mason 패키지 이름으로 바꾼다)
-- ---------------------------------------------------------------------------
local function mason_names()
  local names, seen = {}, {}
  local map = {}
  local ok_mlsp, mlsp = pcall(require, "mason-lspconfig")
  if ok_mlsp and mlsp.get_mappings then
    local ok_map, m = pcall(mlsp.get_mappings)
    if ok_map and m then
      map = m.lspconfig_to_package or m.lspconfig_to_mason or {}
    end
  end
  local function add(n)
    if n and not seen[n] then
      seen[n] = true
      names[#names + 1] = n
    end
  end
  for _, s in ipairs(ensure.lsp or {}) do
    add(map[s] or s)
  end
  for _, t in ipairs(ensure.tools or {}) do
    add(type(t) == "table" and t[1] or t)
  end
  return names
end

-- 이 플랫폼에서 받을 파일이 zip 계열이면 unzip 이 필요하다
local function needs_unzip(pkg)
  local src = pkg and pkg.spec and pkg.spec.source or {}
  local assets = src.asset
  if type(assets) ~= "table" then
    return false
  end
  if assets.file then
    assets = { assets }
  end
  local ok_pf, platform = pcall(require, "mason-core.platform")
  local function on_this_platform(target)
    if not ok_pf or target == nil then
      return true
    end
    if type(target) == "string" then
      target = { target }
    end
    for _, t in ipairs(target) do
      if platform.is[t] then
        return true
      end
    end
    return false
  end
  for _, a in ipairs(assets) do
    if type(a) == "table" and on_this_platform(a.target) then
      local f = tostring(a.file or ""):gsub(":.*$", "")
      if f:match("%.zip$") or f:match("%.vsix$") or f:match("%.nupkg$") then
        return true
      end
    end
  end
  return false
end

local function source_kind(pkg)
  local id = pkg and pkg.spec and pkg.spec.source and pkg.spec.source.id or ""
  return (id:match("^pkg:(%w+)/") or "other")
end

-- ---------------------------------------------------------------------------
-- 플러그인 오류: :checkhealth lazy 의 ERROR 줄 수
-- ---------------------------------------------------------------------------
local function lazy_health_errors()
  local ok = pcall(vim.cmd, "silent checkhealth lazy")
  if not ok then
    return -1, {}
  end
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local errs = {}
  for _, l in ipairs(lines) do
    if l:match("ERROR") then
      errs[#errs + 1] = vim.trim(l)
    end
  end
  return #errs, errs
end

local function plugin_load_errors()
  local errs = {}
  local ok_cfg, cfg = pcall(require, "lazy.core.config")
  if not ok_cfg then
    return { "lazy.nvim 를 불러오지 못함" }
  end
  for name, p in pairs(cfg.plugins or {}) do
    if p._ and p._.has_errors then
      errs[#errs + 1] = name
    end
  end
  return errs
end

-- ---------------------------------------------------------------------------
-- status
-- ---------------------------------------------------------------------------
local function status()
  local ok_reg, registry = pcall(require, "mason-registry")
  for _, name in ipairs(mason_names()) do
    if not ok_reg then
      out("mason", name, "unknown", "mason-registry 없음")
    else
      local kind = "other"
      local ok_pkg, pkg = pcall(registry.get_package, name)
      if ok_pkg then
        kind = source_kind(pkg) .. (needs_unzip(pkg) and " zip" or "")
      end
      local installed = registry.is_installed(name)
      out("mason", name, installed and "ok" or "missing", kind)
    end
  end

  local ok_ts, ts = pcall(require, "nvim-treesitter")
  local have = {}
  if ok_ts then
    for _, l in ipairs(ts.get_installed() or {}) do
      have[l] = true
    end
  end
  for _, lang in ipairs(ensure.treesitter or {}) do
    out("parser", lang, have[lang] and "ok" or "missing")
  end

  for _, name in ipairs(plugin_load_errors()) do
    out("plugin", name, "error")
  end
  local n, errs = lazy_health_errors()
  out("health", "lazy", tostring(n))
  for _, e in ipairs(errs) do
    out("health-line", "lazy", "error", (e:gsub("%s+", " ")))
  end
  finish()
end

-- ---------------------------------------------------------------------------
-- install
-- ---------------------------------------------------------------------------
local function has_python_venv()
  if vim.fn.executable("python3") ~= 1 then
    return false
  end
  vim.fn.system({ "python3", "-c", "import venv, ensurepip" })
  return vim.v.shell_error == 0
end

local function install_mason()
  local ok_reg, registry = pcall(require, "mason-registry")
  if not ok_reg then
    out("mason", "-", "failed", "mason.nvim 이 로드되지 않음")
    failed = true
    return
  end

  local refreshed = false
  registry.refresh(function()
    refreshed = true
  end)
  vim.wait(180000, function()
    return refreshed
  end, 200)

  local python_ok = has_python_venv()
  local unzip_ok = vim.fn.executable("unzip") == 1
  local pending = 0
  for _, name in ipairs(mason_names()) do
    local ok_pkg, pkg = pcall(registry.get_package, name)
    if not ok_pkg then
      out("mason", name, "failed", "레지스트리에 없음")
      failed = true
    elseif pkg:is_installed() then
      out("mason", name, "ok")
    elseif source_kind(pkg) == "pypi" and not python_ok then
      out("mason", name, "skipped", "python3-venv 없음")
    elseif needs_unzip(pkg) and not unzip_ok then
      out("mason", name, "skipped", "unzip 없음")
    else
      pending = pending + 1
      local function done(success, err)
        pending = pending - 1
        if success then
          out("mason", name, "installed")
        else
          out("mason", name, "failed", (tostring(err or ""):gsub("%s+", " "):sub(1, 160)))
          failed = true
        end
      end
      if pkg:is_installing() then
        pkg:once("install:success", function()
          done(true)
        end)
        pkg:once("install:failed", function()
          done(false, "install failed")
        end)
      else
        local ok_inst, e = pcall(pkg.install, pkg, {}, function(success, err)
          vim.schedule(function()
            done(success, err)
          end)
        end)
        if not ok_inst then
          done(false, e)
        end
      end
    end
  end
  vim.wait(1800000, function()
    return pending <= 0
  end, 200)
end

local function install_parsers()
  local ok_ts, ts = pcall(require, "nvim-treesitter")
  if not ok_ts then
    out("parser", "-", "failed", "nvim-treesitter 가 로드되지 않음")
    failed = true
    return
  end
  local have = {}
  for _, l in ipairs(ts.get_installed() or {}) do
    have[l] = true
  end
  local missing = {}
  for _, lang in ipairs(ensure.treesitter or {}) do
    if not have[lang] then
      missing[#missing + 1] = lang
    end
  end
  if #missing == 0 then
    out("parser", "all", "ok")
    return
  end
  local cc = vim.env.CC or ""
  local has_cc = (cc ~= "" and vim.fn.executable(cc) == 1)
    or vim.fn.executable("cc") == 1
    or vim.fn.executable("gcc") == 1
    or vim.fn.executable("clang") == 1
  if vim.fn.executable("tree-sitter") ~= 1 or not has_cc then
    for _, lang in ipairs(missing) do
      out("parser", lang, "skipped", "tree-sitter CLI 또는 C 컴파일러 없음")
    end
    return
  end
  local ok_wait, err = pcall(function()
    ts.install(missing, { summary = false }):wait(1800000)
  end)
  local now = {}
  for _, l in ipairs(ts.get_installed() or {}) do
    now[l] = true
  end
  for _, lang in ipairs(missing) do
    if now[lang] then
      out("parser", lang, "installed")
    else
      out("parser", lang, "failed", ok_wait and "" or tostring(err):gsub("%s+", " "):sub(1, 160))
      failed = true
    end
  end
end

if mode == "install" then
  install_mason()
  install_parsers()
  finish()
else
  status()
end
