-- AETHER OS Aetherfall Kernel - 0.1.0
local component = require("component")
local computer = require("computer")

local ROOT = "/home/AETHER-OS"
local Kernel = {
  name = "AETHER OS",
  edition = "Aetherfall",
  version = "0.1.0",
  startedAt = computer.uptime()
}

_G.AETHER = Kernel

local function log(message)
  io.write("[AETHER] " .. tostring(message) .. "\n")
end

log("Kernel initialization")
log("Lua runtime: " .. _VERSION)

local gpuAddress = component.list("gpu")()
if not gpuAddress then error("Kernel: no GPU found") end

local ok, graphics = pcall(dofile, ROOT .. "/Drivers/AethertxV12.lua")
if ok then
  Kernel.graphics = graphics
  log("AethertxV12 driver loaded")
else
  log("Graphics driver unavailable: " .. tostring(graphics))
end

local compatOK, compatibility = pcall(dofile, ROOT .. "/Compatibility/MineOS.lua")
if compatOK then
  Kernel.compatibility = compatibility
  log("MineOS compatibility services loaded")
else
  log("Compatibility module unavailable: " .. tostring(compatibility))
end

log("Starting Aetherfall desktop")
dofile(ROOT .. "/Desktop/main.lua")
