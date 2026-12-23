-- AETHER OS MineOS compatibility discovery layer
-- Read-only discovery and launch; never writes to the MineOS HDD.
local component = require("component")
local filesystem = require("filesystem")

local Compatibility = {}

local function mountedFilesystems()
  local mounts = {}
  for address, mountPoint in filesystem.mounts() do
    mounts[address] = mountPoint
  end
  return mounts
end

function Compatibility.findInstallations()
  local found = {}
  local mounts = mountedFilesystems()

  for address in component.list("filesystem") do
    local proxy = component.proxy(address)
    local label = ""
    pcall(function() label = proxy.getLabel() or "" end)

    local mount = mounts[address]
    if mount and filesystem.exists(mount .. "/OS.lua") then
      found[#found + 1] = {
        address = address,
        mount = mount,
        label = label,
        osFile = mount .. "/OS.lua"
      }
    end
  end

  table.sort(found, function(a, b)
    if a.label ~= b.label then
      if a.label == "MineOS HDD" then return true end
      if b.label == "MineOS HDD" then return false end
      return a.label < b.label
    end
    return a.address < b.address
  end)

  return found
end

function Compatibility.findMineOS()
  local installations = Compatibility.findInstallations()
  for _, installation in ipairs(installations) do
    if installation.label == "MineOS HDD" then
      return installation
    end
  end
  return nil, "No filesystem labeled 'MineOS HDD' with OS.lua was found"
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
    mineOS = "MineOS HDD discovery and non-destructive launch available",
    policy = "Original MineOS disk is read/run in place; no installation or formatting"
  }
end

return Compatibility
