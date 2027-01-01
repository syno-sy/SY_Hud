local Nui = {}

local sent = {}

---Sends a value to the page, skipping whatever it already has.
---@param action string A key of `hud` in web/src/lib/state.svelte.ts
---@param data any
function Nui.send(action, data)
    if type(data) ~= 'table' then
        if sent[action] == data then return end

        sent[action] = data

        return SendNUIMessage({ action = action, data = data })
    end

    local known = sent[action] or {}
    local changed

    for key, value in pairs(data) do
        if known[key] ~= value then
            known[key] = value
            changed = changed or {}
            changed[key] = value
        end
    end

    sent[action] = known

    if changed then
        SendNUIMessage({ action = action, data = changed })
    end
end

---The page has reloaded and knows nothing: send everything again.
function Nui.reset()
    sent = {}
end

return Nui
