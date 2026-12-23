-- AETHERPOSTBIOS per-machine firmware preflight
-- Read-only: this script does not change EEPROMs, boot settings, or disks.

local component = require("component")
local computer = require("computer")
local filesystem = require("filesystem")

print("=== AETHERPOSTBIOS FIRMWARE PREFLIGHT ===")
print("Boot address: " .. tostring(computer.getBootAddress()))
print("")

local count = 0
for address in component.list("eeprom") do
  count = count + 1
  local eeprom = component.proxy(address)
  local code = eeprom.get() or ""
  local data = eeprom.getData() or ""
  print("EEPROM " .. count)
  print("Address: " .. tostring(address))
  print("Label: " .. tostring(eeprom.getLabel()))
  print("Code bytes: " .. tostring(#code))
  print("Data bytes: " .. tostring(#data))
  local ok, size = pcall(function() return eeprom.getSize() end)
  if ok then print("Code capacity: " .. tostring(size)) end
  print("")
end

if count == 0 then
  print("WARNING: No EEPROM component detected.")
end

print("=== FILESYSTEMS ===")
for address in component.list("filesystem") do
  local fs = component.proxy(address)
  local ok, label = pcall(function() return fs.getLabel() end)
  if not ok then label = "unknown" end
  local mount = "not mounted / mount unknown"
  local mountsOk, mounts = pcall(function() return filesystem.mounts() end)
  if mountsOk and type(mounts) == "table" then
    for path, proxy in pairs(mounts) do
      if type(proxy) == "table" and proxy.address == address then
        mount = tostring(path)
      elseif type(proxy) == "string" and proxy == address then
        mount = tostring(path)
      end
    end
  end
  print("Label: " .. tostring(label))
  print("Address: " .. tostring(address))
  print("Mount: " .. mount)
end

print("")
print("READ-ONLY CHECK COMPLETE. No changes were made.")
