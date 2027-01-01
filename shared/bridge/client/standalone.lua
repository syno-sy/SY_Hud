-- No framework: the HUD shows what the game knows, and other scripts can fill in the rest
---@type HudBridge
local Bridge = {}

local job = ''
local balances = {}

function Bridge.isLoaded()
    return NetworkIsPlayerActive(PlayerId()) and true or false
end

function Bridge.identity()
    return GetPlayerName(PlayerId()), job
end

function Bridge.balances()
    return balances
end

function Bridge.listen(on)
    exports('SetJob', function(label)
        job = tostring(label or '')
        on.name()
    end)

    ---Balances by name, such as { cash = 500, bank = 2000 }. Names left out keep their value.
    exports('SetMoney', function(values)
        for name, amount in pairs(values) do balances[name] = tonumber(amount) end

        on.money()
    end)

    ---Statuses from 0 to 100, such as { hunger = 80, thirst = 60, stress = 0 }
    exports('SetStatus', function(values)
        for name, value in pairs(values) do on.status(name, tonumber(value)) end
    end)

    CreateThread(function()
        while not Bridge.isLoaded() do Wait(500) end

        on.loaded()
    end)
end

return Bridge
