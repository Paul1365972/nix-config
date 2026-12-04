hl.config({
  general = {
    gaps_in = 4,
    gaps_out = 8,
    border_size = 2,
    layout = "dwindle",
    resize_on_border = true,
    col = {
      active_border = "rgb(ec6f98)",
      inactive_border = "rgba(36312aaa)",
    },
  },
  decoration = {
    rounding = 14,
    rounding_power = 2.4,
    dim_special = 0.3,
    shadow = {
      enabled = true,
      range = 18,
      render_power = 3,
      color = "rgba(00000055)",
      color_inactive = "rgba(00000028)",
    },
    blur = {
      enabled = true,
      size = 7,
      passes = 3,
      xray = true,
      vibrancy = 0.2,
      noise = 0.015,
      popups = true,
      popups_ignorealpha = 0.3,
    },
  },
  animations = {
    enabled = true,
  },
  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    force_default_wallpaper = 0,
    background_color = "rgb(131210)",
    focus_on_activate = true,
    key_press_enables_dpms = true,
    mouse_move_enables_dpms = true,
    middle_click_paste = false,
    enable_anr_dialog = true,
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
  ecosystem = {
    no_update_news = true,
    no_donation_nag = true,
  },
})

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
