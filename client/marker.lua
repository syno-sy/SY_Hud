local Marker = {}

local WAYPOINT = 8
local drawing = false
local enabled = false
local miles = false

local function distanceLabel(metres)
    if miles then
        return ('%.1f mi'):format(metres / 1609.344)
    end

    return metres < 1000 and ('%d m'):format(math.floor(metres)) or ('%.1f km'):format(metres / 1000)
end

local function drawLabel(x, y, z, text)
    SetDrawOrigin(x, y, z, 0)
    SetTextFont(4)
    SetTextScale(0.0, 0.45)
    SetTextColour(255, 210, 63, 255)
    SetTextOutline()
    SetTextCentre(true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(0.0, 0.0)
    ClearDrawOrigin()
end

local function draw(blip)
    local target = GetBlipInfoIdCoord(blip)
    local coords = GetEntityCoords(cache.ped)
    local dx, dy = target.x - coords.x, target.y - coords.y
    local distance = math.sqrt(dx * dx + dy * dy)
    -- A waypoint has no height, and the ground there only loads nearby
    local found, ground = GetGroundZFor_3dCoord(target.x, target.y, 1000.0, false)
    local z = found and ground or coords.z - 1.0

    DrawMarker(1, target.x, target.y, z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 3.0, 3.0, 150.0, 255, 210, 63, 90, false, false, 2, false, nil, nil, false)

    -- Text far away is cut off by the game, so the label is drawn along the way
    local reach = math.min(distance, 60.0)
    local ratio = distance > 0 and reach / distance or 0

    drawLabel(coords.x + dx * ratio, coords.y + dy * ratio, coords.z + 2.0, distanceLabel(distance))
end

---Called twice a second. Draws every frame only while there is a waypoint.
---@param on boolean
---@param inMiles boolean
function Marker.update(on, inMiles)
    enabled = on
    miles = inMiles

    if drawing or not enabled or not DoesBlipExist(GetFirstBlipInfoId(WAYPOINT)) then return end

    drawing = true

    CreateThread(function()
        while enabled do
            local blip = GetFirstBlipInfoId(WAYPOINT)

            if not DoesBlipExist(blip) then break end

            draw(blip)
            Wait(0)
        end

        drawing = false
    end)
end

return Marker
