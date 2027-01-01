local Nui = require 'client.nui'

local Vehicle = {}

local belt = false
local buckleSound = true -- off when the belt script plays its own
local nitro = 0 -- for scripts that send it instead of using the state bag
local beltScript = false -- something reports the belt; without it a warning could never be cleared
local cruise = false
local kind = 'car'
local drift = { score = 0, multiplier = 1, angle = 0, lastSlide = 0, lastTick = 0 }

-- Vehicle class = the gauge the page shows. Any other class is a car.
local KINDS = {
    [5] = 'sport',
    [6] = 'sport',
    [7] = 'sport',
    [8] = 'motorcycle',
    [13] = 'bicycle',
    [14] = 'boat',
    [15] = 'helicopter',
    [16] = 'plane',
    [18] = 'emergency',
    [22] = 'sport',
}
-- Motorcycles, bicycles, boats, aircraft and trains have no seatbelt to warn about
local NO_BELT = { [8] = true, [13] = true, [14] = true, [15] = true, [16] = true, [21] = true }
local DRIFT_ANGLE = 12
local DRIFT_RESET = 2000

local function started(resource)
    return GetResourceState(resource) == 'started'
end

-- esx_cruisecontrol calls these two by name; any other script can too
exports('SeatbeltState', function(state)
    belt = state == true
    beltScript = true
end)

exports('CruiseControlState', function(state)
    cruise = state == true
end)

-- qb-smallresources sends the new state; older versions send nothing. qbx_seatbelt keeps it in the state bag.
AddEventHandler('seatbelt:client:ToggleSeatbelt', function(state)
    if started('qbx_seatbelt') then
        local player = LocalPlayer.state

        belt = (player.seatbelt or player.harness) == true
    elseif type(state) == 'boolean' then
        belt = state
    else
        belt = not belt
    end

    beltScript = true
end)

AddEventHandler('seatbelt:client:ToggleCruise', function(state)
    if type(state) == 'boolean' then
        cruise = state
    else
        cruise = not cruise
    end
end)

-- The level is the first or the second value, depending on the version
RegisterNetEvent('hud:client:UpdateNitrous', function(first, second)
    nitro = tonumber(first) or tonumber(second) or 0
end)

local function round(value, step)
    return math.floor(value / step + 0.5) * step
end

---@param speed number metres per second
local function updateDrift(vehicle, speed)
    local now = GetGameTimer()
    local elapsed = math.min(now - drift.lastTick, 250) / 1000
    local velocity = GetEntitySpeedVector(vehicle, true)
    local angle = 0

    if speed > 5.0 and velocity.y > 0.0 then
        angle = math.deg(math.atan(math.abs(velocity.x), velocity.y))
    end

    if angle >= DRIFT_ANGLE then
        if now - drift.lastSlide > DRIFT_RESET then
            drift.score = 0
        end

        drift.lastSlide = now
        drift.multiplier = math.min(1 + drift.score // 5000, 5)
        drift.score = drift.score + angle * speed * elapsed * drift.multiplier
    end

    drift.lastTick = now
    drift.angle = angle
end

local function gearLabel(vehicle, engineOn)
    if not engineOn then return 'P' end

    local gear = GetVehicleCurrentGear(vehicle)

    return gear == 0 and 'R' or ('D%d'):format(gear)
end

---What moves with the needle. Runs up to 20 times a second, so only cheap reads belong here.
---@param vehicle number
---@param drifting boolean Only the Drift gauge needs the drift numbers
function Vehicle.send(vehicle, drifting)
    local speed = GetEntitySpeed(vehicle)
    local engineOn = GetIsVehicleEngineRunning(vehicle)
    local signals = GetVehicleIndicatorLights(vehicle)
    local data = {
        speed = round(speed * 3.6, 0.5),
        rpm = engineOn and round(GetVehicleCurrentRpm(vehicle), 0.01) or 0,
        gear = gearLabel(vehicle, engineOn),
        left = signals & 1 ~= 0,
        right = signals & 2 ~= 0,
        handbrake = GetVehicleHandbrake(vehicle) and true or false,
        belt = belt,
        cruise = cruise,
    }

    if kind == 'helicopter' or kind == 'plane' then
        data.altitude = round(GetEntityCoords(vehicle).z, 1)
        data.roll = round(GetEntityRoll(vehicle), 1)
        data.lift = GetEntityVelocity(vehicle).z > 1.0
        data.hover = speed < 2.0 and GetEntityHeightAboveGround(vehicle) > 3.0
    end

    if drifting then
        updateDrift(vehicle, speed)

        data.driftScore = math.floor(drift.score)
        data.driftAngle = math.floor(drift.angle)
        data.driftMultiplier = drift.multiplier
    end

    Nui.send('vehicle', data)
end

---What changes slowly or is slow to read, such as state bags. Runs twice a second.
---@param vehicle number
function Vehicle.sendDetails(vehicle)
    local state = Entity(vehicle).state
    local _, lights, highBeams = GetVehicleLightsState(vehicle)

    local class = GetVehicleClass(vehicle)

    kind = KINDS[class] or 'car'

    Nui.send('vehicle', {
        kind = kind,
        -- Police motorcycles are in the emergency class
        hasBelt = beltScript and not NO_BELT[class] and not IsThisModelABike(GetEntityModel(vehicle)),
        buckleSound = buckleSound,
        siren = IsVehicleSirenOn(vehicle) and true or false,
        anchor = kind == 'boat' and IsBoatAnchoredAndFrozen(vehicle) and true or false,
        fuel = round(state.fuel or GetVehicleFuelLevel(vehicle), 1),
        nitro = round(tonumber(state.nitro) or nitro, 1),
        turbo = IsToggleModOn(vehicle, 18) and true or false,
        engineHealth = round(math.max(GetVehicleEngineHealth(vehicle), 0) / 10, 1),
        lights = lights == 1 or lights == true or highBeams == 1 or highBeams == true,
    })
end

---Called on entering and leaving. The belt script only reports changes, so ask it once.
function Vehicle.reset()
    belt = false
    cruise = false
    nitro = 0
    drift.score = 0
    drift.multiplier = 1

    buckleSound = not (started('qbx_seatbelt') or (started('qb-smallresources') and started('interact-sound')))

    if started('esx_cruisecontrol') then
        belt = exports.esx_cruisecontrol:isSeatbeltOn() == true
        beltScript = true
    elseif started('qbx_seatbelt') then
        belt = (LocalPlayer.state.seatbelt or LocalPlayer.state.harness) == true
        beltScript = true
    elseif started('qb-smallresources') then
        -- Older versions do not have this export
        local ok, on = pcall(function() return exports['qb-smallresources']:HasSeatbeltOn() end)

        belt = ok and on == true
        beltScript = true
    end
end

return Vehicle
