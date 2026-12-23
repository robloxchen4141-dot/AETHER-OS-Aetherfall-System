-- AETHERFALL SECURITY CONSOLE
-- PIN is loaded from a local file and is deliberately not stored in GitHub.
-- This is a local access gate, not tamper-proof authentication.

local component = require("component")
local event = require("event")
local computer = require("computer")

local PIN_FILE = "/home/AETHER-OS/Security/admin.pin"
local pinFile = io.open(PIN_FILE, "r")
local ADMIN_PIN = nil
if pinFile then
  ADMIN_PIN = pinFile:read("*l")
  pinFile:close()
end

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

local function draw(bg)
  gpu.setBackground(bg)
  gpu.setForeground(0xFFFFFF)
  gpu.fill(1, 1, width, height, " ")
  line(2, "AETHERFALL ROOT // JAILBREAK [ADMIN]", 0xFF7777)
  line(4, "PRIVILEGED SECURITY CONSOLE", 0xFFFFFF)
end

draw(0x160000)
if not ADMIN_PIN or ADMIN_PIN == "" then
  line(6, "STATUS: LOCKED", 0xFF5555)
  line(8, "Local PIN file is missing or empty.", 0xFFFFFF)
  line(10, "Expected: " .. PIN_FILE, 0xAAAAAA)
  line(12, "No privileged session was granted.", 0xFFFFFF)
  event.pull(10, "key_down")
  return
end

line(6, "STATUS: AUTHENTICATION REQUIRED", 0xFF5555)
line(8, "Enter administrator PIN, then press ENTER:", 0xFFFFFF)
line(10, "PIN: ", 0xFFFFFF)

local entered = ""
local maxLength = 32
local started = computer.uptime()
local timeout = 60

while computer.uptime() - started < timeout do
  local name, address, char, code = event.pull(0.2)
  if name == "key_down" then
    if code == 28 then
      break
    elseif code == 14 then
      entered = entered:sub(1, -2)
    elseif type(char) == "number" and char >= 32 and char <= 126 and #entered < maxLength then
      entered = entered .. string.char(char)
    end
    gpu.setBackground(0x160000)
    gpu.setForeground(0xFFFFFF)
    gpu.fill(8, 10, math.max(1, width - 10), 1, " ")
    gpu.set(8, 10, string.rep("*", #entered))
  end
end

if entered == ADMIN_PIN then
  draw(0x001B08)
  line(6, "STATUS: PIN ACCEPTED", 0x55FF88)
  line(8, "AETHERFALL ADMIN GATE: AUTHENTICATED", 0xFFFFFF)
  line(10, "MineOS accounts and user settings are unchanged.", 0xAAAAAA)
  line(12, "Local software can be bypassed by editing its files.", 0xFFCC66)
  line(14, "Press any key to return to AETHERPOSTBIOS.", 0x65BFFF)
else
  draw(0x300000)
  line(6, "STATUS: ACCESS DENIED", 0xFF5555)
  line(8, "Incorrect PIN or authentication timeout.", 0xFFFFFF)
  line(10, "No privileged session was granted.", 0xAAAAAA)
  line(12, "Press any key to return to normal boot.", 0x65BFFF)
end

event.pull(10, "key_down")
