-- WezTerm configuration file

local wezterm = require 'wezterm'
local config = wezterm.config_builder()
config.enable_wayland = false

config.initial_cols = 100
config.initial_rows = 45

-- or, changing the font size and color scheme.
config.font = wezterm.font_with_fallback {
    'OpenMono Nerd',
    'GeistMono Nerd Font',
    'Berkeley Mono',
    'JetBrainsMono NF',
    'FiraCode Nerd Font',
    'Hack Nerd Font Mono'
}

config.font_size = 11
config.color_scheme = 'Dracula (Official)'

local act = wezterm.action
local is_macos = wezterm.target_triple:find('darwin') ~= nil
local open_link_mod = is_macos and 'SUPER' or 'CTRL'

config.mouse_bindings = {
  -- Disable default single-click opening links and make it select text instead
  {
    event = { Up = { streak = 1, button = 'Left' } },
    mods = 'NONE',
    action = act.CompleteSelection 'ClipboardAndPrimarySelection',
  },
  -- Open link on Cmd+Click (macOS) or Ctrl+Click (Linux) to match Ghostty
  {
    event = { Up = { streak = 1, button = 'Left' } },
    mods = open_link_mod,
    action = act.OpenLinkAtMouseCursor,
  },
  -- Prevent terminal apps from receiving the modifier-click downstroke
  {
    event = { Down = { streak = 1, button = 'Left' } },
    mods = open_link_mod,
    action = act.Nop,
  },
}

config.keys = {
  -- QuickSelect URLs with Ctrl+Shift+Y (lowercase tag copies, uppercase copies & pastes)
  {
    key = 'Y',
    mods = 'CTRL|SHIFT',
    action = act.QuickSelectArgs {
      label = 'copy url',
      patterns = {
        [=[https?://[^\s"'`<>()\[\]{}]*[^\s"'`<>()\[\]{}.,;:!?]]=],
      },
    },
  },
}

-- Load custom.lua (if present). Example of custom.lua:
--
-- return function(config)
--   config.font_size = 16
-- end

local custom_path = wezterm.config_dir .. "/custom.lua"
local file = io.open(custom_path, "r")

if file then
  file:close()

  wezterm.log_info("Loading " .. custom_path)
  local custom = dofile(custom_path)

  if type(custom) == "function" then
    custom(config)
  end
end

return config
