local state = (os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/phos/keybinds.json"
local modifiers = { "SUPER", "CTRL", "ALT", "SHIFT" }
local suspended = "keybinds-suspended"
local suspension = 20000

local registry = {}
local keybinds = {}

local function chord(keys)
  local held, pressed = {}, ""
  for part in keys:gmatch("[^+]+") do
    local name = part:match("^%s*(.-)%s*$")
    held[name:upper()] = true
    pressed = name:lower()
  end
  local parts = {}
  for _, modifier in ipairs(modifiers) do
    if held[modifier] and pressed ~= modifier:lower() then parts[#parts + 1] = modifier end
  end
  parts[#parts + 1] = pressed
  return table.concat(parts, "+")
end

local function overrides()
  local chosen = {}
  local file = io.open(state)
  if not file then return chosen end
  for id, keys in file:read("a"):gmatch('"([^"\n]+)"%s*:%s*"([^"\n]*)"') do
    chosen[id] = keys
  end
  file:close()
  return chosen
end

local function place(entry, chosen)
  local keys = chosen[entry.id] or entry.keys
  if keys == "" then
    entry.handle = nil
    return
  end
  local bound, handle = pcall(hl.bind, keys, entry.dispatcher, entry.options)
  entry.handle = bound and handle or hl.bind(entry.keys, entry.dispatcher, entry.options)
end

local chosen = overrides()

function keybinds.bind(keys, dispatcher, options)
  local description = options and (options.desc or options.description)
  if not description then return hl.bind(keys, dispatcher, options) end
  local entry = { id = description .. " @ " .. chord(keys), keys = keys, dispatcher = dispatcher, options = options }
  registry[#registry + 1] = entry
  place(entry, chosen)
  return entry.handle
end

function keybinds.apply()
  chosen = overrides()
  for _, entry in ipairs(registry) do
    if entry.handle then entry.handle:remove() end
  end
  for _, entry in ipairs(registry) do
    place(entry, chosen)
  end
end

local guard

function keybinds.resume()
  if guard then guard:set_enabled(false) end
  guard = nil
  if hl.get_current_submap() == suspended then hl.dispatch(hl.dsp.submap("reset")) end
end

function keybinds.suspend()
  keybinds.resume()
  hl.dispatch(hl.dsp.submap(suspended))
  guard = hl.timer(keybinds.resume, { timeout = suspension, type = "oneshot" })
end

hl.define_submap(suspended, function()
  hl.bind("SUPER + CTRL + ALT + SHIFT + Escape", hl.dsp.submap("reset"))
end)

return keybinds
