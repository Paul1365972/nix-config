local floating = {
  "^(org.pulseaudio.pavucontrol|nm-connection-editor|blueman-manager|xdg-desktop-portal-gtk|org.gnome.Calculator|com.gabm.satty|imv|swayimg)$",
}
for _, class in ipairs(floating) do
  hl.window_rule({ name = "float " .. class, match = { class = class }, float = true, center = true })
end

hl.window_rule({
  name = "float file dialogs",
  match = { title = "^(Open File|Open Folder|Save As|Save File|Select a File|Choose Files|File Upload|Open|Save).*$" },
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

hl.window_rule({ name = "idle while fullscreen", match = { class = ".*" }, idle_inhibit = "fullscreen" })
hl.window_rule({ name = "no maximize requests", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({
  name = "xwayland drag fix",
  match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
  no_focus = true,
})

hl.workspace_rule({ workspace = "special:terminal", on_created_empty = "uwsm app -- kitty --class dropdown-terminal" })
hl.window_rule({ name = "dropdown terminal", match = { class = "^dropdown-terminal$" }, float = true, size = { "monitor_w * 0.7", "monitor_h * 0.6" }, move = { "monitor_w * 0.15", "monitor_h * 0.06" } })

for _, namespace in ipairs({ "phos-bar", "phos-corner" }) do
  hl.layer_rule({ name = "blur " .. namespace, match = { namespace = "^" .. namespace .. "$" }, blur = true, blur_popups = true, ignore_alpha = 0.3 })
end

for _, namespace in ipairs({ "phos-launcher", "phos-style", "phos-session", "phos-clipboard", "phos-polkit" }) do
  hl.layer_rule({ name = "frost " .. namespace, match = { namespace = "^" .. namespace .. "$" }, blur = true, ignore_alpha = 0.2 })
end

hl.layer_rule({ name = "frost notifications", match = { namespace = "^phos-(notifications|osd)$" }, blur = true, ignore_alpha = 0.5 })
