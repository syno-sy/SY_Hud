local config = require 'shared.config'
local Nui = require 'client.nui'
local framework = require 'shared.framework'
local Bridge = require 'shared.bridge'

local Player = {}

-- Hidden until the framework reports them
local statuses = {}

for key in pairs(config.statuses) do
    statuses[key] = false
end

local radioActive = false
local voiceRange = 2

local WEATHER = {}

for name, label in pairs({
    EXTRASUNNY = 'Extra sunny',
    CLEAR = 'Clear',
    NEUTRAL = 'Clear',
    SMOG = 'Smog',
    FOGGY = 'Fog',
    OVERCAST = 'Overcast',
    CLOUDS = 'Cloudy',
    CLEARING = 'Clearing',
    RAIN = 'Rain',
    THUNDER = 'Thunder',
    SNOW = 'Snow',
    BLIZZARD = 'Blizzard',
    SNOWLIGHT = 'Light snow',
    XMAS = 'Snow',
    HALLOWEEN = 'Halloween',
}) do
    WEATHER[joaat(name) & 0xFFFFFFFF] = label
end

local function loadPostals()
    local file = LoadResourceFile(cache.resource, 'shared/postals.json')

    return file and json.decode(file) or {}
end

local postals = loadPostals()

---@return string code Empty without a shared/postals.json, which hides the tag
local function nearestPostal(x, y)
    local best, code = math.huge, ''

    for i = 1, #postals do
        local postal = postals[i]
        local dx, dy = postal.x - x, postal.y - y
        local distance = dx * dx + dy * dy

        if distance < best then
            best, code = distance, tostring(postal.code)
        end
    end

    return code
end

function Player.sendAccounts()
    local balances = Bridge.balances()
    local money = {}

    for key, name in pairs(config.accounts[framework]) do
        money[key] = balances[name] or false
    end

    Nui.send('money', money)
end

function Player.sendIdentity()
    local name, job = Bridge.identity()

    Nui.send('player', {
        id = cache.serverId,
        name = name,
        job = job,
        server = config.serverName,
        online = GlobalState['SY_Hud:online'] or 0,
    })
end

---The server only answers with a balance for bosses.
function Player.requestSociety()
    Nui.send('money', { society = false })

    CreateThread(function()
        Nui.send('money', { society = lib.callback.await('SY_Hud:getSociety', false) or false })
    end)
end

RegisterNetEvent('SY_Hud:society', function(balance)
    Nui.send('money', { society = balance or false })
end)

function Player.sendVoice()
    Nui.send('voice', {
        talking = MumbleIsPlayerTalking(cache.playerId) and true or false,
        range = voiceRange,
        radio = radioActive,
    })
end

---Catches a range set without the event below, as pma-voice does while it starts
function Player.readVoiceRange()
    local proximity = LocalPlayer.state.proximity

    voiceRange = math.min(proximity and proximity.index or 2, 3)
end

AddEventHandler('pma-voice:setTalkingMode', function(mode)
    voiceRange = math.min(mode, 3)
end)

AddEventHandler('pma-voice:radioActive', function(active)
    radioActive = active
end)

---@param name string The framework's own name, see config.statuses
---@param value number 0 to 100
function Player.setStatus(name, value)
    for key, known in pairs(config.statuses) do
        if known == name then
            statuses[key] = value and math.floor(value + 0.5) or false
            Nui.send('status', { [key] = statuses[key] })
        end
    end
end

function Player.sendHeadings()
    Nui.send('location', {
        -- Tenths, so the compass does not step while turning slowly
        camera = math.floor(-GetGameplayCamRot(2).z % 360 * 10) / 10,
        character = math.floor(-GetEntityHeading(cache.ped) % 360),
    })
end

function Player.sendVitals()
    local ped = cache.ped
    local maxHealth = math.max(GetEntityMaxHealth(ped) - 100, 1)
    local status = {
        health = math.floor(math.max(GetEntityHealth(ped) - 100, 0) / maxHealth * 100 + 0.5),
        armour = GetPedArmour(ped),
        stamina = math.floor(100 - GetPlayerSprintStaminaRemaining(cache.playerId) + 0.5),
    }

    for key, value in pairs(statuses) do
        status[key] = value
    end

    Nui.send('status', status)
end

function Player.sendLocation()
    local coords = GetEntityCoords(cache.ped)
    local street = GetStreetNameAtCoord(coords.x, coords.y, coords.z)

    Nui.send('location', {
        street = GetStreetNameFromHashKey(street),
        area = GetLabelText(GetNameOfZone(coords.x, coords.y, coords.z)),
        postal = nearestPostal(coords.x, coords.y),
        weather = WEATHER[GetPrevWeatherTypeHashName() & 0xFFFFFFFF] or '',
        time = ('%02d:%02d:%02d'):format(GetClockHours(), GetClockMinutes(), GetClockSeconds()),
    })
end

---GTA returns letters as "t_K" and special keys as a number, where b_170 to b_181 are F1 to F12.
local function keyLabel(button)
    if not button then return end

    local number = tonumber(button:match('^b_(%d+)$'))

    if number and number >= 170 and number <= 181 then
        return ('F%d'):format(number - 169)
    end

    return button:match('^t_(.+)$')
end

---Reads each player's own bindings, so the buttons stay right after a rebind.
function Player.sendKeys()
    local keys = {}

    for i = 1, #config.keys do
        local entry = config.keys[i]
        local bound = entry.command and GetControlInstructionalButton(0, joaat(entry.command) | 0x80000000, true)

        keys[i] = { name = entry.name, icon = entry.icon, key = keyLabel(bound) or entry.key }
    end

    SendNUIMessage({ action = 'keys', data = keys })

    local cycle = GetResourceState('pma-voice') == 'started' and GetControlInstructionalButton(0, joaat('cycleproximity') | 0x80000000, true)

    Nui.send('voice', { key = keyLabel(cycle) or '' })
end

return Player
