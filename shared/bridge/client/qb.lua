-- QBCore and Qbox: the same player data and events, only the way to ask for the data differs
local qbox = require 'shared.framework' == 'qbox'
local core = not qbox and exports['qb-core']:GetCoreObject()

---@type HudBridge
local Bridge = {}

local function read()
    return (qbox and exports.qbx_core:GetPlayerData() or core and core.Functions.GetPlayerData()) or {}
end

local data = read()

function Bridge.isLoaded()
    return LocalPlayer.state.isLoggedIn == true
end

function Bridge.identity()
    local char = data.charinfo
    local job = data.job
    local label = job and job.label or ''
    local grade = job and job.grade and job.grade.name

    if grade and job.name ~= 'unemployed' then
        label = ('%s - %s'):format(label, grade)
    end

    return char and ('%s %s'):format(char.firstname, char.lastname) or '', label
end

function Bridge.balances()
    return data.money or {}
end

function Bridge.listen(on)
    local function sendStatus()
        for name, value in pairs(data.metadata or {}) do
            if type(value) == 'number' then on.status(name, value) end
        end
    end

    local function replace(new)
        local old = data.job

        data = new
        on.money()
        on.name()
        sendStatus()

        -- Asks the server for the society balance, so only when it can have changed
        if not old or not new.job or old.name ~= new.job.name or old.isboss ~= new.job.isboss then
            on.job()
        end
    end

    RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
        data = read()
        sendStatus()
        on.loaded()
    end)

    RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
        data = {}
        on.unloaded()
    end)

    -- Qbox and older QBCore send everything on each change
    RegisterNetEvent('QBCore:Player:SetPlayerData', replace)

    -- Newer QBCore sends one field; 'all' also arrives through the event above
    RegisterNetEvent('QBCore:Client:OnPlayerUpdated', function(key, value)
        if key == 'all' or not key then return end

        local new = {}

        for name, old in pairs(data) do new[name] = old end

        new[key] = value
        replace(new)
    end)

    RegisterNetEvent('hud:client:UpdateNeeds', function(hunger, thirst)
        on.status('hunger', hunger)
        on.status('thirst', thirst)
    end)

    RegisterNetEvent('hud:client:UpdateStress', function(stress)
        on.status('stress', stress)
    end)

    sendStatus()
end

return Bridge
