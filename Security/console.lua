-- AETHERFALL SECURITY CONSOLE
-- Admin authentication is intentionally fail-closed until a PIN verifier is provisioned.
-- This file does not alter MineOS users, passwords, settings, or files.

local component = require("component")
local event = require("event")
local computer = require("computer")

local gpuAddress = component.list("gpu")()
local screenAddress = component.list("screen")()
if not gpuAddress or not screenAddress then
  error("Security console: GPU or screen unavailable")
end

local gpu = component.proxy(gpuAddress)
gpu.bind(screenAddress)
local width, height = gpu.getResolution()

local function line(y, text, color)
  gpu.setForeground(color or 0xFFFFFF)
  gpu.set(3, y, tostring(text):sub(1, math.max(1, width - 5)))
end

gpu.setBackground(0x160000)
gpu.setForeground(0xFF5555)
gpu.fill(1, 1, width, height, " ")
line(2, "AETHERFALL ROOT // JAILBREAK [ADMIN]", 0xFF7777)
line(4, "PRIVILEGED SECURITY CONSOLE", 0xFFFFFF)
line(6, "STATUS: LOCKED", 0xFF5555)
line(8, "Admin PIN verifier has not been configured.", 0xFFFFFF)
line(9, "No privileged session has been granted.", 0xFFFFFF)
line(11, "MineOS accounts and user settings are unchanged.", 0x888888)
line(13, "Press any key to return to normal AETHER boot.", 0x65BFFF)

event.pull(10, "key_down")
