-- AETHER OS - MineOS startup inspector
-- Read-only inspection. This script never changes the MineOS disk.
local root = "/mnt/068"
local osPath = root .. "/OS.lua"

local function read(path)
  local file, reason = io.open(path, "r")
  if not file then return nil, reason end
  local data = file:read("*a")
  file:close()
  return data
end

local source, reason = read(osPath)
if not source then
  io.write("[AETHER INSPECT] Cannot read " .. osPath .. ": " .. tostring(reason) .. "\n")
  return
end

io.write("=== AETHER / MINEOS READ-ONLY INSPECTION ===\n")
io.write("OS.lua bytes: " .. tostring(#source) .. "\n")
io.write("Lua runtime: " .. tostring(_VERSION) .. "\n")
io.write("=== OS.lua first 100 lines ===\n")

local lineNumber = 0
for line in (source .. "\n"):gmatch("(.-)\n") do
  lineNumber = lineNumber + 1
  if lineNumber <= 100 then
    io.write(string.format("%03d | %s\n", lineNumber, line))
  end
end

io.write("=== Startup-related references ===\n")
local patterns = {"require%s*%(", "dofile%s*%(", "loadfile%s*%(", "component%.", "computer%.", "event%.", "filesystem%."}
for _, pattern in ipairs(patterns) do
  local found = false
  lineNumber = 0
  for line in (source .. "\n"):gmatch("(.-)\n") do
    lineNumber = lineNumber + 1
    if line:match(pattern) then
      if not found then io.write("-- " .. pattern .. " --\n") end
      found = true
      io.write(string.format("%03d | %s\n", lineNumber, line))
    end
  end
  if not found then io.write("-- " .. pattern .. ": none --\n") end
end

io.write("=== Required library files ===\n")
local libraries = {"Paths.lua", "Component.lua", "Filesystem.lua", "Event.lua", "Screen.lua", "GUI.lua", "System.lua"}
for _, name in ipairs(libraries) do
  local path = root .. "/Libraries/" .. name
  local data = read(path)
  io.write(name .. ": " .. (data and (tostring(#data) .. " bytes") or "MISSING") .. "\n")
end

io.write("=== END: no files were modified ===\n")
