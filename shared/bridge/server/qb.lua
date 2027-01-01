local qbox = require 'shared.framework' == 'qbox'
local core = not qbox and exports['qb-core']:GetCoreObject()

---@type HudServerBridge
local Bridge = {}

function Bridge.societyAccount(playerId)
    local player

    if qbox then
        player = exports.qbx_core:GetPlayer(playerId)
    else
        player = core.Functions.GetPlayer(playerId)
    end

    local job = player and player.PlayerData.job

    return job and job.isboss and job.name or nil
end

function Bridge.balance(account)
    if GetResourceState('Renewed-Banking') == 'started' then
        return exports['Renewed-Banking']:getAccountMoney(account) or false
    end

    if GetResourceState('qb-banking') == 'started' then
        local found = exports['qb-banking']:GetAccount(account)

        return found and found.account_balance or false
    end

    return false
end

---Neither banking script tells others about a change, so look now and then. Both answer from memory.
function Bridge.listen(changed)
    CreateThread(function()
        while true do
            Wait(5000)
            changed()
        end
    end)
end

return Bridge
