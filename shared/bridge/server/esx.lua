local config = require 'shared.config'
local ESX = exports.es_extended:getSharedObject()

---@class HudServerBridge
local Bridge = {}

---The society account this player may see, or nil
---@param playerId number
---@return string?
function Bridge.societyAccount(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    local job = xPlayer and xPlayer.getJob()

    if not job or not config.bossGrades[job.grade_name] then return end
    if GetResourceState('esx_society') ~= 'started' then return end

    local society = exports.esx_society:GetSociety(job.name)

    return society and society.account
end

---@param account string
---@return number | false
function Bridge.balance(account)
    local balance = false

    TriggerEvent('esx_addonaccount:getSharedAccount', account, function(shared)
        balance = shared and shared.money or false
    end)

    return balance
end

---@param changed fun(account?: string) Without an account: any of them may have changed
function Bridge.listen(changed)
    local function onMoney(account, _, owner)
        if not owner then changed(account) end
    end

    AddEventHandler('esx_addonaccount:addMoney', onMoney)
    AddEventHandler('esx_addonaccount:removeMoney', onMoney)
    AddEventHandler('esx_addonaccount:setMoney', onMoney)
end

return Bridge
