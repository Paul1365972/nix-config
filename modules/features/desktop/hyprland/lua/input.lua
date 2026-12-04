hl.config({
  input = {
    kb_layout = "us",
    kb_options = "compose:ralt",
    repeat_rate = 35,
    repeat_delay = 250,
    follow_mouse = 1,
    touchpad = {
      natural_scroll = true,
      tap_to_click = true,
      disable_while_typing = true,
      clickfinger_behavior = true,
      scroll_factor = 0.6,
    },
  },
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
