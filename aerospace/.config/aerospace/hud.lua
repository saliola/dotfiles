-- AeroSpace mode HUD for Hammerspoon.
-- AeroSpace's on-mode-changed callback opens hammerspoon://aerospace-mode;
-- we ask AeroSpace which mode is active and show (or hide) its keys.
-- Keep the key lists below in sync with aerospace.toml.

local modes = {
  move = {
    title = "MOVE",
    keys = {
      { "h j k l",   "move window (stays)" },
      { "⇧ h j k l", "to monitor in that direction" },
      { "tab",       "to next monitor" },
      { "[  ]",      "to prev / next workspace (stays)" },
      { "{  }",      "workspace to prev / next monitor" },
      { "1–0",       "to workspace" },
      { "esc enter", "exit" },
    },
  },
  resize = {
    title = "RESIZE",
    keys = {
      { "h  l",      "narrower / wider" },
      { "k  j",      "shorter / taller" },
      { "-  =",      "shrink / grow (smart)" },
      { "⌫",         "reset layout, exit" },
      { "esc enter", "exit" },
    },
  },
  service = {
    title = "SERVICE",
    keys = {
      { "esc",     "reload config, exit" },
      { "r",       "reset layout" },
      { "f",       "toggle floating / tiling" },
      { "h j k l", "join with neighbour" },
    },
  },
}

modes.help = {
  title = "SHORTCUTS",
  keys = {
    { "Windows" },
    { "cmd h j k l",        "focus" },
    { "cmd shift h j k l",  "move window" },
    { "cmd ctrl h j k l",   "join with neighbour" },
    { "opt tab / shift-tab", "cycle focus" },
    { "cmd m",              "minimize" },
    { "Workspaces" },
    { "cmd 1-0",            "go to workspace" },
    { "cmd shift 1-0",      "send window to workspace" },
    { "cmd {  }",           "prev / next workspace" },
    { "ctrl left / right",  "prev / next workspace" },
    { "ctrl shift l / r",   "take window to prev / next workspace" },
    { "Layout & apps" },
    { "cmd /   cmd .",      "tiles / accordion" },
    { "cmd shift space",    "toggle floating / tiling" },
    { "cmd shift enter",    "fullscreen" },
    { "cmd ctrl enter",     "new Ghostty window here" },
    { "cmd ctrl shift enter", "new Chrome window here" },
    { "Modes" },
    { "opt m",              "move mode" },
    { "opt r",              "resize mode" },
    { "opt s",              "service mode" },
    { "esc  cmd ?",         "close" },
  },
}

local style = {
  textFont = "Menlo",
  textSize = 15,
  textColor = { white = 1, alpha = 1 },
  fillColor = { white = 0.08, alpha = 0.88 },
  strokeColor = { white = 1, alpha = 0.15 },
  strokeWidth = 1,
  radius = 12,
  padding = 18,
  atScreenEdge = 0,          -- centre of the screen
  fadeInDuration = 0.05,
  fadeOutDuration = 0.1,
}

local function render(mode)
  local width = 0
  for _, k in ipairs(mode.keys) do
    if k[2] then width = math.max(width, utf8.len(k[1])) end
  end
  local lines = { mode.title .. (mode == modes.help and "" or " MODE") }
  for _, k in ipairs(mode.keys) do
    if k[2] then
      lines[#lines + 1] = "  " .. k[1] .. string.rep(" ", width - utf8.len(k[1]) + 3) .. k[2]
    else
      lines[#lines + 1] = ""            -- section header
      lines[#lines + 1] = k[1]
    end
  end
  if not mode.keys[1][2] then else table.insert(lines, 2, "") end
  return table.concat(lines, "\n")
end

local aerospace = hs.execute("command -v aerospace", true):gsub("%s+$", "")
if aerospace == "" then aerospace = "/opt/homebrew/bin/aerospace" end

local current, seq = nil, 0

local function show(name)
  if current then hs.alert.closeSpecific(current, 0) current = nil end
  local mode = modes[name]
  if mode then current = hs.alert.show(render(mode), style, hs.screen.mainScreen(), true) end
end

hs.urlevent.bind("aerospace-mode", function()
  seq = seq + 1
  local mine = seq
  hs.task.new(aerospace, function(_, out)
    if mine == seq then show((out or ""):gsub("%s+$", "")) end
  end, { "list-modes", "--current" }):start()
end)
