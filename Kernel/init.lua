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
Kernel.adminAuthenticated = (_G.AETHER_ADMIN_AUTHENTICATED == true)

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
  Kernel.compatibility = compatibility
  compatibility.adminAuthenticated = Kernel.adminAuthenticated
  log("MineOS compatibility services loaded")
  if Kernel.adminAuthenticated then
    local status = compatibility.status()
    log("Admin session: authenticated")
    log("MineOS access: " .. tostring(status.mineOS))
  else
    log("Admin session: not authenticated")
  end
else
  log("Compatibility module unavailable: " .. tostring(compatibility))
end

log("Starting Aetherfall desktop")
dofile(ROOT .. "/Desktop/main.lua")
