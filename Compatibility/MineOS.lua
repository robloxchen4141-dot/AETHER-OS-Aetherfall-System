-- AETHER OS MineOS compatibility layer
-- Read-only: never writes to, renames, formats, or installs onto MineOS HDD.
local component = require("component")
local filesystem = require("filesystem")

local Compatibility = {}
local MINEOS_LABEL = "MineOS HDD"
local MINEOS_MOUNT = "/mnt/068" -- confirmed on the user's current OpenOS setup

function Compatibility.findMineOS()
  for address in component.list("filesystem") do
    local proxy = component.proxy(address)
    local label = ""
    pcall(function() label = proxy.getLabel() or "" end)

    if label == MINEOS_LABEL then
      if filesystem.exists(MINEOS_MOUNT .. "/OS.lua") then
        return {
          address = address,
          mount = MINEOS_MOUNT,
          label = label,
          osFile = MINEOS_MOUNT .. "/OS.lua"
        }
      end
      return nil, "MineOS HDD was detected, but " .. MINEOS_MOUNT .. "/OS.lua was not found"
    end
  end
  return nil, "No filesystem labeled '" .. MINEOS_LABEL .. "' was found"
end

function Compatibility.findInstallations()
  local installation = Compatibility.findMineOS()
  if installation then return {installation} end
  return {}
end

function Compatibility.bootMineOS()
  local installation, reason = Compatibility.findMineOS()
  if not installation then return false, reason end

  local chunk, loadError = loadfile(installation.osFile)
  if not chunk then return false, loadError end

  local ok, result = pcall(chunk)
  if not ok then return false, result end
  return true, result
end

function Compatibility.status()
  return {
    api = "OpenOS component/filesystem APIs preserved",
    mineOS = "MineOS HDD detected by label and checked at confirmed mount",
    policy = "Original MineOS disk is read/run in place; no installation or formatting"
  }
end

return Compatibility
