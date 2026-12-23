-- AETHER OS - Aetherfall
-- AethertxV12 Graphics Driver
-- Version: 0.1.0
-- OpenComputers Rebooted / OpenOS
--
-- OpenComputers GPU output is character-cell based. This driver provides
-- per-cell drawing and dirty-cell updates; it cannot create physical
-- per-pixel GPU hardware or guarantee 60 FPS.

local component = require("component")
local gpuAddress = component.list("gpu")()
assert(gpuAddress, "AethertxV12: no GPU component detected")
local gpu = component.proxy(gpuAddress)
local width, height = gpu.getResolution()

local Driver = {
  name = "AethertxV12",
  version = "0.1.0",
  targetFPS = 60,
  width = width,
  height = height,
  front = {},
  back = {},
  framesPresented = 0
}

local function index(x, y)
  return (y - 1) * Driver.width + x
end

local function valid(x, y)
  return type(x) == "number" and type(y) == "number"
    and x >= 1 and x <= Driver.width and y >= 1 and y <= Driver.height
    and x % 1 == 0 and y % 1 == 0
end

local function cellAt(buffer, i)
  return buffer[i] or {char = " ", fg = 0xFFFFFF, bg = 0x000000}
end

function Driver.getName() return Driver.name end
function Driver.getResolution() return Driver.width, Driver.height end

function Driver.setCell(x, y, char, fg, bg)
  if not valid(x, y) then return false end
  Driver.back[index(x, y)] = {
    char = tostring(char or " "):sub(1, 1),
    fg = fg or 0xFFFFFF,
    bg = bg or 0x000000
  }
  return true
end

-- A "pixel" here means one OpenComputers character cell.
function Driver.setPixel(x, y, color)
  return Driver.setCell(x, y, " ", 0xFFFFFF, color or 0x000000)
end

function Driver.fill(x, y, w, h, color)
  if type(w) ~= "number" or type(h) ~= "number" then return false end
  for py = math.max(1, y), math.min(Driver.height, y + h - 1) do
    for px = math.max(1, x), math.min(Driver.width, x + w - 1) do
      Driver.setPixel(px, py, color)
    end
  end
  return true
end

function Driver.clear(color)
  color = color or 0x000814
  for y = 1, Driver.height do
    for x = 1, Driver.width do Driver.setPixel(x, y, color) end
  end
end

function Driver.present()
  local oldFG, oldFGPalette = gpu.getForeground()
  local oldBG, oldBGPalette = gpu.getBackground()

  local ok, err = pcall(function()
    for y = 1, Driver.height do
      local x = 1
      while x <= Driver.width do
        local i = index(x, y)
        local cell = cellAt(Driver.back, i)
        local old = Driver.front[i]

        if not old or old.char ~= cell.char or old.fg ~= cell.fg or old.bg ~= cell.bg then
          local startX, run = x, {}
          while x <= Driver.width do
            local j = index(x, y)
            local current = cellAt(Driver.back, j)
            local previous = Driver.front[j]
            if previous and previous.char == current.char
              and previous.fg == current.fg and previous.bg == current.bg then break end
            if current.fg ~= cell.fg or current.bg ~= cell.bg then break end

            run[#run + 1] = current.char
            Driver.front[j] = {
              char = current.char, fg = current.fg, bg = current.bg
            }
            x = x + 1
          end
          if #run > 0 then
            gpu.setForeground(cell.fg, false)
            gpu.setBackground(cell.bg, false)
            gpu.set(startX, y, table.concat(run))
          else
            x = x + 1
          end
        else
          x = x + 1
        end
      end
    end
  end)

  pcall(gpu.setForeground, oldFG, oldFGPalette)
  pcall(gpu.setBackground, oldBG, oldBGPalette)
  if not ok then return false, err end
  Driver.framesPresented = Driver.framesPresented + 1
  return true
end

function Driver.getStats()
  return {
    name = Driver.name, version = Driver.version,
    width = Driver.width, height = Driver.height,
    targetFPS = Driver.targetFPS,
    framesPresented = Driver.framesPresented
  }
end

return Driver
