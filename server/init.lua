local Bridge = require 'shared.bridge'

-- Bosses with the HUD open: [player id] = { account, balance } as last sent
local watchers = {}

-- Who may see a balance is decided here only, never from what the client says
lib.callback.register('SY_Hud:getSociety', function(playerId)
    local account = Bridge.societyAccount(playerId)
    local balance = account and Bridge.balance(account) or false

    watchers[playerId] = account and { account = account, balance = balance } or nil

    return balance
end)

Bridge.listen(function(changed)
    for playerId, watcher in pairs(watchers) do
        if not changed or watcher.account == changed then
            if Bridge.societyAccount(playerId) == watcher.account then
                local balance = Bridge.balance(watcher.account)

                if balance ~= watcher.balance then
                    watcher.balance = balance
                    TriggerClientEvent('SY_Hud:society', playerId, balance)
                end
            else
                watchers[playerId] = nil
            end
        end
    end
end)

CreateThread(function()
    local online

    while true do
        local count = #GetPlayers()

        if count ~= online then
            online = count
            GlobalState['SY_Hud:online'] = count
        end

        Wait(5000)
    end
end)

AddEventHandler('playerDropped', function()
    watchers[source] = nil
end)

RegisterNetEvent('SY_Hud:signal', function(signal)
    if signal ~= 0 and signal ~= 1 and signal ~= 2 and signal ~= 3 then return end

    local ped = GetPlayerPed(source)
    local vehicle = GetVehiclePedIsIn(ped, false)

    if vehicle == 0 or GetPedInVehicleSeat(vehicle, -1) ~= ped then return end

    Entity(vehicle).state:set('SY_Hud:signal', signal, true)
end)
