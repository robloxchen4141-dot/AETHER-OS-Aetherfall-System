# AETHER OS — Aetherfall

A modular Lua operating-system project for OpenComputers Rebooted 1.21.1.

## Identity

- OS: **AETHER OS — Aetherfall**
- Firmware identity: **AETHERPOSTBIOS**
- Graphics architecture: **AethertxV12**
- Theme: midnight navy, dark blue and ice blue
- Animation goal: 60 FPS best-effort

## Modules currently in the repository

- `AETHERPOSTBIOS/main.lua` — software POST and kernel launcher.
- `Kernel/init.lua` — kernel startup and module loading.
- `Drivers/AethertxV12.lua` — back buffer and dirty-cell renderer.
- `Compatibility/MineOS.lua` — MineOS disk discovery.
- `Desktop/main.lua` — first Aetherfall desktop shell.
- `System/shell.lua` — basic command shell.
- `Recovery/diagnostics.lua` — hardware diagnostics.
- `Installer/install.lua` — creates the directory layout.

## Important compatibility and hardware notes

This is an early development build, not a finished replacement for OpenOS or MineOS.
The compatibility adapter can start a compatible MineOS OS.lua through AETHERPOSTBIOS by redirecting MineOS's boot-filesystem lookup in memory. It does not patch or write to the MineOS HDD. The adapter checks for the expected MineOS startup expression and stops safely if the installed version differs.
The normal OpenComputers component APIs are left intact.

Standard OpenComputers GPUs draw character cells, not arbitrary physical pixels.
AethertxV12 currently provides per-cell drawing, color fills, a back buffer and
dirty-cell updates. 60 FPS is a target, not a guaranteed refresh rate.

AETHERPOSTBIOS is currently a Lua software boot stage launched from OpenOS.
It does not flash, erase or modify the EEPROM. Do not rename or overwrite the
EEPROM program until a separately tested firmware image and recovery procedure exist.

## Manual installation

Create the folders first:

```sh
mkdir -p /home/AETHER-OS/AETHERPOSTBIOS
mkdir -p /home/AETHER-OS/Kernel
mkdir -p /home/AETHER-OS/Drivers
mkdir -p /home/AETHER-OS/Compatibility
mkdir -p /home/AETHER-OS/Desktop
mkdir -p /home/AETHER-OS/Applications
mkdir -p /home/AETHER-OS/System
mkdir -p /home/AETHER-OS/Recovery
```

Download each file using OpenOS `wget -f` (the raw URLs follow the same
repository path):

```sh
wget -f https://raw.githubusercontent.com/robloxchen4141-dot/AETHER-OS-Aetherfall-System/main/AETHERPOSTBIOS/main.lua /home/AETHER-OS/AETHERPOSTBIOS/main.lua
wget -f https://raw.githubusercontent.com/robloxchen4141-dot/AETHER-OS-Aetherfall-System/main/Kernel/init.lua /home/AETHER-OS/Kernel/init.lua
wget -f https://raw.githubusercontent.com/robloxchen4141-dot/AETHER-OS-Aetherfall-System/main/Drivers/AethertxV12.lua /home/AETHER-OS/Drivers/AethertxV12.lua
wget -f https://raw.githubusercontent.com/robloxchen4141-dot/AETHER-OS-Aetherfall-System/main/Compatibility/MineOS.lua /home/AETHER-OS/Compatibility/MineOS.lua
wget -f https://raw.githubusercontent.com/robloxchen4141-dot/AETHER-OS-Aetherfall-System/main/Desktop/main.lua /home/AETHER-OS/Desktop/main.lua
wget -f https://raw.githubusercontent.com/robloxchen4141-dot/AETHER-OS-Aetherfall-System/main/System/shell.lua /home/AETHER-OS/System/shell.lua
wget -f https://raw.githubusercontent.com/robloxchen4141-dot/AETHER-OS-Aetherfall-System/main/Recovery/diagnostics.lua /home/AETHER-OS/Recovery/diagnostics.lua
```

Start the software POST from OpenOS:

```sh
lua /home/AETHER-OS/AETHERPOSTBIOS/main.lua
```

Close the desktop with **Q**.

## Project status

**0.1.0 — initial system scaffold.** Test on a separate OpenComputers computer
or disk first. No existing MineOS data or EEPROM is modified by these modules.
