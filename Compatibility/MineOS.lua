-- AETHER OS MineOS compatibility adapter
-- Starts the existing MineOS OS.lua through AETHERPOSTBIOS.
-- The MineOS HDD is not patched or written to: the boot-address adjustment
-- is made in memory only, and the original OS.lua remains unchanged.

local component = require("component")
local filesystem = require("filesystem")

local Compatibility = {}
local MINEOS_LABEL = "MineOS HDD"
local MINEOS_MOUNT = "/mnt/068"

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
      local osPath = MINEOS_MOUNT .. "/OS.lua"
      if filesystem.exists(osPath) then
        return {
          address = address,
          mount = MINEOS_MOUNT,
          label = label,
          osFile = osPath,
          readOnly = true
        }
      end
      return nil, "MineOS HDD found, but " .. osPath .. " is unavailable"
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
    policy = "AETHER adapter; original MineOS files are not modified"
  }
end

-- The upstream MineOS OS.lua obtains its boot drive from EEPROM getData().
-- We replace only that one expression in the source buffer before loading it,
-- pointing MineOS at its own HDD. No file on the MineOS HDD is changed.
function Compatibility.bootMineOS()
  if not isAdmin() then
    return false, "ACCESS DENIED: Aetherfall admin authentication required"
  end

  local installation, reason = Compatibility.findMineOS()
  if not installation then return false, reason end

  local file, openReason = io.open(installation.osFile, "rb")
  if not file then
    return false, "Cannot read MineOS OS.lua: " .. tostring(openReason)
  end

  local source = file:read("*a")
  file:close()

  if type(source) ~= "string" or #source < 1000 then
    return false, "MineOS OS.lua is empty or unexpectedly small"
  end

  local original = 'local bootFilesystemProxy = component.proxy(component.invoke(component.list("eeprom")(), "getData"))'
  local first = source:find(original, 1, true)
  if not first then
    return false, "Unsupported MineOS OS.lua: expected boot-filesystem initialization was not found. No files were changed."
  end
  if source:find(original, first + #original, true) then
    return false, "Unsupported MineOS OS.lua: boot-filesystem initialization is ambiguous. No files were changed."
  end

  local replacement = "local bootFilesystemProxy = component.proxy(" .. string.format("%q", installation.address) .. ")"
  local adapted = source:sub(1, first - 1) .. replacement .. source:sub(first + #original)

  local chunk, loadError = load(adapted, "@" .. installation.osFile, "t", _G)
  if not chunk then
    return false, "MineOS syntax error: " .. tostring(loadError)
  end

  -- MineOS owns the foreground after this call and runs its normal desktop loop.
  local ok, result = xpcall(chunk, debug.traceback)
  if not ok then
    return false, tostring(result)
  end

  return true, result
end

return Compatibility
