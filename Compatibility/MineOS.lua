-- AETHER OS MineOS compatibility layer
-- Authenticated, read-only access to the existing MineOS installation.
-- This module never modifies, formats, renames, or installs onto the MineOS disk.

local component = require("component")
local filesystem = require("filesystem")

local Compatibility = {}
local MINEOS_LABEL = "MineOS HDD"
local MINEOS_MOUNT = "/mnt/068" -- verified mount on the current test computer

local function isAdmin()
  return _G.AETHER_ADMIN_AUTHENTICATED == true
end

function Compatibility.isAdmin()
  return isAdmin()
end

function Compatibility.findMineOS()
  if not isAdmin() then
    return nil, "ACCESS DENIED: Aetherfall admin authentication required"
  end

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
          osFile = MINEOS_MOUNT .. "/OS.lua",
          readOnly = true
        }
      end
      return nil, "MineOS HDD detected, but " .. MINEOS_MOUNT .. "/OS.lua was not found"
    end
  end

  return nil, "No filesystem labeled '" .. MINEOS_LABEL .. "' was found"
end

function Compatibility.findInstallations()
  local installation = Compatibility.findMineOS()
  if installation then return {installation} end
  return {}
end

function Compatibility.status()
  if not isAdmin() then
    return {
      authenticated = false,
      mineOS = "ACCESS DENIED",
      policy = "Authenticate through AETHERPOSTBIOS first"
    }
  end

  local installation, reason = Compatibility.findMineOS()
  return {
    authenticated = true,
    mineOS = installation and "CONNECTED" or "NOT FOUND",
    mount = installation and installation.mount or nil,
    reason = reason,
    policy = "Authenticated read-only access; MineOS files and accounts are preserved"
  }
end


-- Start MineOS through AETHERPOSTBIOS instead of the removed MineOS EFI.
-- The MineOS OS.lua must first be patched with patch-mineos.lua.
function Compatibility.bootMineOS()
  if not isAdmin() then
    return false, "ACCESS DENIED: Aetherfall admin authentication required"
  end

  local installation, reason = Compatibility.findMineOS()
  if not installation then return false, reason end

  local file, openReason = io.open(installation.osFile, "rb")
  if not file then return false, "Cannot read MineOS OS.lua: " .. tostring(openReason) end
  local source = file:read("*a")
  file:close()

  if not source:find("AETHER_MINEOS_BOOT_PROXY", 1, true) then
    return false, "MineOS OS.lua is not AETHER-patched. Run Compatibility/patch-mineos.lua first."
  end

  local chunk, loadError = loadfile(installation.osFile)
  if not chunk then return false, "MineOS syntax/load error: " .. tostring(loadError) end

  local ok, result = xpcall(chunk, debug.traceback)
  if not ok then return false, result end
  return true, result
end

return Compatibility
