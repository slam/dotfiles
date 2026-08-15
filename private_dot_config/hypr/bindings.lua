-- MOD5 window management. Caps Lock produces MOD5 when held and Escape when
-- tapped; see input.lua and the interception-tools configuration.

o.bind("MOD5 + W", "Close window", hl.dsp.window.close())

local directions = {
  H = { code = "l", label = "left" },
  J = { code = "d", label = "down" },
  K = { code = "u", label = "up" },
  L = { code = "r", label = "right" },
}

for key, direction in pairs(directions) do
  o.bind("MOD5 + " .. key, "Move focus " .. direction.label, hl.dsp.focus({ direction = direction.code }))
  o.bind(
    "MOD5 + SHIFT + " .. key,
    "Swap window " .. direction.label,
    hl.dsp.window.swap({ direction = direction.code })
  )
end

o.bind("MOD5 + M", "Toggle fullscreen (monocle)", hl.dsp.window.fullscreen({ mode = "maximized" }))
o.bind("MOD5 + N", "Next workspace", hl.dsp.focus({ workspace = "+1" }))
o.bind("MOD5 + P", "Previous workspace", hl.dsp.focus({ workspace = "-1" }))
o.bind("MOD5 + O", "Former workspace", hl.dsp.focus({ workspace = "previous" }))

o.bind("MOD5 + TAB", "Move workspace to next monitor", hl.dsp.workspace.move({ monitor = "+1" }))
o.bind("MOD5 + SHIFT + TAB", "Move workspace to previous monitor", hl.dsp.workspace.move({ monitor = "-1" }))

for workspace = 1, 10 do
  local key = "code:" .. tostring(workspace + 9)
  o.bind("MOD5 + " .. key, "Switch to workspace " .. workspace, hl.dsp.focus({ workspace = tostring(workspace) }))
  o.bind(
    "MOD5 + SHIFT + " .. key,
    "Move window to workspace " .. workspace,
    hl.dsp.window.move({ workspace = tostring(workspace) })
  )
end

o.bind("MOD5 + code:20", "Expand window left", hl.dsp.window.resize({ x = -100, y = 0, relative = true }))
o.bind("MOD5 + code:21", "Shrink window left", hl.dsp.window.resize({ x = 100, y = 0, relative = true }))
o.bind(
  "MOD5 + SHIFT + code:20",
  "Shrink window up",
  hl.dsp.window.resize({ x = 0, y = -100, relative = true })
)
o.bind(
  "MOD5 + SHIFT + code:21",
  "Expand window down",
  hl.dsp.window.resize({ x = 0, y = 100, relative = true })
)

o.bind(
  "MOD5 + RETURN",
  "Terminal",
  'uwsm-app -- xdg-terminal-exec --dir="$(omarchy-cmd-terminal-cwd)"'
)
