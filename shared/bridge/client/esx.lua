local ESX = exports.es_extended:getSharedObject()

---@class HudBridge
local Bridge = {}

local data = ESX.PlayerData or {}

function Bridge.isLoaded()
    return ESX.PlayerLoaded == true
end

---@return string name, string job
function Bridge.identity()
    local job = data.job
    local label = job and job.label or ''

    if job and job.name ~= 'unemployed' and job.grade_label and job.grade_label ~= '' then
        label = ('%s - %s'):format(job.label, job.grade_label)
    end

    return data.name or '', label
end

---@return table<string, number>
function Bridge.balances()
    local balances = {}

    for i = 1, #(data.accounts or {}) do
        local account = data.accounts[i]
        balances[account.name] = account.money
    end

    return balances
end

---@param on { loaded: fun(), unloaded: fun(), money: fun(), job: fun(), name: fun(), status: fun(name: string, value: number) }
function Bridge.listen(on)
    AddEventHandler('esx:setPlayerData', function(key, value)
        if GetInvokingResource() ~= 'es_extended' then return end

        data[key] = value

        if key == 'accounts' then
            on.money()
        elseif key == 'job' then
            on.job()
        elseif key == 'name' then
            on.name()
        end
    end)

    RegisterNetEvent('esx:playerLoaded', function(xPlayer)
        data = xPlayer

        -- es_extended sets the ped once the player is in the world
        while not data.ped or not DoesEntityExist(data.ped) do Wait(100) end

        on.loaded()
    end)

    RegisterNetEvent('esx:onPlayerLogout', function()
        data = {}
        on.unloaded()
    end)

    AddEventHandler('esx_status:onTick', function(statuses)
        for i = 1, #statuses do
            on.status(statuses[i].name, statuses[i].percent)
        end
    end)
end

return Bridge
