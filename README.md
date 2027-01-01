# SY_Hud (Completely written by Claude)

[![SY_Hud in a sports car](https://sy-docs.vercel.app/previews/hud/hud.webp)](https://sy-docs.vercel.app/docs/hud/demo/)

**[Documentation](https://sy-docs.vercel.app/docs/hud/)** | **[Live demo](https://sy-docs.vercel.app/docs/hud/demo/)** | **[Installation](https://sy-docs.vercel.app/docs/hud/installation/)** | **[Configuration](https://sy-docs.vercel.app/docs/hud/configuration/)**

HUD for ESX, QBCore, Qbox and standalone servers. Needs only `ox_lib`; it finds the framework by itself (`framework` in `shared/config.lua` overrides that).

Uses these when they run: `pma-voice`; on ESX `esx_status`, `esx_society`, `esx_addonaccount`, `esx_cruisecontrol`; on QBCore `qb-smallresources`, `qb-banking`; on Qbox `qbx_seatbelt`; on both `Renewed-Banking`.

Without a framework, other client scripts fill in the rest: `exports.SY_Hud:SetMoney({ cash = 500 })`, `SetStatus({ hunger = 80 })` and `SetJob('Mechanic')`.

## Previews

The gauge changes with the vehicle:

| Car | Sports car | Drift |
|:---:|:---:|:---:|
| <img src="https://sy-docs.vercel.app/previews/hud/car.webp" alt="Car gauge" width="240"> | <img src="https://sy-docs.vercel.app/previews/hud/sport.webp" alt="Sports car gauge" width="240"> | <img src="https://sy-docs.vercel.app/previews/hud/drift.webp" alt="Drift gauge" width="240"> |
| **Police** | **Motorcycle** | **Bicycle** |
| <img src="https://sy-docs.vercel.app/previews/hud/police.webp" alt="Police gauge" width="240"> | <img src="https://sy-docs.vercel.app/previews/hud/motorcycle.webp" alt="Motorcycle gauge" width="240"> | <img src="https://sy-docs.vercel.app/previews/hud/bicycle.webp" alt="Bicycle gauge" width="240"> |
| **Boat** | **Helicopter** | **Plane** |
| <img src="https://sy-docs.vercel.app/previews/hud/boat.webp" alt="Boat gauge" width="240"> | <img src="https://sy-docs.vercel.app/previews/hud/helicopter.webp" alt="Helicopter gauge" width="240"> | <img src="https://sy-docs.vercel.app/previews/hud/plane.webp" alt="Plane gauge" width="240"> |

Square info bar and hotkeys, and light glass:

![Square info bar](https://sy-docs.vercel.app/previews/hud/square.webp)
![Light glass](https://sy-docs.vercel.app/previews/hud/light.webp)

Settings menu:

![Settings menu](https://sy-docs.vercel.app/previews/hud/settings.webp)

## Install

1. Download `SY_Hud.zip` from the Releases page. If you use the source instead, build the page first: `npm install`, then `npm run build`, both in `web/`.
2. Put the `SY_Hud` folder into `resources/` and keep its name. `esx_cruisecontrol` looks for exactly that name.
3. In `server.cfg`, stop `esx_hud`, `qb-hud`, `qbx_hud` or any other HUD, and add `ensure SY_Hud` after the framework and its add-ons.

Everything you can change is in `shared/config.lua`. Players open the settings with F4.

## Optional data

- **Postal codes**: add `shared/postals.json` as `[{ "code": "101", "x": 0.0, "y": 0.0 }]`. Without this file the postal tag stays hidden.
- **Nitrous and custom fuel**: read from the vehicle state bags `nitro` and `fuel` (0 to 100). Without `fuel`, GTA's own fuel level is used.

## If the frame does not line up with the map

Adjust `frame` in `shared/config.lua`. The game draws the map and this page draws the frame around it.

## Make a release

In `web/`, `npm run release -- patch` (or `minor`, `major`) shows the next version. With `--apply` it writes the version to `fxmanifest.lua`, commits and tags it, without pushing. Then push both:

```
git push --atomic origin main v1.2.3
```

GitHub tests and builds the HUD, and publishes the release with `SY_Hud.zip`. To retry a failed release, run the workflow by hand with the existing tag.
