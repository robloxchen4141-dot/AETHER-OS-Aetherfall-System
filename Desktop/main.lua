-- AETHER OS - Aetherfall graphical desktop
-- Drawn directly with the OpenComputers GPU. No external images or mods.
-- GPU output is character-cell based; the wallpaper is a cell-art rendering.

local component = require("component")
local event = require("event")
local computer = require("computer")

local gpu = component.gpu
local screen = component.list("screen")()
if not gpu or not screen then error("Aetherfall: GPU or screen missing") end
assert(gpu.bind(screen))

local w, h = gpu.getResolution()
local running, menuOpen = true, false
local activeWindow, lastSecond = nil, -1

local C = {
  navy = 0x000817, deep = 0x001326, panel = 0x031B31,
  panel2 = 0x082A49, blue = 0x07518A, cyan = 0x35B5FF,
  ice = 0xA8E3FF, white = 0xF2F8FF, muted = 0x7196B5,
  border = 0x126DA8, black = 0x00030A
}

local function mix(a, b, t)
  local ar, ag, ab = math.floor(a / 65536), math.floor(a / 256) % 256, a % 256
  local br, bg, bb = math.floor(b / 65536), math.floor(b / 256) % 256, b % 256
  local r = math.floor(ar + (br - ar) * t)
  local g = math.floor(ag + (bg - ag) * t)
  local bl = math.floor(ab + (bb - ab) * t)
  return r * 65536 + g * 256 + bl
end

local function fill(x, y, ww, hh, color)
  x, y = math.floor(x), math.floor(y)
  ww, hh = math.floor(ww), math.floor(hh)
  if ww <= 0 or hh <= 0 then return end
  x = math.max(1, x); y = math.max(1, y)
  ww = math.min(ww, w - x + 1); hh = math.min(hh, h - y + 1)
  if ww <= 0 or hh <= 0 then return end
  gpu.setBackground(color)
  gpu.fill(x, y, ww, hh, " ")
end

local function textAt(x, y, s, fg, bg, limit)
  if y < 1 or y > h or x > w then return end
  s = tostring(s or "")
  if limit then s = s:sub(1, limit) end
  if x + #s - 1 > w then s = s:sub(1, math.max(0, w - x + 1)) end
  if bg then gpu.setBackground(bg) end
  gpu.setForeground(fg or C.white)
  if #s > 0 then gpu.set(x, y, s) end
end

local function line(x1, y1, x2, y2, color, glyph)
  gpu.setForeground(color)
  gpu.setBackground(C.navy)
  if y1 == y2 then
    local x = math.min(x1, x2)
    local n = math.abs(x2 - x1) + 1
    gpu.set(x, y1, string.rep(glyph or "-", math.min(n, w - x + 1)))
  elseif x1 == x2 then
    for y = math.min(y1, y2), math.max(y1, y2) do
      if y >= 1 and y <= h then gpu.set(x1, y, glyph or "|") end
    end
  end
end

local function drawWallpaper()
  -- Midnight vertical gradient.
  for y = 1, h do
    local t = (y - 1) / math.max(1, h - 1)
    fill(1, y, w, 1, mix(0x001A35, 0x00040D, t))
  end

  -- A large luminous event horizon, rendered as shaded cell-art.
  local cx = math.floor(w * 0.72)
  local cy = math.floor((h - 2) * 0.48)
  local rx = math.max(7, math.floor(w * 0.22))
  local ry = math.max(4, math.floor((h - 3) * 0.38))
  for y = math.max(2, cy - ry), math.min(h - 3, cy + ry) do
    for x = math.max(2, cx - rx), math.min(w - 1, cx + rx) do
      local dx = (x - cx) / rx
      local dy = (y - cy) / ry
      local d = math.sqrt(dx * dx + dy * dy)
      if d <= 1 then
        local col
        if d < 0.30 then col = C.black
        elseif d < 0.40 then col = mix(0x00152D, 0x00030A, (0.40 - d) / 0.10)
        elseif d < 0.54 then col = mix(0x063B68, 0x19A7F2, (d - 0.40) / 0.14)
        elseif d < 0.66 then col = mix(0x06345A, 0x0B5488, (d - 0.54) / 0.12)
        else col = mix(0x001326, 0x06345A, (1 - d) / 0.34) end
        fill(x, y, 1, 1, col)
      end
    end
  end

  -- Circuit-board traces around the event horizon.
  local traceY = {math.max(3, cy - ry + 1), cy, math.min(h - 3, cy + ry - 1)}
  for i = 1, #traceY do
    local yy = traceY[i]
    local endX = math.max(4, cx - rx - 2)
    for x = 2, endX do
      if x % 2 == 0 then
        gpu.setForeground((x % 6 == 0) and C.cyan or C.border)
        gpu.setBackground(0x001326)
        gpu.set(x, yy, "-")
      end
    end
    if endX >= 2 then
      fill(endX, yy, 2, 1, C.blue)
      textAt(endX, yy, "+", C.ice, C.blue)
    end
  end
  for x = math.max(4, cx - rx - 5), math.min(w - 2, cx + rx + 3), 7 do
    local top = math.max(2, cy - ry - 2)
    local bottom = math.min(h - 3, cy + ry + 2)
    line(x, top, x, bottom, C.border, "|")
    textAt(x, top, "+", C.cyan)
    textAt(x, bottom, "+", C.cyan)
  end

  textAt(3, 3, "A E T H E R F A L L", C.ice)
  textAt(3, 4, "AETHER OS  /  SYSTEM INTERFACE", C.muted)
  textAt(3, 6, "MIDNIGHT CORE", C.cyan)
  textAt(3, 7, "Aether system online.", C.white)
  textAt(3, 8, "Graphics layer: AethertxV12", C.muted)
end

local function drawIcon(x, y, label, symbol, accent)
  fill(x, y, 9, 4, 0x06233D)
  fill(x, y, 9, 1, 0x0A3B61)
  textAt(x + 3, y + 1, symbol, accent or C.cyan, 0x06233D)
  textAt(x + 1, y + 3, label, C.white, 0x06233D, 8)
end

local function clock()
  local s = math.floor(computer.uptime())
  return string.format("%02d:%02d:%02d", math.floor(s / 3600), math.floor(s / 60) % 60, s % 60)
end

local function drawTaskbar()
  fill(1, h - 1, w, 2, 0x03172A)
  fill(1, h - 1, w, 1, 0x0876B8)
  fill(2, h, 11, 1, 0x07518A)
  textAt(3, h, "AETHER", C.white, 0x07518A)
  textAt(16, h, "Aetherfall  |  READY", C.ice, 0x03172A)
  local t = clock()
  textAt(w - #t - 2, h, t, C.white, 0x03172A)
end

local function drawPanel(x, y, ww, hh, title)
  fill(x, y, ww, hh, 0x031629)
  fill(x, y, ww, 1, 0x07518A)
  fill(x, y + 1, ww, 1, 0x06243D)
  textAt(x + 2, y, title, C.white, 0x07518A, ww - 8)
  textAt(x + ww - 4, y, "[X]", C.white, 0x07518A)
  fill(x, y + hh - 1, ww, 1, 0x082A49)
end

local function drawWindow()
  if not activeWindow then return end
  local ww = math.min(w - 4, math.max(34, math.floor(w * 0.60)))
  local hh = math.min(h - 4, math.max(10, math.floor(h * 0.62)))
  local x, y = math.floor((w - ww) / 2), math.max(2, math.floor((h - hh) / 2))
  activeWindow.rect = {x=x, y=y, w=ww, h=hh}
  drawPanel(x, y, ww, hh, activeWindow.title)
  if activeWindow.kind == "graphics" then
    textAt(x + 3, y + 3, "AethertxV12  /  GRAPHICS ENGINE", C.cyan)
    textAt(x + 3, y + 5, "STATUS       ONLINE", C.white)
    textAt(x + 3, y + 6, "RENDERER     BACK BUFFER + DIRTY CELLS", C.muted)
    textAt(x + 3, y + 7, "REFRESH      60 FPS TARGET (BEST EFFORT)", C.muted)
    textAt(x + 3, y + 8, "OUTPUT       OPENCOMPUTERS GPU CELLS", C.muted)
  elseif activeWindow.kind == "mineos" then
    textAt(x + 3, y + 3, "MINEOS COMPATIBILITY // AUTHORIZED ACCESS", C.cyan)
    local compat = _G.AETHER and _G.AETHER.compatibility
    if not (_G.AETHER and _G.AETHER.adminAuthenticated) then
      textAt(x + 3, y + 5, "SECURITY: ACCESS DENIED", 0xFF6060)
      textAt(x + 3, y + 6, "Authenticate in AETHERPOSTBIOS first.", C.muted)
    elseif compat then
      local status = compat.status()
      textAt(x + 3, y + 5, "SECURITY: ADMIN SESSION VERIFIED", 0x55FF88)
      textAt(x + 3, y + 6, "MINEOS DRIVE: " .. tostring(status.mineOS), C.white)
      textAt(x + 3, y + 7, "MOUNT: " .. tostring(status.mount or "not available"), C.muted)
      textAt(x + 3, y + 8, "ACCESS MODE: READ ONLY (DATA PRESERVED)", C.ice)
      if status.reason then
        textAt(x + 3, y + 9, tostring(status.reason), 0xFFCC77, nil, ww - 6)
      end
    else
      textAt(x + 3, y + 5, "Compatibility module unavailable.", 0xFF6060)
    end
    textAt(x + 3, y + math.min(hh - 3, 11), "Press 4 to launch MineOS through AETHER.", C.muted)
  elseif activeWindow.kind == "booterror" then
    textAt(x + 3, y + 3, "MINEOS COULD NOT START", 0xFF7777)
    textAt(x + 3, y + 5, tostring(activeWindow.message or "Unknown error"), C.white, nil, ww - 6)
    textAt(x + 3, y + 7, "Check the OpenOS terminal for details.", C.muted)
  else
    textAt(x + 3, y + 3, "AETHER OS  /  AETHERFALL", C.cyan)
    textAt(x + 3, y + 5, "EDITION       AETHERFALL", C.white)
    textAt(x + 3, y + 6, "FIRMWARE      AETHERPOSTBIOS", C.white)
    textAt(x + 3, y + 7, "GRAPHICS      AethertxV12", C.white)
    textAt(x + 3, y + 8, "PLATFORM      OPENCOMPUTERS REBOOTED", C.muted)
  end
end

local function drawMenu()
  if not menuOpen then return end
  local mw, mh = math.min(29, w - 2), math.min(10, h - 3)
  local x, y = 2, h - mh - 2
  drawPanel(x, y, mw, mh, "AETHER CONTROL")
  textAt(x + 2, y + 3, "1  System Center", C.white)
  textAt(x + 2, y + 4, "2  AethertxV12", C.ice)
  textAt(x + 2, y + 5, "3  MineOS status", C.white)
  textAt(x + 2, y + 6, "4  Boot MineOS", C.cyan)
  textAt(x + 2, y + 7, "Q  Exit desktop", C.muted)
end

local function redraw()
  drawWallpaper()
  drawIcon(3, 11, "SYSTEM", "PC", C.ice)
  drawIcon(3, 16, "GRAPHICS", "GPU", C.cyan)
  if h >= 23 then drawIcon(3, 21, "MINEOS", "OS", C.ice) end
  drawTaskbar()
  drawWindow()
  drawMenu()
end

local function openWindow(kind, title)
  activeWindow = {kind=kind, title=title}
  menuOpen = false
  redraw()
end

local function bootMineOS()
  local compatibility = _G.AETHER and _G.AETHER.compatibility
  if not compatibility or not compatibility.bootMineOS then
    activeWindow = {kind="booterror", title="MINEOS BOOT ERROR", message="Compatibility module unavailable."}
    menuOpen = false
    redraw()
    return
  end
  local ok, reason = compatibility.bootMineOS()
  if not ok then
    io.stderr:write("[AETHER] MineOS boot failed: " .. tostring(reason) .. "\\n")
    activeWindow = {kind="booterror", title="MINEOS BOOT ERROR", message=tostring(reason)}
    menuOpen = false
    redraw()
  end
end

local function handleTouch(x, y)
  if y >= h - 1 and x <= 13 then
    menuOpen = not menuOpen
    redraw()
    return
  end
  if menuOpen then
    local my = h - math.min(10, h - 3) - 2
    if y == my + 3 then openWindow("system", "SYSTEM CENTER")
    elseif y == my + 4 then openWindow("graphics", "AETHERTX V12")
    elseif y == my + 5 then openWindow("mineos", "MINEOS STATUS")
    elseif y == my + 6 then bootMineOS()
    else menuOpen = false; redraw() end
    return
  end
  if activeWindow and activeWindow.rect then
    local r = activeWindow.rect
    if y == r.y and x >= r.x + r.w - 5 then activeWindow = nil; redraw(); return end
  end
  if x >= 3 and x <= 12 then
    if y >= 11 and y <= 14 then openWindow("system", "SYSTEM CENTER")
    elseif y >= 16 and y <= 19 then openWindow("graphics", "AETHERTX V12")
    elseif y >= 21 and y <= 24 then openWindow("mineos", "MINEOS STATUS") end
  end
end

redraw()
while running do
  local name, address, a, b = event.pull(0.25)
  if name == "touch" then
    handleTouch(a, b)
  elseif name == "key_down" then
    local ch = a
    if ch == 27 then
      if activeWindow then activeWindow = nil elseif menuOpen then menuOpen = false end
      redraw()
    elseif ch == string.byte("q") or ch == string.byte("Q") then
      if menuOpen then menuOpen = false else running = false end
      redraw()
    elseif ch == string.byte("1") then openWindow("system", "SYSTEM CENTER")
    elseif ch == string.byte("2") then openWindow("graphics", "AETHERTX V12")
    elseif ch == string.byte("3") then openWindow("mineos", "MINEOS STATUS")
    elseif ch == string.byte("4") then bootMineOS()
    end
  end

  local sec = math.floor(computer.uptime())
  if sec ~= lastSecond then
    lastSecond = sec
    if not menuOpen then drawTaskbar() end
  end
end

fill(1, 1, w, h, C.navy)
textAt(2, 2, "Aetherfall desktop closed. Return to OpenOS.", C.ice)
