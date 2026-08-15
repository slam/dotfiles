-- Holding Caps Lock is emitted by interception-tools as Caps Lock, then XKB
-- exposes it to Hyprland as MOD5. Tapping Caps Lock remains Escape.
hl.config({
  input = {
    kb_options = "lv3:caps_switch",

    touchpad = {
      natural_scroll = true,
      drag_3fg = 1,
      drag_lock = 1,
    },
  },
})

-- Keep Chromium touchpad scrolling slower than the global scroll factor.
o.window("(chromium|google-chrome)", { scroll_touchpad = 0.3 })
