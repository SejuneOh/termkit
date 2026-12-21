local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- Plugins
local workspace_switcher = wezterm.plugin.require("https://github.com/MLFlexer/smart_workspace_switcher.wezterm")
local tabline = wezterm.plugin.require("https://github.com/michaelbrusegard/tabline.wez")

-- Font
config.font = wezterm.font_with_fallback({
  "OpenMono Nerd",
  "D2CodingLigature Nerd Font",
  "D2Coding",
  "Consolas",
})
config.font_size = 10.0

-- Color Theme
config.color_scheme = "Github Dark (Gogh)"

-- Background Opacity
config.window_background_opacity = 0.92

-- Default to WSL
config.default_domain = "WSL:Ubuntu"

-- Tab Bar
config.use_fancy_tab_bar = false

-- Window Padding
config.window_padding = {
  left = 0,
  right = 0,
  top = 0,
  bottom = 0,
}

-- Tabline
tabline.setup({
  options = {
    theme = "Github Dark (Gogh)",
  },
})

-- Smart Workspace Switcher
workspace_switcher.apply_to_config(config)

-- Keybindings
config.keys = {
  -- Workspace switcher (Alt+s)
  {
    key = "s",
    mods = "ALT",
    action = workspace_switcher.switch_workspace(),
  },
  -- Previous workspace (Alt+n)
  {
    key = "n",
    mods = "ALT",
    action = workspace_switcher.switch_to_prev_workspace(),
  },
  -- Copy (Ctrl+c): selection이 있으면 복사, 없으면 SIGINT 전달
  {
    key = "c",
    mods = "CTRL",
    action = wezterm.action_callback(function(window, pane)
      local sel = window:get_selection_text_for_pane(pane)
      if sel and sel ~= "" then
        window:perform_action(wezterm.action.CopyTo("ClipboardAndPrimarySelection"), pane)
        window:perform_action(wezterm.action.ClearSelection, pane)
      else
        window:perform_action(wezterm.action.SendString("\x03"), pane)
      end
    end),
  },
  -- Paste (Ctrl+v)
  {
    key = "v",
    mods = "CTRL",
    action = wezterm.action.PasteFrom("Clipboard"),
  },
  -- Split pane horizontally — 좌/우 (Ctrl+Shift+d)
  {
    key = "d",
    mods = "CTRL|SHIFT",
    action = wezterm.action.SplitHorizontal({ domain = "CurrentPaneDomain" }),
  },
  -- Split pane vertically — 상/하 (Ctrl+Shift+D)
  {
    key = "D",
    mods = "CTRL|SHIFT",
    action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }),
  },
  -- Close current pane (Ctrl+Shift+w)
  {
    key = "w",
    mods = "CTRL|SHIFT",
    action = wezterm.action.CloseCurrentPane({ confirm = true }),
  },
  -- Toggle pane zoom (Ctrl+Shift+z)
  {
    key = "z",
    mods = "CTRL|SHIFT",
    action = wezterm.action.TogglePaneZoomState,
  },
}

-- Smart Splits (Neovim integration)
-- nvim/lua/plugins/smart-splits.lua (v2.1.1-final 고정) 와 같은 키여야 WezTerm 창 ↔ nvim 분할 이동이 이어진다.
--   Alt+hjkl: 분할 이동, Alt+방향키: 분할 크기
-- 원격 플러그인(wezterm.plugin.require)은 버전을 고정할 수 없고 v3 에서 빠져서, v2 README 의 설정을 직접 적는다.
-- nvim 은 v2 에서 IS_NVIM 사용자 변수를 올려 주고, 그 창이면 키를 nvim 으로 넘긴다.
local function is_vim(pane)
  return pane:get_user_vars().IS_NVIM == "true"
end

local direction_keys = {
  h = "Left", j = "Down", k = "Up", l = "Right",
  LeftArrow = "Left", DownArrow = "Down", UpArrow = "Up", RightArrow = "Right",
}

local function split_nav(resize_or_move, key)
  return {
    key = key,
    mods = "META",
    action = wezterm.action_callback(function(win, pane)
      if is_vim(pane) then
        win:perform_action({ SendKey = { key = key, mods = "META" } }, pane)
      elseif resize_or_move == "resize" then
        win:perform_action({ AdjustPaneSize = { direction_keys[key], 3 } }, pane)
      else
        win:perform_action({ ActivatePaneDirection = direction_keys[key] }, pane)
      end
    end),
  }
end

for _, key in ipairs({ "h", "j", "k", "l" }) do
  table.insert(config.keys, split_nav("move", key))
end
for _, key in ipairs({ "LeftArrow", "DownArrow", "UpArrow", "RightArrow" }) do
  table.insert(config.keys, split_nav("resize", key))
end

return config
