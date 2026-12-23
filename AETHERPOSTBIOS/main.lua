-- AETHER OS - Aetherfall
-- AETHERPOSTBIOS software boot stage.
-- Security trigger state is stored only on the AETHER OS/OpenOS disk.
-- The MineOS HDD and EEPROM are never modified.

local component = require("component")
local computer = require("computer")
local event = require("event")
local filesystem = require("filesystem")

local ROOT = "/home/AETHER-OS"
local STATE_DIR = ROOT .. "/Security"
local STATE_FILE = STATE_DIR .. "/restart-count.dat"
local gpuAddress = component.list("gpu")()
local screenAddress = component.list("screen")()

if not gpuAddress or not screenAddress then
  error("AETHERPOSTBIOS: GPU or screen missing")
end

local gpu = component.proxy(gpuAddress)
gpu.bind(screenAddress)
local width, height = gpu.getResolution()

local function draw(bg, fg, lines)
  gpu.setBackground(bg)
  gpu.setForeground(fg)
  gpu.fill(1, 1, width, height, " ")
  for i, line in ipairs(lines) do
    if i <= height then gpu.set(3, i + 1, tostring(line):sub(1, math.max(1, width - 5))) end
  end
end

local function readCount()
  local f = io.open(STATE_FILE, "r")
  if not f then return 0 end
  local value = tonumber(f:read("*a")) or 0
  f:close()
  return math.max(0, math.floor(value))
end

local function writeCount(value)
  if not filesystem.exists(STATE_DIR) then
    filesystem.makeDirectory(STATE_DIR)
  end
  local f = io.open(STATE_FILE, "w")
  if not f then return false end
  f:write(tostring(value))
  f:close()
  return true
end

local function keyCodeIs(code, values)
  for _, value in ipairs(values) do
    if code == value then return true end
  end
  return false
end

local function waitForBootHotkey(seconds)
  local ctrl, alt, enter = false, false, false
  local started = computer.uptime()
  while computer.uptime() - started < seconds do
    local name, address, char, code = event.pull(0.08)
    if name == "key_down" then
      if keyCodeIs(code, {29, 157}) then ctrl = true end
      if keyCodeIs(code, {56, 184}) then alt = true end
      if code == 28 then enter = true end
      if ctrl and alt and enter then return true end
    elseif name == "key_up" then
      if keyCodeIs(code, {29, 157}) then ctrl = false end
      if keyCodeIs(code, {56, 184}) then alt = false end
      if code == 28 then enter = false end
    end
  end
  return false
end

local function securityWarning()
  draw(0x5A0000, 0xFFFFFF, {
    "AETHERFALL SECURITY WARNING",
    "",
    "WARNING 01: PRIVILEGED SYSTEM ROUTINE",
    "WARNING 02: AUTHORIZED ADMINISTRATORS ONLY",
    "",
    "Press ENTER within 5 seconds to open",
    "the Aetherfall security routine.",
    "No input: continue normal boot."
  })

  local started = computer.uptime()
  while computer.uptime() - started < 5 do
    local name, address, char, code = event.pull(0.1)
    if name == "key_down" and code == 28 then
      return true
    end
  end
  return false
end

local function runSecurityRoutine()
  local path = ROOT .. "/Security/console.lua"
  local chunk, err = loadfile(path)
  if not chunk then
    draw(0x5A0000, 0xFFFFFF, {
      "AETHERFALL SECURITY ROUTINE",
      "",
      "SECURITY CONSOLE NOT INSTALLED",
      tostring(err),
      "",
      "Normal boot will continue."
    })
    event.pull(2)
    return
  end
  local ok, authenticated = xpcall(chunk, debug.traceback)
  if not ok then
    draw(0x5A0000, 0xFFFFFF, {
      "SECURITY ROUTINE ERROR",
      tostring(authenticated),
      "",
      "Normal boot will continue."
    })
    event.pull(2)
    return false
  end
  return authenticated == true
end

-- Warm restart loop: no shutdown, reboot(), EEPROM write or MineOS disk write.
while true do
  draw(0x000817, 0x48A9FF, {
    "AETHER OS  //  AETHERFALL",
    "",
    "AETHERPOSTBIOS  |  POST",
    "[ OK ] GPU component detected",
    "[ OK ] Screen component detected",
    "[ OK ] OpenOS runtime available",
    "",
    "POST-BIOS INFO: CTRL + ALT + ENTER (3x)",
    "Then press ENTER at the security warning.",
    "Security sequence: " .. tostring(readCount()) .. " / 3",
    "",
    "Starting AETHER Kernel..."
  })

  if waitForBootHotkey(3) then
    local count = readCount() + 1
    writeCount(count)
    if count >= 3 then
      if securityWarning() then
        _G.AETHER_ADMIN_AUTHENTICATED = runSecurityRoutine()
      else
        _G.AETHER_ADMIN_AUTHENTICATED = false
      end
      writeCount(0)
    end
  else
    break
  end
end

local ok, err = xpcall(function()
  dofile(ROOT .. "/Kernel/init.lua")
end, debug.traceback)

if not ok then
  draw(0x000817, 0xFF7777, {
    "AETHERPOSTBIOS - BOOT FAILURE",
    tostring(err),
    "",
    "System stopped safely. No EEPROM or MineOS changes."
  })
end
