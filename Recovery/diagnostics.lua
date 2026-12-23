-- AETHER OS safe diagnostics
local component = require("component")
local Diagnostics = {}

function Diagnostics.run()
  local report = {
    gpu = component.list("gpu")() ~= nil,
    screen = component.list("screen")() ~= nil,
    keyboard = component.list("keyboard")() ~= nil,
    internet = component.list("internet")() ~= nil,
    filesystems = {}
  }

  for address in component.list("filesystem") do
    local proxy = component.proxy(address)
    local label = "unknown"
    pcall(function() label = proxy.getLabel() or "unlabelled" end)
    report.filesystems[#report.filesystems + 1] = {
      address = address, label = label
    }
  end

  return report
end

return Diagnostics
