# SY_Hud

HUD for ESX, QBCore, Qbox and standalone servers. Needs only `ox_lib`; it finds the framework by itself (`framework` in `shared/config.lua` overrides that).

Uses these when they run: `pma-voice`; on ESX `esx_status`, `esx_society`, `esx_addonaccount`, `esx_cruisecontrol`; on QBCore `qb-smallresources`, `qb-banking`; on Qbox `qbx_seatbelt`; on both `Renewed-Banking`.

Without a framework, other client scripts fill in the rest: `exports.SY_Hud:SetMoney({ cash = 500 })`, `SetStatus({ hunger = 80 })` and `SetJob('Mechanic')`.

## Install

1. Build the page: `npm install`, then `npm run build`, both in `web/`.
2. Copy this folder into `resources/` as `SY_Hud`. `esx_cruisecontrol` looks for exactly that name. `web/node_modules` can stay behind.
3. In `server.cfg`, stop `esx_hud`, `qb-hud`, `qbx_hud` or any other HUD, and add `ensure SY_Hud` after the framework and its add-ons.

Everything you can change is in `shared/config.lua`. Players open the settings with F4.

## Optional data

- **Postal codes**: add `shared/postals.json` as `[{ "code": "101", "x": 0.0, "y": 0.0 }]`. Without this file the postal tag stays hidden.
- **Nitrous and custom fuel**: read from the vehicle state bags `nitro` and `fuel` (0 to 100). Without `fuel`, GTA's own fuel level is used.

## If the frame does not line up with the map

Adjust `frame` in `shared/config.lua`. The game draws the map and this page draws the frame around it.
