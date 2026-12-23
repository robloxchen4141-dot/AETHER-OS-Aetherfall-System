-- AETHER OS Aetherfall minimal desktop shell
local component = require("component")
local event = require("event")
local computer = require("computer")

local gpu = component.gpu
local screen = component.list("screen")()
if not screen then error("Aetherfall Desktop: no screen") end
gpu.bind(screen)

local w, h = gpu.getResolution()
local running = true
local bg = 0x000817
local blue = 0x07518A
local light = 0x65BFFF

local function draw()
  gpu.setBackground(bg)
  gpu.setForeground(0xFFFFFF)
  gpu.fill(1, 1, w, h, " ")

  gpu.setBackground(0x00152B)
  gpu.fill(1, 1, w, 3, " ")
  gpu.setForeground(light)
  gpu.set(2, 2, "AETHER OS  //  AETHERFALL")
  gpu.setForeground(0xA8CBE8)
  gpu.set(w - 18, 2, "SYSTEM 0.1.0")

  gpu.setBackground(0x001D38)
  gpu.fill(2, 5, math.max(1, w - 2), math.max(1, h - 7), " ")
  gpu.setForeground(light)
  gpu.set(4, 6, "WELCOME TO AETHERFALL")
  gpu.setForeground(0xFFFFFF)
  gpu.set(4, 8, "AethertxV12 Graphics Architecture")
  gpu.setForeground(0xA8CBE8)
  gpu.set(4, 10, "Desktop shell initialized.")
  gpu.set(4, 12, "Press Q to shut down the desktop.")
  gpu.setBackground(blue)
  gpu.fill(1, h, w, 1, " ")
  gpu.setForeground(0xFFFFFF)
  gpu.set(2, h, "AETHERFALL  |  READY")
end

draw()

while running do
  local name, address, char, code = event.pull(0.5)
  if name == "key_down" then
    if char == string.byte("q") or char == string.byte("Q") then
      running = false
    elseif char == string.byte("r") or char == string.byte("R") then
      draw()
    end
  end
end

gpu.setBackground(bg)
gpu.setForeground(0xFFFFFF)
gpu.fill(1, 1, w, h, " ")
gpu.set(2, 2, "Aetherfall desktop closed. Return to OpenOS.")
