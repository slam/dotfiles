# Omarchy update audit

Use this checklist after `omarchy update` when Omarchy may have refreshed or migrated files that are also managed by chezmoi.

## Goal

Keep Omarchy-owned files close to the current Omarchy defaults, and keep only deliberate personal overrides in chezmoi. Avoid letting stale chezmoi sources roll back Omarchy migrations on the next `chezmoi apply`.

## Audit only managed overlaps

Do not diff every Omarchy config. Focus on files that are both:

1. managed by chezmoi under `~/.config`, and
2. present in Omarchy defaults under `~/.local/share/omarchy/config`.

List those overlaps on Omarchy:

```bash
for target in $(chezmoi managed --path-style absolute | grep "^$HOME/.config/"); do
  [ -f "$target" ] || continue
  rel=${target#"$HOME/.config/"}
  default="$HOME/.local/share/omarchy/config/$rel"
  [ -f "$default" ] && echo "$rel"
done | sort
```

For each overlap, review one file at a time:

```bash
rel=hypr/input.conf
live="$HOME/.config/$rel"
default="$HOME/.local/share/omarchy/config/$rel"
source="$(chezmoi source-path "$live")"

cmp -s "$live" "$default" && echo "live matches Omarchy default"
cmp -s "$source" "$live" && echo "chezmoi source matches live"

diff -u --label "omarchy/default/$rel" --label "live/$rel" "$default" "$live" || true
diff -u --label "live/$rel" --label "chezmoi/source/$rel" "$live" "$source" || true
```

For templates, `chezmoi source-path` may return a `.tmpl` file. Compare the rendered live file against the Omarchy default first, then inspect the template manually.

## Decision rules

For each file, choose exactly one owner pattern:

1. **Omarchy owns it**
   - Use when there is no active personal override.
   - If currently managed, run:
     ```bash
     chezmoi forget --force ~/.config/<rel>
     ```
   - Leave the live file in place; future Omarchy updates can modify it.

2. **Chezmoi owns a minimal overlay**
   - Use when only a few personal settings are needed.
   - Start from the current Omarchy default in the chezmoi source, reapply only the personal changes, then:
     ```bash
     chezmoi apply --force ~/.config/<rel>
     ```
   - Validate the owning component after applying.

3. **Chezmoi owns the whole file**
   - Use only when the file is intentionally custom and cannot be a small overlay.
   - Pull any useful live Omarchy migration into chezmoi with:
     ```bash
     chezmoi add ~/.config/<rel>
     ```
   - Record why whole-file ownership is necessary.

## Current ownership decisions

As of the May 2026 audit:

- `hypr/autostart.conf` — chezmoi owns a small override for `keyd-application-mapper` autostart.
- `hypr/bindings.conf` — chezmoi owns current Omarchy default plus `source = ~/.config/hypr/bindings-custom.conf`.
- `hypr/bindings-custom.conf` — personal file, not an Omarchy default.
- `hypr/input.conf` — chezmoi owns current Omarchy default plus MOD5/Caps, natural scroll, drag lock, and Chrome/Chromium touchpad scroll override.
- `waybar/config.jsonc` — chezmoi owns current Omarchy default plus persistent workspaces 1–10.
- `ghostty/config` — Omarchy owns it; unmanaged in chezmoi.
- `hypr/monitors.conf` — Omarchy owns it; unmanaged in chezmoi while the default laptop display scale is sufficient.

## Validation

After Hyprland config changes:

```bash
hyprctl reload
hyprctl configerrors
```

After Waybar config changes:

```bash
omarchy restart waybar
```

For any reset or risky edit, make a timestamped backup of the live file first:

```bash
cp ~/.config/<rel> ~/.config/<rel>.bak.$(date +%s)
```

Do not run broad resets such as `omarchy refresh hyprland` without explicit confirmation; prefer one-file audits and targeted changes.
