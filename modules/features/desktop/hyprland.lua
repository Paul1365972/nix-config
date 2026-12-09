hl.config({
  general = {
    gaps_in = 4,
    gaps_out = 8,
    border_size = 2,
    resize_on_border = true,
  },
  decoration = {
    rounding = 14,
    rounding_power = 2.4,
    dim_special = 0.3,
    shadow = {
      range = 18,
      color = "rgba(00000055)",
      color_inactive = "rgba(00000028)",
    },
    blur = {
      passes = 3,
      xray = true,
      popups = true,
      popups_ignorealpha = 0.3,
    },
  },
  input = {
    kb_options = "compose:ralt,fkeys:basic_13-24",
    numlock_by_default = true,
    repeat_rate = 35,
    repeat_delay = 250,
    accel_profile = "flat",
    sensitivity = 0.3,
    touchpad = {
      natural_scroll = true,
      clickfinger_behavior = true,
      scroll_factor = 0.5,
    },
  },
  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    force_default_wallpaper = 0,
    focus_on_activate = true,
    key_press_enables_dpms = true,
    mouse_move_enables_dpms = true,
    middle_click_paste = false,
    allow_session_lock_restore = true,
  },
  dwindle = {
    preserve_split = true,
  },
  scrolling = {
    column_width = 0.6,
    fullscreen_on_one_column = false,
  },
  cursor = {
    hide_on_key_press = true,
  },
  binds = {
    allow_workspace_cycles = true,
  },
  render = {
    -- Switching a monitor into HDR for a fullscreen app forces a modeset that blanks it for seconds.
    cm_auto_hdr = 0,
  },
  ecosystem = {
    no_update_news = true,
    no_donation_nag = true,
  },
})

hl.device({ name = "pixa3854:00-093a:0274-touchpad", accel_profile = "adaptive", sensitivity = 0 })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

hl.curve("emphasized", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("standard", { type = "bezier", points = { { 0.2, 0 }, { 0, 1 } } })
hl.curve("exit", { type = "bezier", points = { { 0.3, 0 }, { 0.8, 0.15 } } })
hl.curve("bouncy", { type = "spring", mass = 1, stiffness = 260, damping = 22 })

hl.animation({ leaf = "global", enabled = true, speed = 6, bezier = "standard" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4, spring = "bouncy", style = "popin 90%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "exit", style = "popin 94%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4, spring = "bouncy" })
hl.animation({ leaf = "border", enabled = true, speed = 4, bezier = "standard" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "standard" })
hl.animation({ leaf = "layers", enabled = false })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3.5, bezier = "emphasized", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.5, bezier = "emphasized", style = "slidevert" })

hl.window_rule({
  name = "float dialogs",
  match = { class = "^(xdg-desktop-portal-gtk|org.gnome.Calculator|com.gabm.satty)$" },
  float = true,
  center = true,
})

hl.window_rule({
  name = "float file dialogs",
  match = { title = "^(Open File|Open Folder|Save As|Save File|Select a File|Choose Files|File Upload).*$" },
  float = true,
  center = true,
})

hl.window_rule({
  name = "picture in picture",
  match = { title = "^(Picture.in.[Pp]icture)$" },
  float = true,
  pin = true,
  keep_aspect_ratio = true,
  size = { "monitor_w * 0.3", "monitor_h * 0.3" },
  move = { "monitor_w * 0.69", "monitor_h * 0.66" },
})

hl.window_rule({
  name = "global window defaults",
  match = { class = ".*" },
  idle_inhibit = "fullscreen",
  suppress_event = "maximize",
})

hl.window_rule({
  name = "xwayland drag fix",
  match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
  no_focus = true,
})

hl.on("workspace.created", function(workspace)
  if workspace.name == "special:terminal" and workspace.is_empty then
    hl.exec_cmd("uwsm app -- kitty --class dropdown-terminal", { workspace = "special:terminal" })
  end
end)

hl.window_rule({
  name = "dropdown terminal",
  match = { class = "^dropdown-terminal$" },
  float = true,
  size = { "monitor_w * 0.7", "monitor_h * 0.6" },
  move = { "monitor_w * 0.15", "monitor_h * 0.06" },
})

hl.layer_rule({ name = "blur bar", match = { namespace = "^phos-bar$" }, blur = true, blur_popups = true, ignore_alpha = 0.3 })
hl.layer_rule({ name = "frost surfaces", match = { namespace = "^phos-((panel|overlay)-.+|polkit|menu)$" }, blur = true, ignore_alpha = 0.2 })
hl.layer_rule({ name = "shell animates itself", match = { namespace = "^phos-" }, no_anim = true })
hl.layer_rule({ name = "instant capture overlays", match = { namespace = "^(wayfreeze|selection)$" }, no_anim = true })
hl.layer_rule({ name = "frost notifications", match = { namespace = "^phos-(notifications|osd|recording)$" }, blur = true, ignore_alpha = 0.5 })

local keybinds = require("keybinds")

local function run(command) return hl.dsp.exec_cmd(command) end
local function app(command) return run("uwsm app -- " .. command) end
local function panel(name) return run("qs -c phos ipc call shell toggle " .. name) end
local function media(action) return run("qs -c phos ipc call media " .. action) end
local function brightness(direction) return run("qs -c phos ipc call brightness " .. direction) end

keybinds.bind("SUPER + Return", app("kitty"), { desc = "Apps: Terminal" })
keybinds.bind("SUPER + B", app("google-chrome-stable"), { desc = "Apps: Browser" })
keybinds.bind("SUPER + E", app("org.gnome.Nautilus.desktop"), { desc = "Apps: Files" })
keybinds.bind("SUPER + ALT + E", app("kitty yazi"), { desc = "Apps: Files in the terminal" })
keybinds.bind("SUPER + A", app("t3code.desktop"), { desc = "Apps: T3 Code" })
keybinds.bind("SUPER + C", app("code.desktop"), { desc = "Apps: VS Code" })

keybinds.bind("SUPER + SPACE", panel("launcher"), { desc = "Shell: Launcher" })
keybinds.bind("SUPER + R", panel("launcher"), { desc = "Shell: Launcher" })
keybinds.bind("SUPER + D", panel("bento"), { desc = "Shell: Bento hub" })
keybinds.bind("SUPER + O", panel("overview"), { desc = "Shell: Workspace overview" })
keybinds.bind("SUPER + SHIFT + D", panel("displays"), { desc = "Shell: Displays" })
keybinds.bind("SUPER + SHIFT + P", panel("displayMode"), { desc = "Shell: Display mode" })
keybinds.bind("XF86Display", panel("displayMode"), { desc = "Shell: Display mode" })
keybinds.bind("SUPER + period", run("qs -c phos ipc call launcher open :"), { desc = "Shell: Emoji picker" })
keybinds.bind("SUPER + SHIFT + E", run("qs -c phos ipc call shell edit widgets"), { desc = "Shell: Edit widgets" })
keybinds.bind("SUPER + W", panel("wallpapers"), { desc = "Shell: Wallpaper picker" })
keybinds.bind("SUPER + V", panel("clipboard"), { desc = "Shell: Clipboard history" })
keybinds.bind("SUPER + T", run("qs -c phos ipc call shell edit presets"), { desc = "Shell: Edit the look" })
keybinds.bind("SUPER + SHIFT + T", run("qs -c phos ipc call look next"), { desc = "Shell: Wear the next preset" })
keybinds.bind("SUPER + N", panel("calendar"), { desc = "Shell: Calendar and notifications" })
keybinds.bind("SUPER + S", panel("settings"), { desc = "Shell: Quick settings" })
keybinds.bind("SUPER + M", panel("media"), { desc = "Shell: Media" })
keybinds.bind("SUPER + ESCAPE", panel("session"), { desc = "Shell: Power menu" })
keybinds.bind("SUPER + L", run("loginctl lock-session"), { desc = "Shell: Lock" })
keybinds.bind("SUPER + slash", panel("shortcuts"), { desc = "Shell: Keyboard shortcuts" })
keybinds.bind("SUPER + F1", panel("shortcuts"), { desc = "Shell: Keyboard shortcuts" })
keybinds.bind("SUPER + SHIFT + slash", panel("keybinds"), { desc = "Shell: Edit keybinds" })

keybinds.bind("PRINT", run("screenshot region"), { desc = "Capture: Screenshot of a region" })
keybinds.bind("SUPER + SHIFT + S", run("screenshot region"), { desc = "Capture: Screenshot of a region" })
keybinds.bind("SHIFT + PRINT", run("screenshot screen"), { desc = "Capture: Screenshot of the screen" })
keybinds.bind("SUPER + SHIFT + A", run("screenshot annotate"), { desc = "Capture: Annotate a region" })
keybinds.bind("SUPER + SHIFT + C", run("hyprpicker --autocopy"), { desc = "Capture: Pick a colour" })
keybinds.bind("SUPER + SHIFT + X", run("recognize-text"), { desc = "Capture: Copy text from a region" })
keybinds.bind("SUPER + SHIFT + R", run("qs -c phos ipc call capture toggle region none"), { desc = "Capture: Record a region" })
keybinds.bind("SUPER + CTRL + R", run("qs -c phos ipc call capture toggle screen system"), { desc = "Capture: Record the screen with sound" })

keybinds.bind("SUPER + Q", hl.dsp.window.close(), { desc = "Windows: Close" })
keybinds.bind("ALT + F4", hl.dsp.window.close(), { desc = "Windows: Close" })
keybinds.bind("SUPER + F", hl.dsp.window.fullscreen(), { desc = "Windows: Fullscreen" })
keybinds.bind("SUPER + CTRL + F", hl.dsp.window.fullscreen({ mode = "maximized" }), { desc = "Windows: Maximize" })
keybinds.bind("SUPER + SHIFT + F", hl.dsp.window.float(), { desc = "Windows: Float" })
keybinds.bind("SUPER + P", hl.dsp.window.pin(), { desc = "Windows: Pin to every workspace" })
keybinds.bind("ALT + TAB", hl.dsp.window.cycle_next(), { desc = "Windows: Cycle" })

local minimized = "special:minimized"
keybinds.bind("SUPER + H", function()
  local window = hl.get_active_window()
  if not window then return end
  if window.workspace.name == minimized then
    hl.dispatch(hl.dsp.window.move({ workspace = hl.get_active_monitor().active_workspace.id, follow = false }))
    hl.dispatch(hl.dsp.workspace.toggle_special("minimized"))
  else
    hl.dispatch(hl.dsp.window.move({ workspace = minimized, follow = false }))
  end
end, { desc = "Windows: Minimize or restore" })
keybinds.bind("SUPER + SHIFT + H", hl.dsp.workspace.toggle_special("minimized"), { desc = "Windows: Show minimized windows" })

keybinds.bind("SUPER + backslash", function()
  local scrolling = hl.get_config("general.layout") ~= "scrolling"
  hl.config({ general = { layout = scrolling and "scrolling" or "dwindle" } })
  hl.notification.create({ text = "Layout: " .. (scrolling and "scrolling columns" or "tiles"), timeout = 1500 })
end, { desc = "Windows: Tiles or scrolling columns" })

for direction, delta in pairs({ left = { -40, 0 }, right = { 40, 0 }, up = { 0, -40 }, down = { 0, 40 } }) do
  keybinds.bind("SUPER + " .. direction, hl.dsp.focus({ direction = direction }), { desc = "Windows: Focus" })
  keybinds.bind("SUPER + SHIFT + " .. direction, hl.dsp.window.move({ direction = direction }), { desc = "Windows: Move" })
  keybinds.bind("SUPER + ALT + " .. direction, hl.dsp.window.resize({ x = delta[1], y = delta[2], relative = true }), { desc = "Windows: Resize", repeating = true })
end
keybinds.bind("SUPER + mouse:272", hl.dsp.window.drag(), { desc = "Windows: Move", mouse = true })
keybinds.bind("SUPER + mouse:273", hl.dsp.window.resize(), { desc = "Windows: Resize", mouse = true })

for workspace = 1, 10 do
  local key = workspace % 10
  keybinds.bind("SUPER + " .. key, hl.dsp.focus({ workspace = workspace }), { desc = "Workspaces: Go to workspace" })
  keybinds.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace }), { desc = "Workspaces: Move window to workspace" })
end
keybinds.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }), { desc = "Workspaces: Scroll through workspaces" })
keybinds.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }), { desc = "Workspaces: Scroll through workspaces" })
keybinds.bind("SUPER + TAB", hl.dsp.focus({ workspace = "previous" }), { desc = "Workspaces: Previous workspace" })
keybinds.bind("SUPER + CTRL + left", hl.dsp.focus({ workspace = "e-1" }), { desc = "Workspaces: Workspace to the left or right" })
keybinds.bind("SUPER + CTRL + right", hl.dsp.focus({ workspace = "e+1" }), { desc = "Workspaces: Workspace to the left or right" })
keybinds.bind("SUPER + CTRL + D", hl.dsp.focus({ workspace = "empty" }), { desc = "Workspaces: Open an empty workspace" })

keybinds.bind("SUPER + grave", hl.dsp.workspace.toggle_special("terminal"), { desc = "Apps: Drop-down terminal" })
keybinds.bind("SUPER + SHIFT + grave", hl.dsp.window.move({ workspace = "special:terminal" }), { desc = "Workspaces: Move window to the drop-down" })

keybinds.bind("XF86AudioRaiseVolume", run("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"), { desc = "Media: Volume", locked = true, repeating = true })
keybinds.bind("XF86AudioLowerVolume", run("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { desc = "Media: Volume", locked = true, repeating = true })
keybinds.bind("XF86AudioMute", run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { desc = "Media: Mute", locked = true })
keybinds.bind("XF86AudioMicMute", run("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { desc = "Media: Mute the microphone", locked = true })
keybinds.bind("XF86MonBrightnessUp", brightness("up"), { desc = "Media: Brightness", locked = true, repeating = true })
keybinds.bind("XF86MonBrightnessDown", brightness("down"), { desc = "Media: Brightness", locked = true, repeating = true })
keybinds.bind("XF86AudioPlay", media("toggle"), { desc = "Media: Play or pause", locked = true })
keybinds.bind("XF86AudioPause", media("toggle"), { desc = "Media: Play or pause", locked = true })
keybinds.bind("XF86AudioPrev", media("previous"), { desc = "Media: Previous or next track", locked = true })
keybinds.bind("XF86AudioNext", media("next"), { desc = "Media: Previous or next track", locked = true })

keybinds.bind("F13", run("qs -c phos ipc call voice mute"), { desc = "Voice: Mute or unmute Discord", locked = true })
