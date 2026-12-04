local super = "SUPER"

local function app(command)
  return hl.dsp.exec_cmd("uwsm app -- " .. command)
end

local function shell(call)
  return hl.dsp.exec_cmd("qs -c phos ipc call " .. call)
end

hl.bind(super .. " + Return", app("kitty"), { desc = "Terminal" })
hl.bind(super .. " + B", app("google-chrome-stable"), { desc = "Browser" })
hl.bind(super .. " + E", app("org.gnome.Nautilus.desktop"), { desc = "Files" })
hl.bind(super .. " + SHIFT + E", app("kitty yazi"), { desc = "Files in the terminal" })
hl.bind(super .. " + A", app("t3code.desktop"), { desc = "T3 Code" })
hl.bind(super .. " + C", app("code.desktop"), { desc = "VS Code" })

hl.bind(super .. " + SPACE", shell("shell toggle launcher"), { desc = "Launcher" })
hl.bind(super .. " + R", shell("shell toggle launcher"), { desc = "Launcher" })
hl.bind(super .. " + V", shell("shell toggle clipboard"), { desc = "Clipboard history" })
hl.bind(super .. " + T", shell("shell toggle style"), { desc = "Themes and wallpapers" })
hl.bind(super .. " + N", shell("shell toggle calendar"), { desc = "Calendar and notifications" })
hl.bind(super .. " + S", shell("shell toggle settings"), { desc = "Quick settings" })
hl.bind(super .. " + M", shell("shell toggle media"), { desc = "Media" })
hl.bind(super .. " + ESCAPE", shell("shell toggle session"), { desc = "Power menu" })
hl.bind(super .. " + L", hl.dsp.exec_cmd("loginctl lock-session"), { desc = "Lock" })

hl.bind("PRINT", hl.dsp.exec_cmd("screenshot region"), { desc = "Screenshot of a region" })
hl.bind(super .. " + SHIFT + S", hl.dsp.exec_cmd("screenshot region"), { desc = "Screenshot of a region" })
hl.bind("SHIFT + PRINT", hl.dsp.exec_cmd("screenshot screen"), { desc = "Screenshot of the screen" })
hl.bind(super .. " + SHIFT + A", hl.dsp.exec_cmd("screenshot annotate"), { desc = "Annotate a region" })
hl.bind(super .. " + SHIFT + C", hl.dsp.exec_cmd("hyprpicker --autocopy"), { desc = "Pick a colour" })

hl.bind(super .. " + Q", hl.dsp.window.close(), { desc = "Close window" })
hl.bind(super .. " + F", hl.dsp.window.fullscreen(), { desc = "Fullscreen" })
hl.bind(super .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }), { desc = "Float" })
hl.bind(super .. " + P", hl.dsp.window.pin(), { desc = "Pin" })
hl.bind("ALT + TAB", hl.dsp.window.cycle_next(), { desc = "Next window" })
hl.bind(super .. " + TAB", hl.dsp.focus({ workspace = "previous" }), { desc = "Previous workspace" })

hl.bind(super .. " + backslash", function()
  local layout = hl.get_config("general.layout")
  hl.config({ general = { layout = layout == "scrolling" and "dwindle" or "scrolling" } })
  hl.notification.create({ text = "Layout: " .. (layout == "scrolling" and "tiles" or "scrolling columns"), timeout = 1500 })
end, { desc = "Switch between tiles and scrolling columns" })

for _, direction in ipairs({ "left", "right", "up", "down" }) do
  hl.bind(super .. " + " .. direction, hl.dsp.focus({ direction = direction }))
  hl.bind(super .. " + SHIFT + " .. direction, hl.dsp.window.move({ direction = direction }))
end

local resize = { left = { -40, 0 }, right = { 40, 0 }, up = { 0, -40 }, down = { 0, 40 } }
for key, delta in pairs(resize) do
  hl.bind(super .. " + CTRL + " .. key, hl.dsp.window.resize({ x = delta[1], y = delta[2], relative = true }), { repeating = true })
end

for workspace = 1, 10 do
  local key = workspace % 10
  hl.bind(super .. " + " .. key, hl.dsp.focus({ workspace = workspace }))
  hl.bind(super .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace }))
end
hl.bind(super .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(super .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

hl.bind(super .. " + grave", hl.dsp.workspace.toggle_special("terminal"), { desc = "Drop-down terminal" })
hl.bind(super .. " + SHIFT + grave", hl.dsp.window.move({ workspace = "special:terminal" }))

hl.bind(super .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(super .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl --class=backlight --quiet --exponent=2 set 5%+ && qs -c phos ipc call brightness refresh"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl --class=backlight --quiet --exponent=2 --min-value=1 set 5%- && qs -c phos ipc call brightness refresh"), { locked = true, repeating = true })
hl.bind("XF86AudioPlay", shell("media toggle"), { locked = true })
hl.bind("XF86AudioPause", shell("media toggle"), { locked = true })
hl.bind("XF86AudioNext", shell("media next"), { locked = true })
hl.bind("XF86AudioPrev", shell("media previous"), { locked = true })
