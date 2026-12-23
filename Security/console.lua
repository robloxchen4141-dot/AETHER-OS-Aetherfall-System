-- AETHERFALL SECURITY CONSOLE
-- Local PIN gate with animated loading ring and blinking ADMIN WARNING.
-- The PIN itself is stored only on the user's local OpenOS filesystem.

local component = require("component")
local event = require("event")
local computer = require("computer")

local PIN_FILE = "/home/AETHER-OS/Security/admin.pin"
local pinFile = io.open(PIN_FILE, "r")
local ADMIN_PIN = nil
if pinFile then
  ADMIN_PIN = pinFile:read("*l")
  pinFile:close()
  if ADMIN_PIN then ADMIN_PIN = ADMIN_PIN:gsub("%r", "") end
end

local gpuAddress = component.list("gpu")()
local screenAddress = component.list("screen")()
if not gpuAddress or not screenAddress then
  error("Security console: GPU or screen unavailable")
end

local gpu = component.proxy(gpuAddress)
gpu.bind(screenAddress)
local width, height = gpu.getResolution()

local BG = 0x10030A
local RED = 0xFF4040
local WHITE = 0xFFFFFF
local MUTED = 0xA8A8B8
local CYAN = 0x55DDFE

local function put(x, y, value, color)
  if y < 1 or y > height or x > width then return end
  gpu.setForeground(color or WHITE)
  local s = tostring(value)
  local room = width - x + 1
  if room > 0 then gpu.set(x, y, s:sub(1, room)) end
end

local function clear(bg)
  gpu.setBackground(bg or BG)
  gpu.setForeground(WHITE)
  gpu.fill(1, 1, width, height, " ")
end

local function centered(y, value, color)
  local s = tostring(value)
  local x = math.max(1, math.floor((width - #s) / 2) + 1)
  put(x, y, s, color)
end

local function frame(t, count)
  clear(BG)
  local warningOn = math.floor(t * 2) % 2 == 0
  centered(2, "AETHERFALL // SECURITY GATE", CYAN)
  if warningOn then
    centered(4, "!! ADMIN WARNING !!", RED)
  else
    centered(4, "   ADMIN WARNING   ", 0x6A2020)
  end

  local ring = {"|", "/", "-", "\\", "-", "/"}
  local spin = ring[(math.floor(t * 8) % #ring) + 1]
  centered(math.max(6, math.floor(height / 2) - 3), spin .. "  INITIALIZING SECURE SESSION  " .. spin, 0x55DDFE)
  centered(math.max(8, math.floor(height / 2) - 1), "JAILBREAK [ADMIN]", WHITE)
  put(3, height - 2, "AETHERPOSTBIOS SECURITY // LOCAL AUTHENTICATION", MUTED)
end

local function waitForKey(timeout)
  local start = computer.uptime()
  while computer.uptime() - start < timeout do
    local name = event.pull(0.2)
    if name == "key_down" then return true end
  end
  return false
end

frame(0, 0)
if not ADMIN_PIN or ADMIN_PIN == "" then
  centered( math.max(10, math.floor(height / 2) + 2), "ACCESS LOCKED - PIN FILE MISSING", RED)
  put(3, math.min(height - 3,  math.floor(height / 2) + 4), PIN_FILE, MUTED)
  centered(height - 1, "No admin session granted. Press any key.", WHITE)
  waitForKey(15)
  return
end

local entered = ""
local maxLength = 32
local started = computer.uptime()
local timeout = 60
local accepted = false
local lastFrame = -1

while computer.uptime() - started < timeout do
  local now = computer.uptime()
  local tick = math.floor(now * 10)
  if tick ~= lastFrame then
    frame(now, #entered)
    lastFrame = tick
    local y = math.min(height - 5, math.floor(height / 2) + 2)
    centered(y, "ENTER ADMIN PIN", WHITE)
    put(math.max(2, math.floor(width / 2) - 10), y + 2, "PIN: " .. string.rep("*", #entered) .. "_", CYAN)
    centered(math.min(height - 2, y + 4), "ENTER = CONFIRM   BACKSPACE = DELETE", MUTED)
    local warningY = math.min(height - 7, y - 2)
    if math.floor(now * 2) % 2 == 0 then
      centered(warningY, "ADMIN WARNING: RESTRICTED ACCESS", RED)
    end
  end

  local name, address, char, code = event.pull(0.1)
  if name == "key_down" then
    if code == 28 then
      accepted = entered == ADMIN_PIN
      break
    elseif code == 14 then
      entered = entered:sub(1, -2)
    elseif type(char) == "number" and char >= 32 and char <= 126 and #entered < maxLength then
      entered = entered .. string.char(char)
    end
  end
end

clear(accepted and 0x001B08 or 0x300000)
centered(3, "AETHERFALL ROOT // JAILBREAK [ADMIN]", accepted and 0x55FF88 or RED)
if accepted then
  centered(6, "STATUS: PIN ACCEPTED", 0x55FF88)
  centered(8, "ADMIN GATE AUTHENTICATED", WHITE)
  centered(10, "This is a local software access gate.", MUTED)
  centered(12, "MineOS accounts and files were not changed.", MUTED)
else
  centered(6, "STATUS: ACCESS DENIED", RED)
  centered(8, "Incorrect PIN or authentication timeout.", WHITE)
  centered(10, "No privileged session was granted.", MUTED)
end
centered(height - 2, "Press any key to return.", CYAN)
waitForKey(20)
