# Omarchy update audit

Use this checklist after `omarchy update` when packaged Quattro defaults or
configuration APIs may have changed.

## Goal

Let Omarchy own its packaged defaults and stock user entrypoints. Keep only
deliberate personal Lua overrides, hooks, plugins, themes, and templates in
chezmoi. Never copy stale pre-update defaults back over a migrated config.

## Audit managed overlaps

Quattro's canonical fresh-install files live under `/usr/share/omarchy/config`.
List managed files that also have a packaged counterpart:

```bash
for target in $(chezmoi managed --path-style absolute | rg "^$HOME/.config/"); do
  [ -f "$target" ] || continue
  rel=${target#"$HOME/.config/"}
  default="/usr/share/omarchy/config/$rel"
  [ -f "$default" ] && echo "$rel"
done | sort
```

Review one file at a time:

```bash
rel=hypr/input.lua
live="$HOME/.config/$rel"
default="/usr/share/omarchy/config/$rel"
source="$(chezmoi source-path "$live")"

diff -u --label "omarchy/default/$rel" --label "live/$rel" "$default" "$live" || true
diff -u --label "live/$rel" --label "chezmoi/source/$rel" "$live" "$source" || true
```

For templates, compare the rendered live file with the packaged default, then
inspect the template manually.

## Ownership patterns

1. **Omarchy owns it**
   - Use this for stock entrypoints and files without active personal changes.
   - If currently managed, run `chezmoi forget --force ~/.config/<rel>`.

2. **Chezmoi owns a minimal user override**
   - Preferred for Quattro Hyprland files such as `bindings.lua` and `input.lua`.
   - Keep only personal calls to `hl.*` and `o.*`; do not copy packaged defaults.

3. **Chezmoi owns a user extension**
   - Hooks: `~/.config/omarchy/hooks/<event>.d/`
   - Shell plugins: `~/.config/omarchy/plugins/<id>/`
   - Theme overlays: `~/.config/omarchy/themes/<slug>/`
   - Cross-theme templates: `~/.config/omarchy/themed/*.tpl`

4. **Chezmoi owns a whole canonical file**
   - Use sparingly. `shell.json` has no deep merge, so managing it means owning
     the complete current file and reviewing it after shell schema changes.

## Current ownership decisions

As of the August 2026 Quattro migration:

- `hypr/bindings.lua` — chezmoi owns only the personal MOD5 bindings.
- `hypr/input.lua` — chezmoi owns MOD5/Caps, natural scrolling, three-finger
  drag, timed drag lock, and the Chromium touchpad scroll override.
- `omarchy/hooks/post-boot.d/darkman` — chezmoi restarts Darkman after the
  desktop environment has been imported into the user systemd manager.
- `darkman/config.yaml` and `~/.local/share/darkman/omarchy-theme` — chezmoi
  owns sunrise/sunset theme selection.
- `omarchy/shell.json` and the stock workspace widget — Omarchy owns them; the
  standard five persistent workspaces are sufficient.
- `hypr/autostart.lua`, `hypr/monitors.lua`, and terminal configs — Omarchy owns
  them unless a future personal override is required.
- Legacy Hyprland `.conf`, Waybar, and keyd application-mapper files are not
  managed.

## Validation

After Hyprland Lua changes:

```bash
hyprctl reload
hyprctl configerrors
```

Shell JSON and user plugin changes hot-reload; if necessary run:

```bash
omarchy restart shell
```

For risky live edits, make a timestamped backup first. Do not run broad resets
such as `omarchy refresh hyprland` without explicit confirmation.
