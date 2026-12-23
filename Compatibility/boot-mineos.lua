-- AETHER OS - MineOS launcher
-- Run from OpenOS: lua /home/AETHER-OS/Compatibility/boot-mineos.lua
-- This launcher does not write to the MineOS HDD.

local root = "/home/AETHER-OS"
local compatibility = dofile(root .. "/Compatibility/MineOS.lua")

print("=== AETHER OS / MINEOS BOOT ===")
local installation, reason = compatibility.findMineOS()
if not installation then
  io.stderr:write("MINEOS NOT FOUND: " .. tostring(reason) .. "\n")
  return
end

print("Drive: " .. tostring(installation.label))
print("Mount: " .. tostring(installation.mount))
print("OS:    " .. tostring(installation.osFile))
print("Starting original MineOS without copying files...")

local ok, result = compatibility.bootMineOS()
if not ok then
  io.stderr:write("\nMINEOS BOOT ERROR\n" .. tostring(result) .. "\n")
  io.stderr:write("AETHER OS and the MineOS HDD were not modified.\n")
end
