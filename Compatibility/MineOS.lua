-- AETHER OS MineOS compatibility discovery layer
-- This module does not replace OpenOS APIs or patch MineOS internals.
local component = require("component")
local filesystem = require("filesystem")

local Compatibility = {}

function Compatibility.findInstallations()
  local found = {}
  for address in component.list("filesystem") do
    local proxy = component.proxy(address)
    local label = ""
    pcall(function() label = proxy.getLabel() or "" end)

    local mount = filesystem.get(address)
    if mount and filesystem.exists(mount .. "/OS.lua") then
      found[#found + 1] = {
        address = address,
        mount = mount,
        label = label,
        osFile = mount .. "/OS.lua"
      }
    end
  end
  return found
end

function Compatibility.status()
  return {
    api = "OpenOS component/filesystem APIs preserved",
    mineOS = "Detection available; full boot integration is not yet implemented"
  }
end

return Compatibility
