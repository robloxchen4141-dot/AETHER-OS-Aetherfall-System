-- AETHERFALL SECURITY CONSOLE
-- Local PIN gate with animated loading ring and blinking ADMIN WARNING.
-- This demonstration PIN is embedded in the public repository.

local component = require("component")
local event = require("event")
local computer = require("computer")

local ADMIN_PIN = "0810servertine"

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

local function drawScreen(now, entered)
  clear(BG)
  centered(2, "AETHERFALL // SECURITY GATE", CYAN)
  if math.floor(now * 2) % 2 == 0 then
    centered(4, "!! ADMIN WARNING !!", RED)
  else
    centered(4, "   ADMIN WARNING   ", 0x6A2020)
  end

  local ring = {"|", "/", "-", "\\", "-", "/"}
  local spin = ring[(math.floor(now * 8) % #ring) + 1]
  centered(math.max(6, math.floor(height / 2) - 4),
    spin .. "  INITIALIZING SECURE SESSION  " .. spin, CYAN)
  centered(math.max(8, math.floor(height / 2) - 2),
    "JAILBREAK [ADMIN]", WHITE)

  local y = math.min(height - 5, math.floor(height / 2) + 1)
  centered(y, "ENTER ADMIN PIN", WHITE)
  centered(y + 2, "PIN: " .. string.rep("*", #entered) .. "_", CYAN)
  centered(math.min(height - 2, y + 4),
    "ENTER = CONFIRM   BACKSPACE = DELETE", MUTED)
  put(3, height, "AETHERPOSTBIOS SECURITY // LOCAL AUTHENTICATION", MUTED)
end

local function waitForKey(timeout)
  local started = computer.uptime()
  while computer.uptime() - started < timeout do
    local name = event.pull(0.2)
    if name == "key_down" then return true end
  end
  return false
end

local entered = ""
local maxLength = 32
local started = computer.uptime()
local timeout = 60
local accepted = false

while computer.uptime() - started < timeout do
  drawScreen(computer.uptime(), entered)

  local name, address, char, code = event.pull(0.15)
  if name == "key_down" then
    -- OpenComputers normally supplies char as a numeric Unicode codepoint.
    -- Accept a string too, to tolerate alternate keyboard/event implementations.
    local isEnter = (code == 28) or (char == 13) or (char == "\r")
    local isBackspace = (code == 14) or (char == 8) or (char == "\b")

    if isEnter then
      accepted = string.lower(entered) == string.lower(ADMIN_PIN)
      break
    elseif isBackspace then
      entered = entered:sub(1, -2)
    else
      local typed
      if type(char) == "number" and char >= 32 and char <= 126 then
        typed = string.char(char)
      elseif type(char) == "string" and #char == 1 then
        typed = char
      end
      if typed and #entered < maxLength then
        entered = entered .. typed
      end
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

-- Return an explicit authentication result to AETHERPOSTBIOS.
return accepted
