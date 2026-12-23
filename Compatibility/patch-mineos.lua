-- AETHER OS - MineOS EFI replacement patcher
-- Run from OpenOS. Keeps a byte-for-byte backup before changing OS.lua.

local component = require("component")
local target = "/mnt/068/OS.lua"
local backup = "/mnt/068/OS.lua.aether-original"
local expected = 'local bootFilesystemProxy = component.proxy(component.invoke(component.list("eeprom")(), "getData"))'

local function readAll(path)
  local file, reason = io.open(path, "rb")
  if not file then return nil, reason end
  local data = file:read("*a")
  file:close()
  return data
end

local source, reason = readAll(target)
if not source then error("Cannot read MineOS OS.lua: " .. tostring(reason)) end

if source:find("AETHER_MINEOS_BOOT_PROXY", 1, true) then
  print("[AETHER] MineOS OS.lua is already patched.")
  return true
end

local startPos, endPos = source:find(expected, 1, true)
if not startPos then
  error("Unsupported MineOS OS.lua layout: expected boot handoff line not found; no changes made.")
end
if source:find(expected, endPos + 1, true) then
  error("Unsupported MineOS OS.lua layout: boot handoff line occurs more than once; no changes made.")
end

local replacement = [=[
-- AETHER_MINEOS_BOOT_PROXY
-- The original MineOS EFI supplied the boot filesystem through EEPROM data.
-- AETHERPOSTBIOS replaces that handoff by locating the MineOS HDD by label.
local bootFilesystemProxy
local bootFilesystemAddress
for address in component.list("filesystem") do
  local proxy = component.proxy(address)
  local ok, label = pcall(proxy.getLabel)
  if ok and label == "MineOS HDD" then
    bootFilesystemProxy = proxy
    bootFilesystemAddress = address
    break
  end
end
if not bootFilesystemProxy then
  error("AETHER MineOS loader: filesystem labeled 'MineOS HDD' not found")
end
if not bootFilesystemProxy.exists("/OS.lua") then
  error("AETHER MineOS loader: /OS.lua missing on MineOS HDD")
end
]=]
local patched = source:sub(1, startPos - 1) .. replacement .. source:sub(endPos + 1)

local existingBackup = readAll(backup)
if not existingBackup then
  local backupFile, backupReason = io.open(backup, "wb")
  if not backupFile then error("Cannot create original backup: " .. tostring(backupReason)) end
  backupFile:write(source)
  backupFile:close()
  print("[AETHER] Original saved to " .. backup)
else
  print("[AETHER] Existing original backup preserved.")
end

local output, writeReason = io.open(target, "wb")
if not output then error("Cannot write patched OS.lua: " .. tostring(writeReason)) end
output:write(patched)
output:close()

local chunk, syntaxError = loadfile(target)
if not chunk then
  local restore = io.open(target, "wb")
  if restore then restore:write(source); restore:close() end
  error("Patched MineOS failed syntax check; original restored: " .. tostring(syntaxError))
end

print("[AETHER] MineOS OS.lua patched successfully.")
print("[AETHER] EFI EEPROM handoff replaced with MineOS HDD label lookup.")
print("[AETHER] Backup: " .. backup)
return true
