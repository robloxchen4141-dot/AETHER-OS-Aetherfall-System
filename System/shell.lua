-- AETHER OS command shell prototype
local computer = require("computer")
local Shell = {}

local commands = {
  help = "Show commands",
  about = "Show AETHER OS information",
  uptime = "Show system uptime",
  hardware = "List detected components",
  mineos = "Find MineOS installations",
  exit = "Exit the shell"
}

function Shell.run()
  print("AETHER OS Aetherfall Shell 0.1.0")
  print("Type 'help' for commands.")
  while true do
    io.write("aether> ")
    local line = io.read()
    if not line then return end
    local cmd = line:match("^%s*(.-)%s*$"):lower()

    if cmd == "help" then
      for name, description in pairs(commands) do
        print(name .. " - " .. description)
      end
    elseif cmd == "about" then
      print("AETHER OS / Aetherfall / 0.1.0")
      print("Firmware identity: AETHERPOSTBIOS")
      print("Graphics identity: AethertxV12")
    elseif cmd == "uptime" then
      print(string.format("%.1f seconds", computer.uptime()))
    elseif cmd == "hardware" then
      for address, kind in require("component").list() do
        print(kind .. "  " .. address)
      end
    elseif cmd == "mineos" then
      local compat = dofile("/home/AETHER-OS/Compatibility/MineOS.lua")
      local found = compat.findInstallations()
      if #found == 0 then print("No MineOS installation found.")
      else
        for _, item in ipairs(found) do
          print(item.label .. " | " .. item.mount .. " | " .. item.address)
        end
      end
    elseif cmd == "exit" then
      return
    elseif cmd ~= "" then
      print("Unknown command. Type help.")
    end
  end
end

return Shell
