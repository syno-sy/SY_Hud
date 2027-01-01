# HUD web UI

Svelte 5 + Vite + TypeScript.

- `npm run dev`: opens the HUD over a test background with a test panel
- `npm run build`: writes `dist/`, which is what the FiveM resource will load
- `npm run build:demo -- <folder>`: writes the page with the test panel into `<folder>`, for the live demo in the docs. It empties that folder first.
- `npm run check` and `npm test`: type check and tests
- `npm run test:lua`: runs the Lua files against a mocked game

## Talking to Lua

Lua sends `SendNUIMessage({ action = 'vehicle', data = { speed = 87.0, rpm = 0.6 } })`.
The valid actions and fields are the keys in `src/lib/state.svelte.ts`. Tables are merged, so send only what changed.

The UI calls these NUI callbacks:

| Callback | When |
| --- | --- |
| `ready` | The page has loaded. Send everything once. |
| `settings` | At start and after each change, with all settings. |
| `closeSettings` | The player closed the menu. Release NUI focus. |

Panel blur is drawn by `src/lib/blur.ts` from the live game picture. `npm run dev` uses the test background instead.
