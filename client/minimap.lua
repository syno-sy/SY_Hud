local config = require 'shared.config'
local Nui = require 'client.nui'

local Minimap = {}

-- The game lays the minimap out for 16:9. One unit of x is that width, one unit of y the screen height.
local BASE_ASPECT = 16 / 9

-- Sizes in those units at scale 1
local SQUARE = { width = 0.1638, height = 0.183 }
local CIRCLE = { width = 0.15, height = 0.2714 }
local CIRCLE_DIAMETER = 0.2477 -- of the screen height

-- Sizes in the page (web/src/lib/logic.ts): map width, status row, gap, map circle inside its ring
local PAGE_MARGIN = 20
-- Scales the game's sizes above to the designed 306 and 227 on screen
local SQUARE_SCALE, CIRCLE_SCALE = 0.973, 0.848
local PAGE_WIDTH, PAGE_STATUS, PAGE_GAP, PAGE_CIRCLE = 340, 64, 8, 252

local TEXTURES = 'sy_hud_masks'
local MASKED = { 'radarmasksm', 'radarmask1g' }

-- Blips drawn as an area: AddBlipForRadius and AddBlipForArea, and the sprites they can have
local ZONE_TYPES = { [7] = true, [11] = true }
local ZONE_SPRITES = { 1, 5, 9, 10 }
-- Blip displays that include the minimap, and the same one without it (3 is the pause map only)
local WITHOUT_MINIMAP = { [2] = 3, [4] = 3, [5] = 0, [6] = 3, [8] = 3, [9] = 0, [10] = 3 }

local settings
local hiddenZones = {} -- blip = its own display
local busy, again = false, false
local shown
local lastScreen
local scaleform

local function framed(screen, frame, left, top, width, height)
    local pixel = screen.height / 1080

    return {
        left = left + frame.x * pixel,
        top = top + frame.y * pixel,
        width = width * frame.size,
        height = height * frame.size,
    }
end

---Where the map goes for a screen, as game coordinates and as the pixel rectangle the page needs.
---@param screen { width: number, height: number, safeZone: number }
---@param circular boolean
---@param attach boolean
---@param scale number
---@param frame { x: number, y: number, size: number }
function Minimap.layout(screen, circular, attach, scale, frame)
    local unitX = BASE_ASPECT * screen.height
    local margin = (1 - screen.safeZone) / 2
    local left = PAGE_MARGIN * screen.height / 1080
    local bottom = screen.height - left
    -- The game starts from the player's safe zone, and on wider screens from a centred 16:9 area.
    -- Undo both, so the map keeps the same distance to the edge as the rest of the HUD.
    local x = math.min(0, (1 - screen.width / unitX) / 2) + (left - screen.width * margin) / unitX
    local y = margin - left / screen.height

    if circular then
        local width, height = CIRCLE.width * scale, CIRCLE.height * scale
        local diameter = CIRCLE_DIAMETER * scale * screen.height
        local ring = diameter * PAGE_WIDTH / PAGE_CIRCLE

        return {
            x = x + (ring / unitX - width) / 2,
            y = y - (ring / screen.height - height) / 2,
            width = width,
            height = height,
            rect = framed(screen, frame, left + (ring - diameter) / 2, bottom - (ring + diameter) / 2, diameter, diameter),
        }
    end

    local width, height = SQUARE.width * scale, SQUARE.height * scale
    local pixelWidth = width * unitX
    local below = (PAGE_STATUS + (attach and 0 or PAGE_GAP)) * pixelWidth / PAGE_WIDTH

    return {
        x = x,
        y = y - below / screen.height,
        width = width,
        height = height,
        rect = framed(screen, frame, left, bottom - below - height * screen.height, pixelWidth, height * screen.height),
    }
end

local function restoreZones()
    for blip, display in pairs(hiddenZones) do
        if DoesBlipExist(blip) then SetBlipDisplay(blip, display) end
    end

    hiddenZones = {}
end

---The game cuts zones to a rectangle, whatever the mask or clip type, so they would stick out of the circle.
local function hideZones()
    for i = 1, #ZONE_SPRITES do
        local sprite = ZONE_SPRITES[i]
        local blip = GetFirstBlipInfoId(sprite)

        while DoesBlipExist(blip) do
            local display = GetBlipInfoIdDisplay(blip)
            local without = ZONE_TYPES[GetBlipInfoIdType(blip)] and WITHOUT_MINIMAP[display]

            if without then
                hiddenZones[blip] = display
                SetBlipDisplay(blip, without)
            end

            blip = GetNextBlipInfoId(sprite)
        end
    end
end

local function updateZones()
    if settings.shape == 'Circular' then hideZones() else restoreZones() end
end

local function currentScreen()
    local width, height = GetActiveScreenResolution()

    return { width = width, height = height, safeZone = GetSafeZoneSize() }
end

local function place(name, x, y, width, height)
    SetMinimapComponentPosition(name, 'L', 'B', x, y, width, height)
end

local function placeAll(map, circular, scale)
    place('minimap', map.x, map.y, map.width, map.height)

    -- The game stretches the mask texture over minimap_blur, so that one sets the edges of the visible map
    if circular then
        place('minimap_mask', map.x + 0.0245 * scale, map.y + 0.03 * scale, 0.111 * scale, 0.2284 * scale)
        place('minimap_blur', map.x - 0.0255 * scale, map.y + 0.0492 * scale, 0.266 * scale, 0.3684 * scale)
    else
        place('minimap_mask', map.x, map.y + 0.047 * scale, 0.128 * scale, 0.2 * scale)
        place('minimap_blur', map.x - 0.0098 * scale, map.y + 0.0742 * scale, 0.2649 * scale, 0.3042 * scale)
    end
end

local function maskFor(circular)
    if circular then return 'circle' end
    if not settings.rounded then return 'square' end

    return settings.attach and 'square_top' or 'square_round'
end

local function setup()
    local circular = settings.shape == 'Circular'
    local scale = config.minimapScale * (circular and CIRCLE_SCALE or SQUARE_SCALE)
    local frame = circular and config.frame.circular or config.frame.square
    local screen = currentScreen()
    local map = Minimap.layout(screen, circular, settings.attach, scale, frame)
    local mask = maskFor(circular)

    lastScreen = screen

    lib.requestStreamedTextureDict(TEXTURES, 10000)

    for i = 1, #MASKED do
        RemoveReplaceTexture('platform:/textures/graphics', MASKED[i])
    end

    -- The game needs a frame between the old mask and the new one, and a moment to pick it up
    Wait(0)

    for i = 1, #MASKED do
        AddReplaceTexture('platform:/textures/graphics', MASKED[i], TEXTURES, mask)
    end

    Wait(100)
    placeAll(map, circular, scale)

    -- The game only picks up new positions after the big map has been toggled
    SetRadarBigmapEnabled(true, false)
    Wait(0)
    SetRadarBigmapEnabled(false, false)
    Wait(0)
    placeAll(map, circular, scale)
    SetMinimapClipType(circular and 1 or 0)
    SetRadarZoom(circular and 1000 or 0)
    SetBlipAlpha(GetNorthRadarBlip(), 0)
    updateZones()

    Nui.send('map', map.rect)
end

---Applies the player's map settings. Calls that arrive while one is running are folded into one more run.
function Minimap.apply(newSettings)
    settings = newSettings

    if busy then
        again = true
        return
    end

    busy = true

    CreateThread(function()
        repeat
            again = false
            setup()
        until not again

        busy = false
    end)
end

---@param visible boolean
---@param playerSettings table
function Minimap.show(visible, playerSettings)
    -- Other scripts turn the radar back on after their own scenes, so hiding is repeated
    if visible == shown and (visible or IsRadarHidden()) then return end

    shown = visible
    DisplayRadar(visible)

    -- The mask and position do not take hold reliably while the radar is hidden
    if visible then Minimap.apply(playerSettings) end
end

---Once a second: follow resolution changes, hide new zones and keep the game's own health bars hidden.
---@param playerSettings table
function Minimap.tick(playerSettings)
    local screen = currentScreen()

    if not lastScreen
        or screen.width ~= lastScreen.width
        or screen.height ~= lastScreen.height
        or screen.safeZone ~= lastScreen.safeZone
    then
        Minimap.apply(playerSettings)
    end

    if playerSettings.shape == 'Circular' then hideZones() end

    scaleform = scaleform or RequestScaleformMovie('minimap')

    if HasScaleformMovieLoaded(scaleform) then
        BeginScaleformMovieMethod(scaleform, 'SETUP_HEALTH_ARMOUR')
        ScaleformMovieMethodAddParamInt(3)
        EndScaleformMovieMethod()
    end
end

-- Put the game's own minimap back
AddEventHandler('onResourceStop', function(resource)
    if resource ~= cache.resource then return end

    restoreZones()

    for i = 1, #MASKED do
        RemoveReplaceTexture('platform:/textures/graphics', MASKED[i])
    end

    SetStreamedTextureDictAsNoLongerNeeded(TEXTURES)
    SetMinimapClipType(0)
    SetRadarZoom(0)
    SetBlipAlpha(GetNorthRadarBlip(), 255)
    place('minimap', -0.0045, 0.002, 0.150, 0.188888)
    place('minimap_mask', 0.020, 0.032, 0.111, 0.159)
    place('minimap_blur', -0.03, 0.022, 0.266, 0.237)
    DisplayRadar(true)
end)

return Minimap
