-- AETHER OS installer helper
-- Run from OpenOS. Creates the project layout without touching EEPROM,
-- existing operating systems, or user files.
local filesystem = require("filesystem")

local root = "/home/AETHER-OS"
local directories = {
  "AETHERPOSTBIOS", "Kernel", "Drivers", "Compatibility",
  "Desktop", "Applications", "System", "Recovery"
}

for _, directory in ipairs(directories) do
  local path = root .. "/" .. directory
  if not filesystem.exists(path) then
    local ok, reason = filesystem.makeDirectory(path)
    if not ok then error("Cannot create " .. path .. ": " .. tostring(reason)) end
  end
end

print("AETHER OS directory layout is ready.")
print("No EEPROM, MineOS disk, or user files were modified.")
print("Project files must be downloaded/copied into " .. root)
