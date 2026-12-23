-- AETHER OS - Aetherfall
-- AETHERPOSTBIOS firmware stage (software test build)
-- Does not write to or modify the EEPROM.

local component = require("component")
local computer = require("computer")

local ROOT = "/home/AETHER-OS"
local gpuAddress = component.list("gpu")()
local screenAddress = component.list("screen")()

if not gpuAddress or not screenAddress then
  error("AETHERPOSTBIOS: GPU or screen missing")
end

local gpu = component.proxy(gpuAddress)
local screen = component.proxy(screenAddress)
local bound = gpu.bind(screenAddress)
local width, height = gpu.getResolution()

local function paint()
  gpu.setBackground(0x000817)
  gpu.setForeground(0x48A9FF)
  gpu.fill(1, 1, width, height, " ")
  gpu.set(3, 2, "AETHER OS  //  AETHERFALL")
  gpu.setForeground(0xFFFFFF)
  gpu.set(3, 4, "AETHERPOSTBIOS  |  POST")
  gpu.setForeground(0x65BFFF)
  gpu.set(3, 6, "[ OK ] GPU component detected")
  gpu.set(3, 7, "[ OK ] Screen component detected")
  gpu.set(3, 8, "[ OK ] OpenOS runtime available")
  gpu.setForeground(0xFFFFFF)
  gpu.set(3, 11, "Starting AETHER Kernel...")
end

paint()
-- No startup delay: avoids sleep API differences between environments.
local ok, err = xpcall(function()
  dofile(ROOT .. "/Kernel/init.lua")
end, debug.traceback)

if not ok then
  gpu.setBackground(0x000817)
  gpu.setForeground(0xFF7777)
  gpu.fill(1, 1, width, height, " ")
  gpu.set(3, 2, "AETHERPOSTBIOS - BOOT FAILURE")
  gpu.setForeground(0xFFFFFF)
  gpu.set(3, 4, tostring(err):sub(1, math.max(1, width - 6)))
  gpu.setForeground(0x65BFFF)
  gpu.set(3, height - 1, "System stopped safely. No EEPROM changes were made.")
end
