local config = require 'shared.config'

local LEFT <const>, RIGHT <const>, HAZARD <const> = 1, 2, 3
local STATE <const> = 'SY_Hud:signal'

local function addKey(name, description, key, signal)
    lib.addKeybind({
        name = name,
        description = description,
        defaultKey = key,
        onPressed = function()
            if not cache.vehicle or cache.seat ~= -1 or IsNuiFocused() then return end

            local current = Entity(cache.vehicle).state[STATE]

            TriggerServerEvent('SY_Hud:signal', current == signal and 0 or signal)
        end,
    })
end

addKey('hud_signal_left', 'Left turn signal', config.signalKeys.left, LEFT)
addKey('hud_signal_right', 'Right turn signal', config.signalKeys.right, RIGHT)
addKey('hud_signal_hazard', 'Hazard lights', config.signalKeys.hazard, HAZARD)

-- The game does not share indicator lights, so every client that sees the vehicle sets them itself
AddStateBagChangeHandler(STATE, '', function(bagName, _, signal)
    local vehicle = GetEntityFromStateBagName(bagName)
    local deadline = GetGameTimer() + 2000

    while vehicle == 0 and GetGameTimer() < deadline do
        Wait(100)
        vehicle = GetEntityFromStateBagName(bagName)
    end

    if vehicle == 0 then return end

    signal = signal or 0
    SetVehicleIndicatorLights(vehicle, 1, signal & LEFT ~= 0)
    SetVehicleIndicatorLights(vehicle, 0, signal & RIGHT ~= 0)
end)
