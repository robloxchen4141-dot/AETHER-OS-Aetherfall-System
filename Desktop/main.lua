-- AETHER OS - Aetherfall Desktop
-- Interactive character-cell desktop for OpenComputers Rebooted / OpenOS.
-- The AethertxV12 driver is a software graphics layer, not a physical GPU rename.

local component = require("component")
local event = require("event")
local computer = require("computer")

local gpu = component.gpu
local screen = component.list("screen")()
if not gpu or not screen then error("Aetherfall Desktop: GPU or screen missing") end
assert(gpu.bind(screen))

local w, h = gpu.getResolution()
local C = {
  bg = 0x000817, panel = 0x00152B, panel2 = 0x002440,
  blue = 0x07518A, bright = 0x36A9FF, ice = 0x9BD8FF,
  white = 0xF2F8FF, muted = 0x789AB8, window = 0x06182B,
  border = 0x1677B8, selected = 0x0B3658
}
local running, menuOpen = true, false
local activeWindow = nil
local lastClock = -1

local function clamp(v, lo, hi)
  return math.max(lo, math.min(hi, v))
end

local function fill(x, y, ww, hh, color)
  x, y = math.floor(x), math.floor(y)
  ww, hh = math.floor(ww), math.floor(hh)
  if ww <= 0 or hh <= 0 then return end
  gpu.setBackground(color)
  gpu.fill(x, y, ww, hh, " ")
end

local function put(x, y, value, fg, bg, maxWidth)
  if y < 1 or y > h or x > w then return end
  local s = tostring(value or "")
  local limit = maxWidth or (w - x + 1)
  if limit <= 0 then return end
  s = s:sub(1, limit)
  gpu.setForeground(fg or C.white)
  if bg then gpu.setBackground(bg) end
  gpu.set(x, y, s)
end

local function center(y, value, fg, bg)
  local s = tostring(value)
  put(math.max(1, math.floor((w - #s) / 2) + 1), y, s, fg, bg, w)
end

local function drawWallpaper()
  fill(1, 1, w, h, C.bg)
  -- Aetherfall circuit traces and the stylized blue-hole motif.
  local cx, cy = math.floor(w * 0.70), math.floor((h - 3) * 0.48)
  local radius = math.max(3, math.floor(math.min(w, h) * 0.16))
  for r = radius, 2, -2 do
    local col = (r % 4 == 0) and C.blue or C.panel2
    for dx = -r, r do
      local dy2 = r * r - dx * dx
      local dy = math.floor(math.sqrt(math.max(0, dy2)))
      local x1, x2 = cx + dx, cx + dx
      local y1, y2 = cy - dy, cy + dy
      if x1 >= 1 and x1 <= w and y1 >= 1 and y1 <= h - 2 then put(x1, y1, "·", col) end
      if x2 >= 1 and x2 <= w and y2 >= 1 and y2 <= h - 2 then put(x2, y2, "·", col) end
    end
  end
  if cx >= 1 and cx <= w then
    put(cx - 3, cy, "   ◉   ", C.ice)
  end
  for x = 2, math.min(w - 2, cx - radius - 2) do
    if x % 4 == 0 then put(x, cy, "─", C.blue) end
  end
  put(3, 5, "AETHERFALL", C.ice)
  put(3, 6, "AETHER OS  |  MIDNIGHT INTERFACE", C.muted)
end

local icons = {
  {x=3, y=9, glyph="[PC]", name="System", title="System Center"},
  {x=3, y=13, glyph="[GPU]", name="Graphics", title="AethertxV12"},
  {x=3, y=17, glyph="[OS]", name="MineOS", title="MineOS Compatibility"}
}

local function drawIcons()
  for _, icon in ipairs(icons) do
    put(icon.x, icon.y, icon.glyph, C.bright)
    put(icon.x + 6, icon.y, icon.name, C.white)
  end
end

local function clockText()
  local seconds = math.floor(computer.uptime())
  local hh = math.floor(seconds / 3600)
  local mm = math.floor(seconds / 60) % 60
  local ss = seconds % 60
  return string.format("%02d:%02d:%02d", hh, mm, ss)
end

local function drawTaskbar()
  fill(1, h - 1, w, 2, C.panel)
  fill(1, h - 1, w, 1, C.blue)
  put(2, h, "[ AETHER ]", C.white, C.panel)
  put(15, h, "Aetherfall Desktop", C.ice, C.panel)
  local t = clockText()
  put(w - #t - 1, h, t, C.white, C.panel)
end

local function drawWindow()
  if not activeWindow then return end
  local ww = math.min(math.max(34, math.floor(w * 0.62)), w - 4)
  local hh = math.min(math.max(10, math.floor(h * 0.62)), h - 5)
  local x, y = math.floor((w - ww) / 2), math.max(2, math.floor((h - hh) / 2))
  activeWindow.rect = {x=x, y=y, w=ww, h=hh}
  fill(x, y, ww, hh, C.window)
  fill(x, y, ww, 1, C.blue)
  put(x + 2, y, activeWindow.title, C.white, C.blue, ww - 7)
  put(x + ww - 4, y, "[X]", C.white, C.blue, 4)
  for yy = y + 2, y + hh - 2 do
    put(x + 2, yy, string.rep("─", math.max(1, ww - 4)), C.panel2)
  end

  if activeWindow.kind == "graphics" then
    put(x + 3, y + 3, "AethertxV12 Graphics Architecture", C.ice)
    put(x + 3, y + 5, "Software driver: LOADED", C.white)
    put(x + 3, y + 6, "Rendering: back buffer + dirty-cell updates", C.muted)
    put(x + 3, y + 7, "Target refresh: 60 FPS (best effort)", C.muted)
    put(x + 3, y + 8, "Display output uses OpenComputers character cells.", C.muted)
  elseif activeWindow.kind == "mineos" then
    put(x + 3, y + 3, "MineOS compatibility services", C.ice)
    put(x + 3, y + 5, "This build can detect MineOS installations.", C.white)
    put(x + 3, y + 6, "Direct MineOS boot integration is still in development.", C.muted)
  else
    put(x + 3, y + 3, "AETHER OS  //  AETHERFALL", C.ice)
    put(x + 3, y + 5, "Edition: Aetherfall", C.white)
    put(x + 3, y + 6, "Graphics: AethertxV12 software driver", C.white)
    put(x + 3, y + 7, "Firmware stage: AETHERPOSTBIOS", C.white)
    put(x + 3, y + 8, "Runtime: OpenOS / OpenComputers Rebooted", C.muted)
  end
end

local function drawMenu()
  if not menuOpen then return end
  local mw = math.min(27, w - 2)
  local mh = 7
  local x, y = 1, math.max(2, h - mh - 2)
  fill(x, y, mw, mh, C.panel)
  fill(x, y, mw, 1, C.blue)
  put(x + 2, y, "AETHER MENU", C.white, C.blue)
  put(x + 2, y + 2, "1  System Center", C.white)
  put(x + 2, y + 3, "2  AethertxV12", C.ice)
  put(x + 2, y + 4, "3  MineOS status", C.white)
  put(x + 2, y + 5, "Q  Close desktop", C.muted)
end

local function redraw()
  drawWallpaper()
  drawIcons()
  drawTaskbar()
  drawWindow()
  drawMenu()
end

local function open(kind, title)
  activeWindow = {kind=kind, title=title}
  menuOpen = false
  redraw()
end

local function handleClick(x, y)
  if y >= h - 1 and x <= 12 then
    menuOpen = not menuOpen
    redraw()
    return
  end
  if menuOpen then
    local my = math.max(2, h - 9)
    if y == my + 2 then open("system", "System Center")
    elseif y == my + 3 then open("graphics", "AethertxV12")
    elseif y == my + 4 then open("mineos", "MineOS Compatibility")
    else menuOpen = false; redraw() end
    return
  end
  if activeWindow and activeWindow.rect then
    local r = activeWindow.rect
    if x >= r.x + r.w - 5 and y == r.y then
      activeWindow = nil
      redraw()
      return
    end
  end
  for _, icon in ipairs(icons) do
    if y == icon.y and x >= icon.x and x <= icon.x + 18 then
      if icon.name == "Graphics" then open("graphics", "AethertxV12")
      elseif icon.name == "MineOS" then open("mineos", "MineOS Compatibility")
      else open("system", "System Center") end
      return
    end
  end
end

redraw()
while running do
  local name, address, a, b = event.pull(0.25)
  if name == "touch" then
    handleClick(a, b)
  elseif name == "key_down" then
    local char = a
    if char == 27 then
      if activeWindow then activeWindow = nil
      elseif menuOpen then menuOpen = false end
      redraw()
    elseif char == string.byte("q") or char == string.byte("Q") then
      if menuOpen then menuOpen = false else running = false end
      redraw()
    elseif char == string.byte("1") then open("system", "System Center")
    elseif char == string.byte("2") then open("graphics", "AethertxV12")
    elseif char == string.byte("3") then open("mineos", "MineOS Compatibility")
    end
  end

  local second = math.floor(computer.uptime())
  if second ~= lastClock then
    lastClock = second
    if not activeWindow and not menuOpen then drawTaskbar() end
  end
end

fill(1, 1, w, h, C.bg)
put(2, 2, "Aetherfall desktop closed. Return to OpenOS.", C.ice)
