local wezterm = require("wezterm")
local config = wezterm.config_builder()

config.automatically_reload_config = true
config.font = wezterm.font("FiraCode Nerd Font")
config.font_size = 12.0
config.use_ime = true
-- Windows 環境でのみ PowerShell を既定シェルにする（NixOS/Linux ではログインシェルを使用）
if wezterm.target_triple:find("windows") then
  config.default_prog = { "pwsh", "-nologo" }
end
config.window_background_opacity = 0.75
config.macos_window_background_blur = 20

----------------------------------------------------
-- Tab
----------------------------------------------------
-- タイトルバーを非表示
config.window_decorations = "RESIZE"
-- タブバーの表示
config.show_tabs_in_tab_bar = true
-- タブが一つの時は非表示
-- config.hide_tab_bar_if_only_one_tab = true
-- falseにするとタブバーの透過が効かなくなる
-- config.use_fancy_tab_bar = false

-- タブバーの透過
config.window_frame = {
  inactive_titlebar_bg = "none",
  active_titlebar_bg = "none",
}

-- タブバーを背景色に合わせる
config.window_background_gradient = {
  colors = { "#000000" },
}

-- タブの追加ボタンを非表示
config.show_new_tab_button_in_tab_bar = false
-- nightlyのみ使用可能
-- タブの閉じるボタンを非表示
-- config.show_close_tab_button_in_tabs = false

-- タブ同士の境界線を非表示
config.colors = {
  tab_bar = {
    inactive_tab_edge = "none",
  },
}

-- タブの形をカスタマイズ
-- タブの左側の装飾
local SOLID_LEFT_ARROW = wezterm.nerdfonts.ple_lower_right_triangle
-- タブの右側の装飾
local SOLID_RIGHT_ARROW = wezterm.nerdfonts.ple_upper_left_triangle

wezterm.on("format-tab-title", function(tab, tabs, panes, config, hover, max_width)
  local background = "#5c6d74"
  local foreground = "#FFFFFF"
  local edge_background = "none"
  if tab.is_active then
    background = "#ae8b2d"
    foreground = "#FFFFFF"
  end
  local edge_foreground = background
  local title = "   " .. wezterm.truncate_right(tab.active_pane.title, max_width - 1) .. "   "
  return {
    { Background = { Color = edge_background } },
    { Foreground = { Color = edge_foreground } },
    { Text = SOLID_LEFT_ARROW },
    { Background = { Color = background } },
    { Foreground = { Color = foreground } },
    { Text = title },
    { Background = { Color = edge_background } },
    { Foreground = { Color = edge_foreground } },
    { Text = SOLID_RIGHT_ARROW },
  }
end)

----------------------------------------------------
-- keybinds
----------------------------------------------------
-- 不透明度を動的に調整するヘルパー（0.20 〜 1.00 の範囲で増減）
local function adjust_opacity(window, delta)
  local overrides = window:get_config_overrides() or {}
  local current = overrides.window_background_opacity
    or window:effective_config().window_background_opacity
    or 0.75
  local next_opacity = math.max(0.2, math.min(1.0, math.floor((current + delta) * 100 + 0.5) / 100))
  overrides.window_background_opacity = next_opacity
  window:set_config_overrides(overrides)
end

config.keys = {
  {
    key = "UpArrow",
    mods = "ALT|SHIFT",
    action = wezterm.action_callback(function(window)
      adjust_opacity(window, 0.05)
    end),
  },
  {
    key = "DownArrow",
    mods = "ALT|SHIFT",
    action = wezterm.action_callback(function(window)
      adjust_opacity(window, -0.05)
    end),
  },
}

-- config.disable_default_key_bindings = true
-- config.keys = require("keybinds").keys
-- config.key_tables = require("keybinds").key_tables
-- config.leader = { key = "q", mods = "CTRL", timeout_milliseconds = 2000 }

return config
