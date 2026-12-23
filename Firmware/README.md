# AETHERPOSTBIOS firmware deployment

A GitHub repository cannot make a BIOS execute on a computer by itself. Each OpenComputers machine has its own EEPROM, so each machine must be checked and provisioned locally.

## Current deployment status

- `AETHERPOSTBIOS/main.lua` is currently an OpenOS-stage POST program. It uses OpenOS libraries and is not standalone EEPROM firmware.
- Do not copy that file directly into the EEPROM.
- Do not overwrite an EEPROM until its current code and data have been backed up and the target boot filesystem has been identified.
- MineOS HDD is not a target for firmware installation and must not be formatted or modified.

## Per-machine preflight

Run:

```sh
lua /home/AETHER-OS/Firmware/check.lua
```

This reports EEPROM capacity, current code length, EEPROM label, boot address and filesystem labels/mounts. It does not write to EEPROM or disks.

After the report is reviewed, a machine-specific installer can be prepared. The final firmware must be standalone and compatible with the exact OpenComputers firmware environment; it must not assume OpenOS's `require`, `filesystem`, or `event` libraries exist before OpenOS boots.

## Multi-PC rollout

1. Download the same checked release from this repository on each PC.
2. Run the preflight on that PC.
3. Back up that PC's EEPROM code and data to its own Recovery directory.
4. Install only a verified standalone firmware build that fits that EEPROM.
5. Test recovery/rollback before relying on automatic boot.

A shared GitHub release can distribute the same firmware, but each physical/virtual PC still needs a local EEPROM installation.
