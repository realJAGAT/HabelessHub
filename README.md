# Habeless Hub

Professional Roblox LuaU hub for **Blox Fruits only**.

## Architecture

- `main.luau` — root loader
- `Games/BloxFruits.luau` — controller/UI bootstrap and maintenance gate
- `Utils/BloxFruits/Module.luau` — backend automation brain
- `Utils/BloxFruits/GameModules/*` — quest and guide data modules
- `Library/main.luau` — modular UI library abstraction
- `Translator/BloxFruits/*.json` — localization files
- `Utils/BloxFruits/Codes.json` — redeemable codes source

## Execution Pipeline

`main.luau` → `Library/main.luau` → `Games/BloxFruits.luau` → `Utils/BloxFruits/Module.luau` → `GameModules` → automation.

## Branding

All components use **Habeless Hub** branding.
