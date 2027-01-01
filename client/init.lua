local config = require 'shared.config'
local Bridge = require 'shared.bridge'
local Nui = require 'client.nui'
local Player = require 'client.player'
local Vehicle = require 'client.vehicle'
local Minimap = require 'client.minimap'
local Marker = require 'client.marker'

require 'client.signals'

local REFRESH = { ['Real time'] = 50, Balanced = 100, Low = 200 }

local loaded = Bridge.isLoaded()
local paused = false
local idle = false
local settingsOpen = false
local settings -- sent by the page once it has loaded

local function hudVisible()
    return loaded and not paused and settings ~= nil
end

local function refresh()
    local visible = hudVisible()
    local inVehicle = cache.vehicle and true or false
    local covered = settingsOpen or (settings and (settings.cinematic or (settings.hideIdle and idle)))

    Nui.send('visible', visible)
    Nui.send('inVehicle', inVehicle)
    Nui.send('idle', idle)
    Minimap.show(visible and not covered and (inVehicle or settings.mapOnFoot) or false, settings)
end

local function setSettingsOpen(open)
    if open == settingsOpen then return end

    settingsOpen = open
    SetNuiFocus(open, open)
    Nui.send('settingsOpen', open)
    refresh()
end

local function sendPlayer()
    if not loaded or not settings then return end

    Player.sendIdentity()
    Player.sendAccounts()
    Player.requestSociety()
end

RegisterNUICallback('ready', function(_, cb)
    cb(1)
    Nui.reset()
    -- The page sends its settings next, which places the map again
    settings = nil
    Player.sendKeys()
    sendPlayer()
    refresh()
end)

RegisterNUICallback('settings', function(data, cb)
    cb(1)

    local old = settings

    settings = data

    local mapChanged = old and (old.shape ~= data.shape or old.rounded ~= data.rounded or old.attach ~= data.attach)

    -- Before the player is in the world the game drops these changes
    if loaded and (not old or mapChanged) then
        Minimap.apply(data)
    end

    if not old then sendPlayer() end

    refresh()
end)

RegisterNUICallback('closeSettings', function(_, cb)
    cb(1)
    setSettingsOpen(false)
    Player.sendKeys()
end)

lib.addKeybind({
    name = 'hud_settings',
    description = 'Open HUD settings',
    defaultKey = config.settingsKey,
    onPressed = function()
        if hudVisible() and not IsNuiFocused() then
            setSettingsOpen(true)
        end
    end,
})

Bridge.listen({
    loaded = function()
        while IsScreenFadedOut() do Wait(100) end

        loaded = true
        sendPlayer()
        refresh()
    end,
    unloaded = function()
        loaded = false
        setSettingsOpen(false)
        refresh()
    end,
    money = function()
        if loaded then Player.sendAccounts() end
    end,
    name = function()
        if loaded then Player.sendIdentity() end
    end,
    job = function()
        if not loaded then return end

        Player.sendIdentity()
        Player.requestSociety()
    end,
    status = Player.setStatus,
})

CreateThread(function()
    while true do
        local active = IsPauseMenuActive() and true or false

        if active ~= paused then
            paused = active
            refresh()

            if not active then Player.sendKeys() end
        end

        Wait(200)
    end
end)

lib.onCache('vehicle', function(vehicle)
    -- cache.vehicle still holds the old value inside this handler
    SetTimeout(0, function()
        Vehicle.reset()

        if vehicle and settings then
            Vehicle.sendDetails(vehicle)
            Vehicle.send(vehicle, settings.speedo == 'Drift')
        end

        refresh()
    end)
end)

-- The resource may have been restarted while the player was driving
Vehicle.reset()

-- Fast values
CreateThread(function()
    while true do
        if hudVisible() then
            local vehicle = cache.vehicle

            if settings.compass then Player.sendHeadings() end

            if vehicle and DoesEntityExist(vehicle) then
                Vehicle.send(vehicle, settings.speedo == 'Drift')
            end

            Player.sendVoice()
            Wait(REFRESH[settings.refresh] or 50)
        else
            Wait(250)
        end
    end
end)

-- Slow values
CreateThread(function()
    local second = false

    while true do
        if hudVisible() then
            idle = settings.hideIdle and GetTimeSinceLastInput(0) > config.idleAfter * 1000 or false

            Player.sendVitals()
            Marker.update(settings.marker and not settings.cinematic, settings.unit == 'MPH')

            if cache.vehicle and DoesEntityExist(cache.vehicle) then
                Vehicle.sendDetails(cache.vehicle)
            end

            if second then
                Player.readVoiceRange()
                Player.sendIdentity()
                Player.sendLocation()
                Minimap.tick(settings)
            end

            second = not second
        else
            Marker.update(false, false)
        end

        refresh()
        Wait(500)
    end
end)
