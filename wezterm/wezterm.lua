local wezterm = require 'wezterm'
local config = wezterm.config_builder()
local target = wezterm.target_triple

config.color_scheme = 'Bamboo Multiplex'
config.font = wezterm.font 'JetBrainsMono Nerd Font'
config.font_size = 12
config.initial_cols = 120
config.initial_rows = 32
config.window_padding = { left = 8, right = 8, top = 8, bottom = 8 }
config.hide_tab_bar_if_only_one_tab = true
config.window_background_opacity = 0.85

if target:find 'windows' then
  config.win32_system_backdrop = 'Acrylic'
  for _, d in ipairs(wezterm.default_wsl_domains()) do
    if d.name:find('^WSL:Ubuntu') then
      config.default_domain = d.name
      break
    end
  end
elseif target:find 'darwin' then
  config.macos_window_background_blur = 20
end

if target:find 'linux' then
  config.default_prog = { '/usr/bin/zsh', '-l' }
  config.window_decorations = 'RESIZE'
  config.enable_wayland = true
end

config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true
config.show_new_tab_button_in_tab_bar = false

return config
